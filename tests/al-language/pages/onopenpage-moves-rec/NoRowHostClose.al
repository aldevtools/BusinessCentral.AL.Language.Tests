// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testpage/testpage-close-method
// Scope: in-scope
// Fixtures used: Probe Observer (69160); own objects table 84180, codeunit 84181 (log), pages 84182 - 84198, test codeunits 84199 and
//   84200 (writer NCL)
// local object: the parts' own OnOpenPage, OnFindRecord, OnNextRecord, OnAfterGetRecord and OnNewRecord are under test; the log must
//   be a SingleInstance codeunit of its own
// singleinstance-shared-on-purpose: "LT NCL Log" (84181) is written by the tests A1 and A2 of 84200, and by their TestPage as it leaves
//   scope, and read by the next tests B1 and B2; that is the measurement. 84199 clears it at the start of each test.
// Probe: al-runner issues 10655 and 10682 (PR 10724): what the host's Close logs after calls on an unlinked part of a host that
//   shows no row (NoRowHostNeighbors.al, NoRowHostCalls.al), and the OK action and the end of the test instead of Close.
// Facts: the pages are those of NoRowHostCalls.al with own ids. The self-filled part (84182) is a ListPart over a temporary table
//   whose OnOpenPage inserts R1 alpha, R2 bravo, R3 charlie and calls Rec.FindFirst(); OnFindRecord logs F:<Which>=<found> and
//   returns Rec.Find(Which); OnNextRecord logs N:<steps>=<moved> and returns Rec.Next(Steps); OnAfterGetRecord logs R:<No.>. The
//   stored part (84183) is a ListPart over the normal table with no OnOpenPage, the same three triggers and an OnNewRecord that logs
//   W; its cells insert R1, R2, R3 first. Each host is over a temporary table, shows no row, has a field HostNo and its part
//   unlinked: Card (84184), Document (84185), ListPlus (84186), Card with an empty OnOpenPage (84187), all with the self-filled part,
//   and Card with the stored part (84188). 84189 - 84198 are a copy of each host and of its part that only one cell opens.
//   A served open is OpenView, Close, OpenView of the host, then a read of the part's No.
//   (1) The call cells of NoRowHostCalls.al: after a served open of the Card host, the host's Filter.SetFilter("No.", 'H'),
//   (Name, 'bravo'), ("No.", 'X') then (''); the part's Filter.SetFilter("No.", ...) with 'R1|R2', '<>R1', 'R2', '>R1', 'R2|R3',
//   'R2..', and 'R2..R3' then ''; SetCurrentKey("No.") or Ascending(false), then Last; Next; Previous. After a served open of each
//   host and after the first open of each copy: First, Next, Last, Previous, GoToKey('R2'), Filter.SetFilter("No.", 'R2..R3') and
//   First. Each call is followed by a read of the part's No.
//   (2) After a served open of each host, one call and no read: none, the part's Filter.SetFilter("No.", 'R2..R3') (moves the
//   shown row) or ('R1|R2') (does not), First, Next, Last, Previous, GoToKey('R2'), SetCurrentKey("No.") then Last,
//   Ascending(false), the host's Filter.SetFilter("No.", 'H').
//   (3) After a served open of each host and no call, Next, or the part's Filter.SetFilter("No.", 'R2..R3'): the OK action
//   (H.OK().Invoke()) instead of Close.
//   (4) After a served open of the Card host, two calls: the part's filter 'R2..R3' then Next or Last; Next then the filter
//   'R2..R3'; Last then the filter 'R1|R2'.
//   Each cell of (1) to (4) ends with the host's Close (or the OK action) and observes its log as close_log (ok_log).
//   (5) Codeunit 84200: A1 serves an open of the Card host, sets the part's filter 'R2..R3', marks the log and ends with the page
//   open; B1, the next test, observes the log first. A2 and B2 are the same without the filter.
//   B1 and B2 read what A1 and A2 left in the log, so the four tests must stay together in 84200 and in this order: A1, B1, A2,
//   B2 (the order CI ran them in on all three versions).
//   A cell observes 'pre' (the log of the earlier open and close), 'open' (the log of the observed open), 'current' (the part's No.
//   after it); for a call, its answer ('ok' for a call with none, or the error) and <call>_log (its log), and in (1) <call>_cur
//   (the part's No. after it). Each call runs in a TryFunction: an error is observed (ObserveError) and the cell goes on.
// Not measured (kept fixed by every cell): a host that shows a row; a linked part (SubPageLink); part types other than ListPart and
//   hosts other than Card, Document and ListPlus; an open by a route other than OpenView; rows other than R1, R2, R3; a key other
//   than the primary key; host triggers other than the empty OnOpenPage, and part triggers other than the four above; page
//   extensions and event subscribers; the Close or OK action of a page opened by OpenEdit or OpenNew; actions other than OK that close
//   the page (Cancel, LookupOK); the end of the test after other calls than the part's filter.
// Result (27.5, 28.5, 29.0 alike): Close and the OK action log the same, at most one OnAfterGetRecord of the part. With no call
//   they log nothing. (2), (3) on each of the five hosts: after Next, GoToKey('R2') or the part's filter 'R2..R3': R:R2;. After
//   the filter 'R1|R2': R:R1;. After Last or Ascending(false): R:R3;. After First, Previous (No), SetCurrentKey("No.") then Last,
//   or the host's filter: nothing. (1): after the call sequence (each host, served and first open) and after Next: R:R2;. After
//   the part's filter '<>R1', '>R1', 'R2|R3' or 'R2..', then First: R:R2;. After 'R1|R2', or 'R2..R3' then '', then First:
//   R:R1;. After 'R2' then First, the host's filters, Previous, SetCurrentKey or Ascending(false) then Last: nothing. (4): the
//   filter 'R2..R3' then Next or Last: nothing; Next then that filter: R:R2;; Last then the filter 'R1|R2': R:R1;. (5): B1 reads
//   A1:end;R:R2; (the page A1 left open logs R:R2; as the test ends); B2 reads A2:end; only.
// BC versions: 27, 28, 29

table 84180 "LT NCL Row"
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

codeunit 84181 "LT NCL Log"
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

    // The self-filled part's OnOpenPage: R1, R2, R3 and FindFirst.
    procedure Fill(var Row: Record "LT NCL Row")
    begin
        InsertRows(Row);
        Row.FindFirst();
    end;

    procedure InsertRows(var Row: Record "LT NCL Row")
    begin
        Insert(Row, 'R1', 'alpha');
        Insert(Row, 'R2', 'bravo');
        Insert(Row, 'R3', 'charlie');
    end;

    local procedure Insert(var Row: Record "LT NCL Row"; No: Code[10]; RowName: Text[30])
    begin
        Row.Init();
        Row."No." := No;
        Row.Name := RowName;
        Row.Insert();
    end;

    procedure Find(var Row: Record "LT NCL Row"; Which: Text) Found: Boolean
    begin
        Found := Row.Find(Which);
        Add('F:' + Which + '=' + Format(Found));
    end;

    procedure Next(var Row: Record "LT NCL Row"; Steps: Integer) Moved: Integer
    begin
        Moved := Row.Next(Steps);
        Add('N:' + Format(Steps) + '=' + Format(Moved));
    end;
}
// The self-filled part (as "LT NRC Part").
page 84182 "LT NCL Part"
{
    PageType = ListPart;
    SourceTable = "LT NCL Row";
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
        Log: Codeunit "LT NCL Log";
    begin
        Log.Fill(Rec);
    end;

    trigger OnFindRecord(Which: Text): Boolean
    var
        Log: Codeunit "LT NCL Log";
    begin
        exit(Log.Find(Rec, Which));
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    var
        Log: Codeunit "LT NCL Log";
    begin
        exit(Log.Next(Rec, Steps));
    end;

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "LT NCL Log";
    begin
        Log.Add('R:' + Rec."No.");
    end;
}
// The part over the normal table (as "LT NRC Stored Part"): the cells insert the rows.
page 84183 "LT NCL Stored Part"
{
    PageType = ListPart;
    SourceTable = "LT NCL Row";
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
        Log: Codeunit "LT NCL Log";
    begin
        exit(Log.Find(Rec, Which));
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    var
        Log: Codeunit "LT NCL Log";
    begin
        exit(Log.Next(Rec, Steps));
    end;

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "LT NCL Log";
    begin
        Log.Add('R:' + Rec."No.");
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    var
        Log: Codeunit "LT NCL Log";
    begin
        Log.Add('W');
    end;
}
// A Card host with no row and no trigger.
page 84184 "LT NCL Card No Row"
{
    PageType = Card;
    SourceTable = "LT NCL Row";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(HostNo; Rec."No.") { ApplicationArea = All; }
            part(Lines; "LT NCL Part") { ApplicationArea = All; }
        }
    }
}
// A Document host with no row and no trigger.
page 84185 "LT NCL Doc No Row"
{
    PageType = Document;
    SourceTable = "LT NCL Row";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(HostNo; Rec."No.") { ApplicationArea = All; }
            part(Lines; "LT NCL Part") { ApplicationArea = All; }
        }
    }
}
// A ListPlus host with no row and no trigger.
page 84186 "LT NCL ListPlus No Row"
{
    PageType = ListPlus;
    SourceTable = "LT NCL Row";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(HostNo; Rec."No.") { ApplicationArea = All; }
            part(Lines; "LT NCL Part") { ApplicationArea = All; }
        }
    }
}
// A Card host with no row whose only trigger is an empty OnOpenPage.
page 84187 "LT NCL Card Open No Row"
{
    PageType = Card;
    SourceTable = "LT NCL Row";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(HostNo; Rec."No.") { ApplicationArea = All; }
            part(Lines; "LT NCL Part") { ApplicationArea = All; }
        }
    }

    trigger OnOpenPage()
    begin
    end;
}
// A Card host with no row over the stored part.
page 84188 "LT NCL Card Stored"
{
    PageType = Card;
    SourceTable = "LT NCL Row";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(HostNo; Rec."No.") { ApplicationArea = All; }
            part(Lines; "LT NCL Stored Part") { ApplicationArea = All; }
        }
    }
}
// A copy of the self-filled part that only FirstOpen_CardNoRow_ThenCallSequence_Close opens.
page 84189 "LT NCL CP CardNoRow"
{
    PageType = ListPart;
    SourceTable = "LT NCL Row";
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
        Log: Codeunit "LT NCL Log";
    begin
        Log.Fill(Rec);
    end;

    trigger OnFindRecord(Which: Text): Boolean
    var
        Log: Codeunit "LT NCL Log";
    begin
        exit(Log.Find(Rec, Which));
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    var
        Log: Codeunit "LT NCL Log";
    begin
        exit(Log.Next(Rec, Steps));
    end;

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "LT NCL Log";
    begin
        Log.Add('R:' + Rec."No.");
    end;
}
// A copy of a Card host with no row and no trigger that only FirstOpen_CardNoRow_ThenCallSequence_Close opens.
page 84190 "LT NCL CH CardNoRow"
{
    PageType = Card;
    SourceTable = "LT NCL Row";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(HostNo; Rec."No.") { ApplicationArea = All; }
            part(Lines; "LT NCL CP CardNoRow") { ApplicationArea = All; }
        }
    }
}
// A copy of the self-filled part that only FirstOpen_DocNoRow_ThenCallSequence_Close opens.
page 84191 "LT NCL CP DocNoRow"
{
    PageType = ListPart;
    SourceTable = "LT NCL Row";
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
        Log: Codeunit "LT NCL Log";
    begin
        Log.Fill(Rec);
    end;

    trigger OnFindRecord(Which: Text): Boolean
    var
        Log: Codeunit "LT NCL Log";
    begin
        exit(Log.Find(Rec, Which));
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    var
        Log: Codeunit "LT NCL Log";
    begin
        exit(Log.Next(Rec, Steps));
    end;

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "LT NCL Log";
    begin
        Log.Add('R:' + Rec."No.");
    end;
}
// A copy of a Document host with no row and no trigger that only FirstOpen_DocNoRow_ThenCallSequence_Close opens.
page 84192 "LT NCL CH DocNoRow"
{
    PageType = Document;
    SourceTable = "LT NCL Row";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(HostNo; Rec."No.") { ApplicationArea = All; }
            part(Lines; "LT NCL CP DocNoRow") { ApplicationArea = All; }
        }
    }
}
// A copy of the self-filled part that only FirstOpen_ListPlusNoRow_ThenCallSequence_Close opens.
page 84193 "LT NCL CP ListPlusNoRow"
{
    PageType = ListPart;
    SourceTable = "LT NCL Row";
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
        Log: Codeunit "LT NCL Log";
    begin
        Log.Fill(Rec);
    end;

    trigger OnFindRecord(Which: Text): Boolean
    var
        Log: Codeunit "LT NCL Log";
    begin
        exit(Log.Find(Rec, Which));
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    var
        Log: Codeunit "LT NCL Log";
    begin
        exit(Log.Next(Rec, Steps));
    end;

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "LT NCL Log";
    begin
        Log.Add('R:' + Rec."No.");
    end;
}
// A copy of a ListPlus host with no row and no trigger that only FirstOpen_ListPlusNoRow_ThenCallSequence_Close opens.
page 84194 "LT NCL CH ListPlusNoRow"
{
    PageType = ListPlus;
    SourceTable = "LT NCL Row";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(HostNo; Rec."No.") { ApplicationArea = All; }
            part(Lines; "LT NCL CP ListPlusNoRow") { ApplicationArea = All; }
        }
    }
}
// A copy of the self-filled part that only FirstOpen_CardOpenNoRow_ThenCallSequence_Close opens.
page 84195 "LT NCL CP CardOpenNoRow"
{
    PageType = ListPart;
    SourceTable = "LT NCL Row";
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
        Log: Codeunit "LT NCL Log";
    begin
        Log.Fill(Rec);
    end;

    trigger OnFindRecord(Which: Text): Boolean
    var
        Log: Codeunit "LT NCL Log";
    begin
        exit(Log.Find(Rec, Which));
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    var
        Log: Codeunit "LT NCL Log";
    begin
        exit(Log.Next(Rec, Steps));
    end;

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "LT NCL Log";
    begin
        Log.Add('R:' + Rec."No.");
    end;
}
// A copy of a Card host with no row whose only trigger is an empty OnOpenPage that only FirstOpen_CardOpenNoRow_ThenCallSequence_Close opens.
page 84196 "LT NCL CH CardOpenNoRow"
{
    PageType = Card;
    SourceTable = "LT NCL Row";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(HostNo; Rec."No.") { ApplicationArea = All; }
            part(Lines; "LT NCL CP CardOpenNoRow") { ApplicationArea = All; }
        }
    }

    trigger OnOpenPage()
    begin
    end;
}
// A copy of the stored part that only FirstOpen_CardStored_ThenCallSequence_Close opens.
page 84197 "LT NCL CP CardStored"
{
    PageType = ListPart;
    SourceTable = "LT NCL Row";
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
        Log: Codeunit "LT NCL Log";
    begin
        exit(Log.Find(Rec, Which));
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    var
        Log: Codeunit "LT NCL Log";
    begin
        exit(Log.Next(Rec, Steps));
    end;

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "LT NCL Log";
    begin
        Log.Add('R:' + Rec."No.");
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    var
        Log: Codeunit "LT NCL Log";
    begin
        Log.Add('W');
    end;
}
// A copy of a Card host with no row over the stored part that only FirstOpen_CardStored_ThenCallSequence_Close opens.
page 84198 "LT NCL CH CardStored"
{
    PageType = Card;
    SourceTable = "LT NCL Row";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(HostNo; Rec."No.") { ApplicationArea = All; }
            part(Lines; "LT NCL CP CardStored") { ApplicationArea = All; }
        }
    }
}
codeunit 84199 "LT NCL Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT NCL Log";
        Act: Option
            Current,First,Next,Last,Previous,GoToKey,PartFilterNo,
            PartFilterName,PartCurrentKey,PartDescending,HostFilterNo,HostFilterName,HostNo,Close,
            OKAction;

    // The rows of the temporary parts are their own (each fills them in its OnOpenPage); the normal table's are deleted.
    local procedure Initialize()
    var
        Row: Record "LT NCL Row";
    begin
        Row.DeleteAll();
        Log.Clear();
        Clear(Observer);
    end;

    local procedure InsertStoredRows()
    var
        Row: Record "LT NCL Row";
    begin
        Log.InsertRows(Row);
    end;

    [TryFunction]
    local procedure TryStep84184(var H: TestPage "LT NCL Card No Row"; Act: Option
            Current,First,Next,Last,Previous,GoToKey,PartFilterNo,
            PartFilterName,PartCurrentKey,PartDescending,HostFilterNo,HostFilterName,HostNo,Close,
            OKAction; Arg: Text; var Result: Text)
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
            Act::HostFilterName:
                H.Filter.SetFilter(Name, Arg);
            Act::HostNo:
                Result := H.HostNo.Value();
            Act::Close:
                H.Close();
            Act::OKAction:
                H.OK().Invoke();
        end;
    end;

    // Observes the call's answer (or its error) as Name, then the log of the call as Name_log.
    local procedure Call84184(Name: Text; var H: TestPage "LT NCL Card No Row"; Act: Option
            Current,First,Next,Last,Previous,GoToKey,PartFilterNo,
            PartFilterName,PartCurrentKey,PartDescending,HostFilterNo,HostFilterName,HostNo,Close,
            OKAction; Arg: Text)
    var
        Result: Text;
    begin
        ClearLastError();
        if TryStep84184(H, Act, Arg, Result) then
            Observer.Observe(Name, Result)
        else
            Observer.ObserveError(Name);
        Observer.Observe(Name + '_log', Log.Take());
    end;

    // Observes a read with no log of its own (the part's current row, a property).
    local procedure Read84184(Name: Text; var H: TestPage "LT NCL Card No Row"; Act: Option
            Current,First,Next,Last,Previous,GoToKey,PartFilterNo,
            PartFilterName,PartCurrentKey,PartDescending,HostFilterNo,HostFilterName,HostNo,Close,
            OKAction)
    var
        Result: Text;
    begin
        ClearLastError();
        if TryStep84184(H, Act, '', Result) then
            Observer.Observe(Name, Result)
        else
            Observer.ObserveError(Name);
    end;

    // A call, then the part's current row as Name_cur.
    local procedure Step84184(Name: Text; var H: TestPage "LT NCL Card No Row"; Act: Option
            Current,First,Next,Last,Previous,GoToKey,PartFilterNo,
            PartFilterName,PartCurrentKey,PartDescending,HostFilterNo,HostFilterName,HostNo,Close,
            OKAction; Arg: Text)
    begin
        Call84184(Name, H, Act, Arg);
        Read84184(Name + '_cur', H, Act::Current);
    end;

    [TryFunction]
    local procedure TryStep84185(var H: TestPage "LT NCL Doc No Row"; Act: Option
            Current,First,Next,Last,Previous,GoToKey,PartFilterNo,
            PartFilterName,PartCurrentKey,PartDescending,HostFilterNo,HostFilterName,HostNo,Close,
            OKAction; Arg: Text; var Result: Text)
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
            Act::HostFilterName:
                H.Filter.SetFilter(Name, Arg);
            Act::HostNo:
                Result := H.HostNo.Value();
            Act::Close:
                H.Close();
            Act::OKAction:
                H.OK().Invoke();
        end;
    end;

    // Observes the call's answer (or its error) as Name, then the log of the call as Name_log.
    local procedure Call84185(Name: Text; var H: TestPage "LT NCL Doc No Row"; Act: Option
            Current,First,Next,Last,Previous,GoToKey,PartFilterNo,
            PartFilterName,PartCurrentKey,PartDescending,HostFilterNo,HostFilterName,HostNo,Close,
            OKAction; Arg: Text)
    var
        Result: Text;
    begin
        ClearLastError();
        if TryStep84185(H, Act, Arg, Result) then
            Observer.Observe(Name, Result)
        else
            Observer.ObserveError(Name);
        Observer.Observe(Name + '_log', Log.Take());
    end;

    // Observes a read with no log of its own (the part's current row, a property).
    local procedure Read84185(Name: Text; var H: TestPage "LT NCL Doc No Row"; Act: Option
            Current,First,Next,Last,Previous,GoToKey,PartFilterNo,
            PartFilterName,PartCurrentKey,PartDescending,HostFilterNo,HostFilterName,HostNo,Close,
            OKAction)
    var
        Result: Text;
    begin
        ClearLastError();
        if TryStep84185(H, Act, '', Result) then
            Observer.Observe(Name, Result)
        else
            Observer.ObserveError(Name);
    end;

    // A call, then the part's current row as Name_cur.
    local procedure Step84185(Name: Text; var H: TestPage "LT NCL Doc No Row"; Act: Option
            Current,First,Next,Last,Previous,GoToKey,PartFilterNo,
            PartFilterName,PartCurrentKey,PartDescending,HostFilterNo,HostFilterName,HostNo,Close,
            OKAction; Arg: Text)
    begin
        Call84185(Name, H, Act, Arg);
        Read84185(Name + '_cur', H, Act::Current);
    end;

    [TryFunction]
    local procedure TryStep84186(var H: TestPage "LT NCL ListPlus No Row"; Act: Option
            Current,First,Next,Last,Previous,GoToKey,PartFilterNo,
            PartFilterName,PartCurrentKey,PartDescending,HostFilterNo,HostFilterName,HostNo,Close,
            OKAction; Arg: Text; var Result: Text)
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
            Act::HostFilterName:
                H.Filter.SetFilter(Name, Arg);
            Act::HostNo:
                Result := H.HostNo.Value();
            Act::Close:
                H.Close();
            Act::OKAction:
                H.OK().Invoke();
        end;
    end;

    // Observes the call's answer (or its error) as Name, then the log of the call as Name_log.
    local procedure Call84186(Name: Text; var H: TestPage "LT NCL ListPlus No Row"; Act: Option
            Current,First,Next,Last,Previous,GoToKey,PartFilterNo,
            PartFilterName,PartCurrentKey,PartDescending,HostFilterNo,HostFilterName,HostNo,Close,
            OKAction; Arg: Text)
    var
        Result: Text;
    begin
        ClearLastError();
        if TryStep84186(H, Act, Arg, Result) then
            Observer.Observe(Name, Result)
        else
            Observer.ObserveError(Name);
        Observer.Observe(Name + '_log', Log.Take());
    end;

    // Observes a read with no log of its own (the part's current row, a property).
    local procedure Read84186(Name: Text; var H: TestPage "LT NCL ListPlus No Row"; Act: Option
            Current,First,Next,Last,Previous,GoToKey,PartFilterNo,
            PartFilterName,PartCurrentKey,PartDescending,HostFilterNo,HostFilterName,HostNo,Close,
            OKAction)
    var
        Result: Text;
    begin
        ClearLastError();
        if TryStep84186(H, Act, '', Result) then
            Observer.Observe(Name, Result)
        else
            Observer.ObserveError(Name);
    end;

    // A call, then the part's current row as Name_cur.
    local procedure Step84186(Name: Text; var H: TestPage "LT NCL ListPlus No Row"; Act: Option
            Current,First,Next,Last,Previous,GoToKey,PartFilterNo,
            PartFilterName,PartCurrentKey,PartDescending,HostFilterNo,HostFilterName,HostNo,Close,
            OKAction; Arg: Text)
    begin
        Call84186(Name, H, Act, Arg);
        Read84186(Name + '_cur', H, Act::Current);
    end;

    [TryFunction]
    local procedure TryStep84187(var H: TestPage "LT NCL Card Open No Row"; Act: Option
            Current,First,Next,Last,Previous,GoToKey,PartFilterNo,
            PartFilterName,PartCurrentKey,PartDescending,HostFilterNo,HostFilterName,HostNo,Close,
            OKAction; Arg: Text; var Result: Text)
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
            Act::HostFilterName:
                H.Filter.SetFilter(Name, Arg);
            Act::HostNo:
                Result := H.HostNo.Value();
            Act::Close:
                H.Close();
            Act::OKAction:
                H.OK().Invoke();
        end;
    end;

    // Observes the call's answer (or its error) as Name, then the log of the call as Name_log.
    local procedure Call84187(Name: Text; var H: TestPage "LT NCL Card Open No Row"; Act: Option
            Current,First,Next,Last,Previous,GoToKey,PartFilterNo,
            PartFilterName,PartCurrentKey,PartDescending,HostFilterNo,HostFilterName,HostNo,Close,
            OKAction; Arg: Text)
    var
        Result: Text;
    begin
        ClearLastError();
        if TryStep84187(H, Act, Arg, Result) then
            Observer.Observe(Name, Result)
        else
            Observer.ObserveError(Name);
        Observer.Observe(Name + '_log', Log.Take());
    end;

    // Observes a read with no log of its own (the part's current row, a property).
    local procedure Read84187(Name: Text; var H: TestPage "LT NCL Card Open No Row"; Act: Option
            Current,First,Next,Last,Previous,GoToKey,PartFilterNo,
            PartFilterName,PartCurrentKey,PartDescending,HostFilterNo,HostFilterName,HostNo,Close,
            OKAction)
    var
        Result: Text;
    begin
        ClearLastError();
        if TryStep84187(H, Act, '', Result) then
            Observer.Observe(Name, Result)
        else
            Observer.ObserveError(Name);
    end;

    // A call, then the part's current row as Name_cur.
    local procedure Step84187(Name: Text; var H: TestPage "LT NCL Card Open No Row"; Act: Option
            Current,First,Next,Last,Previous,GoToKey,PartFilterNo,
            PartFilterName,PartCurrentKey,PartDescending,HostFilterNo,HostFilterName,HostNo,Close,
            OKAction; Arg: Text)
    begin
        Call84187(Name, H, Act, Arg);
        Read84187(Name + '_cur', H, Act::Current);
    end;

    [TryFunction]
    local procedure TryStep84188(var H: TestPage "LT NCL Card Stored"; Act: Option
            Current,First,Next,Last,Previous,GoToKey,PartFilterNo,
            PartFilterName,PartCurrentKey,PartDescending,HostFilterNo,HostFilterName,HostNo,Close,
            OKAction; Arg: Text; var Result: Text)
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
            Act::HostFilterName:
                H.Filter.SetFilter(Name, Arg);
            Act::HostNo:
                Result := H.HostNo.Value();
            Act::Close:
                H.Close();
            Act::OKAction:
                H.OK().Invoke();
        end;
    end;

    // Observes the call's answer (or its error) as Name, then the log of the call as Name_log.
    local procedure Call84188(Name: Text; var H: TestPage "LT NCL Card Stored"; Act: Option
            Current,First,Next,Last,Previous,GoToKey,PartFilterNo,
            PartFilterName,PartCurrentKey,PartDescending,HostFilterNo,HostFilterName,HostNo,Close,
            OKAction; Arg: Text)
    var
        Result: Text;
    begin
        ClearLastError();
        if TryStep84188(H, Act, Arg, Result) then
            Observer.Observe(Name, Result)
        else
            Observer.ObserveError(Name);
        Observer.Observe(Name + '_log', Log.Take());
    end;

    // Observes a read with no log of its own (the part's current row, a property).
    local procedure Read84188(Name: Text; var H: TestPage "LT NCL Card Stored"; Act: Option
            Current,First,Next,Last,Previous,GoToKey,PartFilterNo,
            PartFilterName,PartCurrentKey,PartDescending,HostFilterNo,HostFilterName,HostNo,Close,
            OKAction)
    var
        Result: Text;
    begin
        ClearLastError();
        if TryStep84188(H, Act, '', Result) then
            Observer.Observe(Name, Result)
        else
            Observer.ObserveError(Name);
    end;

    // A call, then the part's current row as Name_cur.
    local procedure Step84188(Name: Text; var H: TestPage "LT NCL Card Stored"; Act: Option
            Current,First,Next,Last,Previous,GoToKey,PartFilterNo,
            PartFilterName,PartCurrentKey,PartDescending,HostFilterNo,HostFilterName,HostNo,Close,
            OKAction; Arg: Text)
    begin
        Call84188(Name, H, Act, Arg);
        Read84188(Name + '_cur', H, Act::Current);
    end;

    [TryFunction]
    local procedure TryStep84190(var H: TestPage "LT NCL CH CardNoRow"; Act: Option
            Current,First,Next,Last,Previous,GoToKey,PartFilterNo,
            PartFilterName,PartCurrentKey,PartDescending,HostFilterNo,HostFilterName,HostNo,Close,
            OKAction; Arg: Text; var Result: Text)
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
            Act::HostFilterName:
                H.Filter.SetFilter(Name, Arg);
            Act::HostNo:
                Result := H.HostNo.Value();
            Act::Close:
                H.Close();
            Act::OKAction:
                H.OK().Invoke();
        end;
    end;

    // Observes the call's answer (or its error) as Name, then the log of the call as Name_log.
    local procedure Call84190(Name: Text; var H: TestPage "LT NCL CH CardNoRow"; Act: Option
            Current,First,Next,Last,Previous,GoToKey,PartFilterNo,
            PartFilterName,PartCurrentKey,PartDescending,HostFilterNo,HostFilterName,HostNo,Close,
            OKAction; Arg: Text)
    var
        Result: Text;
    begin
        ClearLastError();
        if TryStep84190(H, Act, Arg, Result) then
            Observer.Observe(Name, Result)
        else
            Observer.ObserveError(Name);
        Observer.Observe(Name + '_log', Log.Take());
    end;

    // Observes a read with no log of its own (the part's current row, a property).
    local procedure Read84190(Name: Text; var H: TestPage "LT NCL CH CardNoRow"; Act: Option
            Current,First,Next,Last,Previous,GoToKey,PartFilterNo,
            PartFilterName,PartCurrentKey,PartDescending,HostFilterNo,HostFilterName,HostNo,Close,
            OKAction)
    var
        Result: Text;
    begin
        ClearLastError();
        if TryStep84190(H, Act, '', Result) then
            Observer.Observe(Name, Result)
        else
            Observer.ObserveError(Name);
    end;

    // A call, then the part's current row as Name_cur.
    local procedure Step84190(Name: Text; var H: TestPage "LT NCL CH CardNoRow"; Act: Option
            Current,First,Next,Last,Previous,GoToKey,PartFilterNo,
            PartFilterName,PartCurrentKey,PartDescending,HostFilterNo,HostFilterName,HostNo,Close,
            OKAction; Arg: Text)
    begin
        Call84190(Name, H, Act, Arg);
        Read84190(Name + '_cur', H, Act::Current);
    end;

    [TryFunction]
    local procedure TryStep84192(var H: TestPage "LT NCL CH DocNoRow"; Act: Option
            Current,First,Next,Last,Previous,GoToKey,PartFilterNo,
            PartFilterName,PartCurrentKey,PartDescending,HostFilterNo,HostFilterName,HostNo,Close,
            OKAction; Arg: Text; var Result: Text)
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
            Act::HostFilterName:
                H.Filter.SetFilter(Name, Arg);
            Act::HostNo:
                Result := H.HostNo.Value();
            Act::Close:
                H.Close();
            Act::OKAction:
                H.OK().Invoke();
        end;
    end;

    // Observes the call's answer (or its error) as Name, then the log of the call as Name_log.
    local procedure Call84192(Name: Text; var H: TestPage "LT NCL CH DocNoRow"; Act: Option
            Current,First,Next,Last,Previous,GoToKey,PartFilterNo,
            PartFilterName,PartCurrentKey,PartDescending,HostFilterNo,HostFilterName,HostNo,Close,
            OKAction; Arg: Text)
    var
        Result: Text;
    begin
        ClearLastError();
        if TryStep84192(H, Act, Arg, Result) then
            Observer.Observe(Name, Result)
        else
            Observer.ObserveError(Name);
        Observer.Observe(Name + '_log', Log.Take());
    end;

    // Observes a read with no log of its own (the part's current row, a property).
    local procedure Read84192(Name: Text; var H: TestPage "LT NCL CH DocNoRow"; Act: Option
            Current,First,Next,Last,Previous,GoToKey,PartFilterNo,
            PartFilterName,PartCurrentKey,PartDescending,HostFilterNo,HostFilterName,HostNo,Close,
            OKAction)
    var
        Result: Text;
    begin
        ClearLastError();
        if TryStep84192(H, Act, '', Result) then
            Observer.Observe(Name, Result)
        else
            Observer.ObserveError(Name);
    end;

    // A call, then the part's current row as Name_cur.
    local procedure Step84192(Name: Text; var H: TestPage "LT NCL CH DocNoRow"; Act: Option
            Current,First,Next,Last,Previous,GoToKey,PartFilterNo,
            PartFilterName,PartCurrentKey,PartDescending,HostFilterNo,HostFilterName,HostNo,Close,
            OKAction; Arg: Text)
    begin
        Call84192(Name, H, Act, Arg);
        Read84192(Name + '_cur', H, Act::Current);
    end;

    [TryFunction]
    local procedure TryStep84194(var H: TestPage "LT NCL CH ListPlusNoRow"; Act: Option
            Current,First,Next,Last,Previous,GoToKey,PartFilterNo,
            PartFilterName,PartCurrentKey,PartDescending,HostFilterNo,HostFilterName,HostNo,Close,
            OKAction; Arg: Text; var Result: Text)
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
            Act::HostFilterName:
                H.Filter.SetFilter(Name, Arg);
            Act::HostNo:
                Result := H.HostNo.Value();
            Act::Close:
                H.Close();
            Act::OKAction:
                H.OK().Invoke();
        end;
    end;

    // Observes the call's answer (or its error) as Name, then the log of the call as Name_log.
    local procedure Call84194(Name: Text; var H: TestPage "LT NCL CH ListPlusNoRow"; Act: Option
            Current,First,Next,Last,Previous,GoToKey,PartFilterNo,
            PartFilterName,PartCurrentKey,PartDescending,HostFilterNo,HostFilterName,HostNo,Close,
            OKAction; Arg: Text)
    var
        Result: Text;
    begin
        ClearLastError();
        if TryStep84194(H, Act, Arg, Result) then
            Observer.Observe(Name, Result)
        else
            Observer.ObserveError(Name);
        Observer.Observe(Name + '_log', Log.Take());
    end;

    // Observes a read with no log of its own (the part's current row, a property).
    local procedure Read84194(Name: Text; var H: TestPage "LT NCL CH ListPlusNoRow"; Act: Option
            Current,First,Next,Last,Previous,GoToKey,PartFilterNo,
            PartFilterName,PartCurrentKey,PartDescending,HostFilterNo,HostFilterName,HostNo,Close,
            OKAction)
    var
        Result: Text;
    begin
        ClearLastError();
        if TryStep84194(H, Act, '', Result) then
            Observer.Observe(Name, Result)
        else
            Observer.ObserveError(Name);
    end;

    // A call, then the part's current row as Name_cur.
    local procedure Step84194(Name: Text; var H: TestPage "LT NCL CH ListPlusNoRow"; Act: Option
            Current,First,Next,Last,Previous,GoToKey,PartFilterNo,
            PartFilterName,PartCurrentKey,PartDescending,HostFilterNo,HostFilterName,HostNo,Close,
            OKAction; Arg: Text)
    begin
        Call84194(Name, H, Act, Arg);
        Read84194(Name + '_cur', H, Act::Current);
    end;

    [TryFunction]
    local procedure TryStep84196(var H: TestPage "LT NCL CH CardOpenNoRow"; Act: Option
            Current,First,Next,Last,Previous,GoToKey,PartFilterNo,
            PartFilterName,PartCurrentKey,PartDescending,HostFilterNo,HostFilterName,HostNo,Close,
            OKAction; Arg: Text; var Result: Text)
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
            Act::HostFilterName:
                H.Filter.SetFilter(Name, Arg);
            Act::HostNo:
                Result := H.HostNo.Value();
            Act::Close:
                H.Close();
            Act::OKAction:
                H.OK().Invoke();
        end;
    end;

    // Observes the call's answer (or its error) as Name, then the log of the call as Name_log.
    local procedure Call84196(Name: Text; var H: TestPage "LT NCL CH CardOpenNoRow"; Act: Option
            Current,First,Next,Last,Previous,GoToKey,PartFilterNo,
            PartFilterName,PartCurrentKey,PartDescending,HostFilterNo,HostFilterName,HostNo,Close,
            OKAction; Arg: Text)
    var
        Result: Text;
    begin
        ClearLastError();
        if TryStep84196(H, Act, Arg, Result) then
            Observer.Observe(Name, Result)
        else
            Observer.ObserveError(Name);
        Observer.Observe(Name + '_log', Log.Take());
    end;

    // Observes a read with no log of its own (the part's current row, a property).
    local procedure Read84196(Name: Text; var H: TestPage "LT NCL CH CardOpenNoRow"; Act: Option
            Current,First,Next,Last,Previous,GoToKey,PartFilterNo,
            PartFilterName,PartCurrentKey,PartDescending,HostFilterNo,HostFilterName,HostNo,Close,
            OKAction)
    var
        Result: Text;
    begin
        ClearLastError();
        if TryStep84196(H, Act, '', Result) then
            Observer.Observe(Name, Result)
        else
            Observer.ObserveError(Name);
    end;

    // A call, then the part's current row as Name_cur.
    local procedure Step84196(Name: Text; var H: TestPage "LT NCL CH CardOpenNoRow"; Act: Option
            Current,First,Next,Last,Previous,GoToKey,PartFilterNo,
            PartFilterName,PartCurrentKey,PartDescending,HostFilterNo,HostFilterName,HostNo,Close,
            OKAction; Arg: Text)
    begin
        Call84196(Name, H, Act, Arg);
        Read84196(Name + '_cur', H, Act::Current);
    end;

    [TryFunction]
    local procedure TryStep84198(var H: TestPage "LT NCL CH CardStored"; Act: Option
            Current,First,Next,Last,Previous,GoToKey,PartFilterNo,
            PartFilterName,PartCurrentKey,PartDescending,HostFilterNo,HostFilterName,HostNo,Close,
            OKAction; Arg: Text; var Result: Text)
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
            Act::HostFilterName:
                H.Filter.SetFilter(Name, Arg);
            Act::HostNo:
                Result := H.HostNo.Value();
            Act::Close:
                H.Close();
            Act::OKAction:
                H.OK().Invoke();
        end;
    end;

    // Observes the call's answer (or its error) as Name, then the log of the call as Name_log.
    local procedure Call84198(Name: Text; var H: TestPage "LT NCL CH CardStored"; Act: Option
            Current,First,Next,Last,Previous,GoToKey,PartFilterNo,
            PartFilterName,PartCurrentKey,PartDescending,HostFilterNo,HostFilterName,HostNo,Close,
            OKAction; Arg: Text)
    var
        Result: Text;
    begin
        ClearLastError();
        if TryStep84198(H, Act, Arg, Result) then
            Observer.Observe(Name, Result)
        else
            Observer.ObserveError(Name);
        Observer.Observe(Name + '_log', Log.Take());
    end;

    // Observes a read with no log of its own (the part's current row, a property).
    local procedure Read84198(Name: Text; var H: TestPage "LT NCL CH CardStored"; Act: Option
            Current,First,Next,Last,Previous,GoToKey,PartFilterNo,
            PartFilterName,PartCurrentKey,PartDescending,HostFilterNo,HostFilterName,HostNo,Close,
            OKAction)
    var
        Result: Text;
    begin
        ClearLastError();
        if TryStep84198(H, Act, '', Result) then
            Observer.Observe(Name, Result)
        else
            Observer.ObserveError(Name);
    end;

    // A call, then the part's current row as Name_cur.
    local procedure Step84198(Name: Text; var H: TestPage "LT NCL CH CardStored"; Act: Option
            Current,First,Next,Last,Previous,GoToKey,PartFilterNo,
            PartFilterName,PartCurrentKey,PartDescending,HostFilterNo,HostFilterName,HostNo,Close,
            OKAction; Arg: Text)
    begin
        Call84198(Name, H, Act, Arg);
        Read84198(Name + '_cur', H, Act::Current);
    end;

    [Test]
    procedure CardNoRow_ThenHostFilterH_Close()
    var
        H: TestPage "LT NCL Card No Row";
    begin
        Initialize();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', Log.Take());
        H.OpenView();
        Observer.Observe('open', Log.Take());
        Read84184('current', H, Act::Current);
        Step84184('host_no', H, Act::HostNo, '');
        Step84184('call', H, Act::HostFilterNo, 'H');
        Step84184('host_no_after', H, Act::HostNo, '');
        Step84184('first', H, Act::First, '');
        Call84184('close', H, Act::Close, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('host_no', '');
        Observer.Expect('host_no_log', '');
        Observer.Expect('host_no_cur', 'R1');
        Observer.Expect('call', 'ok');
        Observer.Expect('call_log', '');
        Observer.Expect('call_cur', 'R1');
        Observer.Expect('host_no_after', '');
        Observer.Expect('host_no_after_log', '');
        Observer.Expect('host_no_after_cur', 'R1');
        Observer.Expect('first', 'Yes');
        Observer.Expect('first_log', '');
        Observer.Expect('first_cur', 'R1');
        Observer.Expect('close', 'ok');
        Observer.Expect('close_log', '');
        Observer.Verify();
    end;

    [Test]
    procedure CardNoRow_ThenHostFilterName_Close()
    var
        H: TestPage "LT NCL Card No Row";
    begin
        Initialize();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', Log.Take());
        H.OpenView();
        Observer.Observe('open', Log.Take());
        Read84184('current', H, Act::Current);
        Step84184('call', H, Act::HostFilterName, 'bravo');
        Step84184('host_no_after', H, Act::HostNo, '');
        Step84184('first', H, Act::First, '');
        Call84184('close', H, Act::Close, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('call', 'ok');
        Observer.Expect('call_log', '');
        Observer.Expect('call_cur', 'R1');
        Observer.Expect('host_no_after', '');
        Observer.Expect('host_no_after_log', '');
        Observer.Expect('host_no_after_cur', 'R1');
        Observer.Expect('first', 'Yes');
        Observer.Expect('first_log', '');
        Observer.Expect('first_cur', 'R1');
        Observer.Expect('close', 'ok');
        Observer.Expect('close_log', '');
        Observer.Verify();
    end;

    [Test]
    procedure CardNoRow_ThenHostFilterXThenCleared_Close()
    var
        H: TestPage "LT NCL Card No Row";
    begin
        Initialize();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', Log.Take());
        H.OpenView();
        Observer.Observe('open', Log.Take());
        Read84184('current', H, Act::Current);
        Step84184('call', H, Act::HostFilterNo, 'X');
        Step84184('call2', H, Act::HostFilterNo, '');
        Step84184('first', H, Act::First, '');
        Call84184('close', H, Act::Close, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('call', 'ok');
        Observer.Expect('call_log', '');
        Observer.Expect('call_cur', 'R1');
        Observer.Expect('call2', 'ok');
        Observer.Expect('call2_log', '');
        Observer.Expect('call2_cur', 'R1');
        Observer.Expect('first', 'Yes');
        Observer.Expect('first_log', '');
        Observer.Expect('first_cur', 'R1');
        Observer.Expect('close', 'ok');
        Observer.Expect('close_log', '');
        Observer.Verify();
    end;

    [Test]
    procedure CardNoRow_ThenPartFilterR1OrR2_Close()
    var
        H: TestPage "LT NCL Card No Row";
    begin
        Initialize();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', Log.Take());
        H.OpenView();
        Observer.Observe('open', Log.Take());
        Read84184('current', H, Act::Current);
        Step84184('call', H, Act::PartFilterNo, 'R1|R2');
        Step84184('first', H, Act::First, '');
        Call84184('close', H, Act::Close, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('call', 'ok');
        Observer.Expect('call_log', 'F:-=Yes;R:R1;N:1=1;R:R2;N:1=0;');
        Observer.Expect('call_cur', 'R1');
        Observer.Expect('first', 'Yes');
        Observer.Expect('first_log', '');
        Observer.Expect('first_cur', 'R1');
        Observer.Expect('close', 'ok');
        Observer.Expect('close_log', 'R:R1;');
        Observer.Verify();
    end;

    [Test]
    procedure CardNoRow_ThenPartFilterNotR1_Close()
    var
        H: TestPage "LT NCL Card No Row";
    begin
        Initialize();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', Log.Take());
        H.OpenView();
        Observer.Observe('open', Log.Take());
        Read84184('current', H, Act::Current);
        Step84184('call', H, Act::PartFilterNo, '<>R1');
        Step84184('first', H, Act::First, '');
        Call84184('close', H, Act::Close, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('call', 'ok');
        Observer.Expect('call_log', 'F:-=Yes;R:R2;N:1=1;R:R3;N:1=0;');
        Observer.Expect('call_cur', 'R2');
        Observer.Expect('first', 'Yes');
        Observer.Expect('first_log', '');
        Observer.Expect('first_cur', 'R2');
        Observer.Expect('close', 'ok');
        Observer.Expect('close_log', 'R:R2;');
        Observer.Verify();
    end;

    [Test]
    procedure CardNoRow_ThenPartFilterR2Only_Close()
    var
        H: TestPage "LT NCL Card No Row";
    begin
        Initialize();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', Log.Take());
        H.OpenView();
        Observer.Observe('open', Log.Take());
        Read84184('current', H, Act::Current);
        Step84184('call', H, Act::PartFilterNo, 'R2');
        Step84184('first', H, Act::First, '');
        Call84184('close', H, Act::Close, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('call', 'ok');
        Observer.Expect('call_log', 'F:-=Yes;R:R2;N:1=0;');
        Observer.Expect('call_cur', 'R2');
        Observer.Expect('first', 'Yes');
        Observer.Expect('first_log', '');
        Observer.Expect('first_cur', 'R2');
        Observer.Expect('close', 'ok');
        Observer.Expect('close_log', '');
        Observer.Verify();
    end;

    [Test]
    procedure CardNoRow_ThenPartFilterAfterR1_Close()
    var
        H: TestPage "LT NCL Card No Row";
    begin
        Initialize();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', Log.Take());
        H.OpenView();
        Observer.Observe('open', Log.Take());
        Read84184('current', H, Act::Current);
        Step84184('call', H, Act::PartFilterNo, '>R1');
        Step84184('first', H, Act::First, '');
        Call84184('close', H, Act::Close, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('call', 'ok');
        Observer.Expect('call_log', 'F:-=Yes;R:R2;N:1=1;R:R3;N:1=0;');
        Observer.Expect('call_cur', 'R2');
        Observer.Expect('first', 'Yes');
        Observer.Expect('first_log', '');
        Observer.Expect('first_cur', 'R2');
        Observer.Expect('close', 'ok');
        Observer.Expect('close_log', 'R:R2;');
        Observer.Verify();
    end;

    [Test]
    procedure CardNoRow_ThenPartFilterR2OrR3_Close()
    var
        H: TestPage "LT NCL Card No Row";
    begin
        Initialize();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', Log.Take());
        H.OpenView();
        Observer.Observe('open', Log.Take());
        Read84184('current', H, Act::Current);
        Step84184('call', H, Act::PartFilterNo, 'R2|R3');
        Step84184('first', H, Act::First, '');
        Call84184('close', H, Act::Close, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('call', 'ok');
        Observer.Expect('call_log', 'F:-=Yes;R:R2;N:1=1;R:R3;N:1=0;');
        Observer.Expect('call_cur', 'R2');
        Observer.Expect('first', 'Yes');
        Observer.Expect('first_log', '');
        Observer.Expect('first_cur', 'R2');
        Observer.Expect('close', 'ok');
        Observer.Expect('close_log', 'R:R2;');
        Observer.Verify();
    end;

    [Test]
    procedure CardNoRow_ThenPartFilterR2Open_Close()
    var
        H: TestPage "LT NCL Card No Row";
    begin
        Initialize();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', Log.Take());
        H.OpenView();
        Observer.Observe('open', Log.Take());
        Read84184('current', H, Act::Current);
        Step84184('call', H, Act::PartFilterNo, 'R2..');
        Step84184('first', H, Act::First, '');
        Call84184('close', H, Act::Close, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('call', 'ok');
        Observer.Expect('call_log', 'F:-=Yes;R:R2;N:1=1;R:R3;N:1=0;');
        Observer.Expect('call_cur', 'R2');
        Observer.Expect('first', 'Yes');
        Observer.Expect('first_log', '');
        Observer.Expect('first_cur', 'R2');
        Observer.Expect('close', 'ok');
        Observer.Expect('close_log', 'R:R2;');
        Observer.Verify();
    end;

    [Test]
    procedure CardNoRow_ThenPartFilterCleared_Close()
    var
        H: TestPage "LT NCL Card No Row";
    begin
        Initialize();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', Log.Take());
        H.OpenView();
        Observer.Observe('open', Log.Take());
        Read84184('current', H, Act::Current);
        Step84184('call', H, Act::PartFilterNo, 'R2..R3');
        Step84184('call2', H, Act::PartFilterNo, '');
        Step84184('first', H, Act::First, '');
        Call84184('close', H, Act::Close, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('call', 'ok');
        Observer.Expect('call_log', 'F:-=Yes;R:R2;N:1=1;R:R3;N:1=0;');
        Observer.Expect('call_cur', 'R2');
        Observer.Expect('call2', 'ok');
        Observer.Expect('call2_log', 'F:-=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;');
        Observer.Expect('call2_cur', 'R1');
        Observer.Expect('first', 'Yes');
        Observer.Expect('first_log', '');
        Observer.Expect('first_cur', 'R1');
        Observer.Expect('close', 'ok');
        Observer.Expect('close_log', 'R:R1;');
        Observer.Verify();
    end;

    [Test]
    procedure CardNoRow_ThenSetCurrentKeyThenLast_Close()
    var
        H: TestPage "LT NCL Card No Row";
    begin
        Initialize();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', Log.Take());
        H.OpenView();
        Observer.Observe('open', Log.Take());
        Read84184('current', H, Act::Current);
        Step84184('call', H, Act::PartCurrentKey, '');
        Step84184('last', H, Act::Last, '');
        Call84184('close', H, Act::Close, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('call', 'ok');
        Observer.Expect('call_log', 'F:-=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;');
        Observer.Expect('call_cur', 'R1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('last_log', '');
        Observer.Expect('last_cur', 'R3');
        Observer.Expect('close', 'ok');
        Observer.Expect('close_log', '');
        Observer.Verify();
    end;

    [Test]
    procedure CardNoRow_ThenDescendingThenLast_Close()
    var
        H: TestPage "LT NCL Card No Row";
    begin
        Initialize();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', Log.Take());
        H.OpenView();
        Observer.Observe('open', Log.Take());
        Read84184('current', H, Act::Current);
        Step84184('call', H, Act::PartDescending, '');
        Step84184('last', H, Act::Last, '');
        Call84184('close', H, Act::Close, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('call', 'ok');
        Observer.Expect('call_log', 'F:-=Yes;R:R3;N:1=1;R:R2;N:1=1;R:R1;N:1=0;');
        Observer.Expect('call_cur', 'R3');
        Observer.Expect('last', 'Yes');
        Observer.Expect('last_log', '');
        Observer.Expect('last_cur', 'R1');
        Observer.Expect('close', 'ok');
        Observer.Expect('close_log', '');
        Observer.Verify();
    end;

    [Test]
    procedure CardNoRow_ThenNext_Close()
    var
        H: TestPage "LT NCL Card No Row";
    begin
        Initialize();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', Log.Take());
        H.OpenView();
        Observer.Observe('open', Log.Take());
        Read84184('current', H, Act::Current);
        Step84184('next', H, Act::Next, '');
        Call84184('close', H, Act::Close, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('next', 'Yes');
        Observer.Expect('next_log', '');
        Observer.Expect('next_cur', 'R2');
        Observer.Expect('close', 'ok');
        Observer.Expect('close_log', 'R:R2;');
        Observer.Verify();
    end;

    [Test]
    procedure CardNoRow_ThenPrevious_Close()
    var
        H: TestPage "LT NCL Card No Row";
    begin
        Initialize();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', Log.Take());
        H.OpenView();
        Observer.Observe('open', Log.Take());
        Read84184('current', H, Act::Current);
        Step84184('previous', H, Act::Previous, '');
        Call84184('close', H, Act::Close, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('previous', 'No');
        Observer.Expect('previous_log', '');
        Observer.Expect('previous_cur', 'R1');
        Observer.Expect('close', 'ok');
        Observer.Expect('close_log', '');
        Observer.Verify();
    end;

    [Test]
    procedure CardNoRow_ThenCallSequence_Close()
    var
        H: TestPage "LT NCL Card No Row";
    begin
        Initialize();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', Log.Take());
        H.OpenView();
        Observer.Observe('open', Log.Take());
        Read84184('current', H, Act::Current);
        Step84184('first', H, Act::First, '');
        Step84184('next', H, Act::Next, '');
        Step84184('last', H, Act::Last, '');
        Step84184('previous', H, Act::Previous, '');
        Step84184('gotokey', H, Act::GoToKey, 'R2');
        Step84184('filter', H, Act::PartFilterNo, 'R2..R3');
        Step84184('first2', H, Act::First, '');
        Call84184('close', H, Act::Close, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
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

    [Test]
    procedure DocNoRow_ThenCallSequence_Close()
    var
        H: TestPage "LT NCL Doc No Row";
    begin
        Initialize();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', Log.Take());
        H.OpenView();
        Observer.Observe('open', Log.Take());
        Read84185('current', H, Act::Current);
        Step84185('first', H, Act::First, '');
        Step84185('next', H, Act::Next, '');
        Step84185('last', H, Act::Last, '');
        Step84185('previous', H, Act::Previous, '');
        Step84185('gotokey', H, Act::GoToKey, 'R2');
        Step84185('filter', H, Act::PartFilterNo, 'R2..R3');
        Step84185('first2', H, Act::First, '');
        Call84185('close', H, Act::Close, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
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

    [Test]
    procedure ListPlusNoRow_ThenCallSequence_Close()
    var
        H: TestPage "LT NCL ListPlus No Row";
    begin
        Initialize();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', Log.Take());
        H.OpenView();
        Observer.Observe('open', Log.Take());
        Read84186('current', H, Act::Current);
        Step84186('first', H, Act::First, '');
        Step84186('next', H, Act::Next, '');
        Step84186('last', H, Act::Last, '');
        Step84186('previous', H, Act::Previous, '');
        Step84186('gotokey', H, Act::GoToKey, 'R2');
        Step84186('filter', H, Act::PartFilterNo, 'R2..R3');
        Step84186('first2', H, Act::First, '');
        Call84186('close', H, Act::Close, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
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

    [Test]
    procedure CardOpenNoRow_ThenCallSequence_Close()
    var
        H: TestPage "LT NCL Card Open No Row";
    begin
        Initialize();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', Log.Take());
        H.OpenView();
        Observer.Observe('open', Log.Take());
        Read84187('current', H, Act::Current);
        Step84187('first', H, Act::First, '');
        Step84187('next', H, Act::Next, '');
        Step84187('last', H, Act::Last, '');
        Step84187('previous', H, Act::Previous, '');
        Step84187('gotokey', H, Act::GoToKey, 'R2');
        Step84187('filter', H, Act::PartFilterNo, 'R2..R3');
        Step84187('first2', H, Act::First, '');
        Call84187('close', H, Act::Close, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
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

    [Test]
    procedure CardStored_ThenCallSequence_Close()
    var
        H: TestPage "LT NCL Card Stored";
    begin
        Initialize();
        InsertStoredRows();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', Log.Take());
        H.OpenView();
        Observer.Observe('open', Log.Take());
        Read84188('current', H, Act::Current);
        Step84188('first', H, Act::First, '');
        Step84188('next', H, Act::Next, '');
        Step84188('last', H, Act::Last, '');
        Step84188('previous', H, Act::Previous, '');
        Step84188('gotokey', H, Act::GoToKey, 'R2');
        Step84188('filter', H, Act::PartFilterNo, 'R2..R3');
        Step84188('first2', H, Act::First, '');
        Call84188('close', H, Act::Close, '');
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

    [Test]
    procedure FirstOpen_CardNoRow_ThenCallSequence_Close()
    var
        H: TestPage "LT NCL CH CardNoRow";
    begin
        Initialize();
        H.OpenView();
        Observer.Observe('open', Log.Take());
        Read84190('current', H, Act::Current);
        Step84190('first', H, Act::First, '');
        Step84190('next', H, Act::Next, '');
        Step84190('last', H, Act::Last, '');
        Step84190('previous', H, Act::Previous, '');
        Step84190('gotokey', H, Act::GoToKey, 'R2');
        Step84190('filter', H, Act::PartFilterNo, 'R2..R3');
        Step84190('first2', H, Act::First, '');
        Call84190('close', H, Act::Close, '');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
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

    [Test]
    procedure FirstOpen_DocNoRow_ThenCallSequence_Close()
    var
        H: TestPage "LT NCL CH DocNoRow";
    begin
        Initialize();
        H.OpenView();
        Observer.Observe('open', Log.Take());
        Read84192('current', H, Act::Current);
        Step84192('first', H, Act::First, '');
        Step84192('next', H, Act::Next, '');
        Step84192('last', H, Act::Last, '');
        Step84192('previous', H, Act::Previous, '');
        Step84192('gotokey', H, Act::GoToKey, 'R2');
        Step84192('filter', H, Act::PartFilterNo, 'R2..R3');
        Step84192('first2', H, Act::First, '');
        Call84192('close', H, Act::Close, '');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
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

    [Test]
    procedure FirstOpen_ListPlusNoRow_ThenCallSequence_Close()
    var
        H: TestPage "LT NCL CH ListPlusNoRow";
    begin
        Initialize();
        H.OpenView();
        Observer.Observe('open', Log.Take());
        Read84194('current', H, Act::Current);
        Step84194('first', H, Act::First, '');
        Step84194('next', H, Act::Next, '');
        Step84194('last', H, Act::Last, '');
        Step84194('previous', H, Act::Previous, '');
        Step84194('gotokey', H, Act::GoToKey, 'R2');
        Step84194('filter', H, Act::PartFilterNo, 'R2..R3');
        Step84194('first2', H, Act::First, '');
        Call84194('close', H, Act::Close, '');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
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

    [Test]
    procedure FirstOpen_CardOpenNoRow_ThenCallSequence_Close()
    var
        H: TestPage "LT NCL CH CardOpenNoRow";
    begin
        Initialize();
        H.OpenView();
        Observer.Observe('open', Log.Take());
        Read84196('current', H, Act::Current);
        Step84196('first', H, Act::First, '');
        Step84196('next', H, Act::Next, '');
        Step84196('last', H, Act::Last, '');
        Step84196('previous', H, Act::Previous, '');
        Step84196('gotokey', H, Act::GoToKey, 'R2');
        Step84196('filter', H, Act::PartFilterNo, 'R2..R3');
        Step84196('first2', H, Act::First, '');
        Call84196('close', H, Act::Close, '');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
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

    [Test]
    procedure FirstOpen_CardStored_ThenCallSequence_Close()
    var
        H: TestPage "LT NCL CH CardStored";
    begin
        Initialize();
        InsertStoredRows();
        H.OpenView();
        Observer.Observe('open', Log.Take());
        Read84198('current', H, Act::Current);
        Step84198('first', H, Act::First, '');
        Step84198('next', H, Act::Next, '');
        Step84198('last', H, Act::Last, '');
        Step84198('previous', H, Act::Previous, '');
        Step84198('gotokey', H, Act::GoToKey, 'R2');
        Step84198('filter', H, Act::PartFilterNo, 'R2..R3');
        Step84198('first2', H, Act::First, '');
        Call84198('close', H, Act::Close, '');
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

    [Test]
    procedure CardNoRow_ReadsOnly_Close()
    var
        H: TestPage "LT NCL Card No Row";
    begin
        Initialize();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', Log.Take());
        H.OpenView();
        Observer.Observe('open', Log.Take());
        Read84184('current', H, Act::Current);
        Call84184('close', H, Act::Close, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('close', 'ok');
        Observer.Expect('close_log', '');
        Observer.Verify();
    end;

    [Test]
    procedure CardNoRow_PartFilterMoves_Close()
    var
        H: TestPage "LT NCL Card No Row";
    begin
        Initialize();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', Log.Take());
        H.OpenView();
        Observer.Observe('open', Log.Take());
        Read84184('current', H, Act::Current);
        Call84184('call', H, Act::PartFilterNo, 'R2..R3');
        Call84184('close', H, Act::Close, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('call', 'ok');
        Observer.Expect('call_log', 'F:-=Yes;R:R2;N:1=1;R:R3;N:1=0;');
        Observer.Expect('close', 'ok');
        Observer.Expect('close_log', 'R:R2;');
        Observer.Verify();
    end;

    [Test]
    procedure CardNoRow_PartFilterStays_Close()
    var
        H: TestPage "LT NCL Card No Row";
    begin
        Initialize();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', Log.Take());
        H.OpenView();
        Observer.Observe('open', Log.Take());
        Read84184('current', H, Act::Current);
        Call84184('call', H, Act::PartFilterNo, 'R1|R2');
        Call84184('close', H, Act::Close, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('call', 'ok');
        Observer.Expect('call_log', 'F:-=Yes;R:R1;N:1=1;R:R2;N:1=0;');
        Observer.Expect('close', 'ok');
        Observer.Expect('close_log', 'R:R1;');
        Observer.Verify();
    end;

    [Test]
    procedure CardNoRow_First_Close()
    var
        H: TestPage "LT NCL Card No Row";
    begin
        Initialize();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', Log.Take());
        H.OpenView();
        Observer.Observe('open', Log.Take());
        Read84184('current', H, Act::Current);
        Call84184('call', H, Act::First, '');
        Call84184('close', H, Act::Close, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('call', 'Yes');
        Observer.Expect('call_log', '');
        Observer.Expect('close', 'ok');
        Observer.Expect('close_log', '');
        Observer.Verify();
    end;

    [Test]
    procedure CardNoRow_Next_Close()
    var
        H: TestPage "LT NCL Card No Row";
    begin
        Initialize();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', Log.Take());
        H.OpenView();
        Observer.Observe('open', Log.Take());
        Read84184('current', H, Act::Current);
        Call84184('call', H, Act::Next, '');
        Call84184('close', H, Act::Close, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('call', 'Yes');
        Observer.Expect('call_log', '');
        Observer.Expect('close', 'ok');
        Observer.Expect('close_log', 'R:R2;');
        Observer.Verify();
    end;

    [Test]
    procedure CardNoRow_Last_Close()
    var
        H: TestPage "LT NCL Card No Row";
    begin
        Initialize();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', Log.Take());
        H.OpenView();
        Observer.Observe('open', Log.Take());
        Read84184('current', H, Act::Current);
        Call84184('call', H, Act::Last, '');
        Call84184('close', H, Act::Close, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('call', 'Yes');
        Observer.Expect('call_log', '');
        Observer.Expect('close', 'ok');
        Observer.Expect('close_log', 'R:R3;');
        Observer.Verify();
    end;

    [Test]
    procedure CardNoRow_Previous_Close()
    var
        H: TestPage "LT NCL Card No Row";
    begin
        Initialize();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', Log.Take());
        H.OpenView();
        Observer.Observe('open', Log.Take());
        Read84184('current', H, Act::Current);
        Call84184('call', H, Act::Previous, '');
        Call84184('close', H, Act::Close, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('call', 'No');
        Observer.Expect('call_log', '');
        Observer.Expect('close', 'ok');
        Observer.Expect('close_log', '');
        Observer.Verify();
    end;

    [Test]
    procedure CardNoRow_GoToKey_Close()
    var
        H: TestPage "LT NCL Card No Row";
    begin
        Initialize();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', Log.Take());
        H.OpenView();
        Observer.Observe('open', Log.Take());
        Read84184('current', H, Act::Current);
        Call84184('call', H, Act::GoToKey, 'R2');
        Call84184('close', H, Act::Close, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('call', 'Yes');
        Observer.Expect('call_log', '');
        Observer.Expect('close', 'ok');
        Observer.Expect('close_log', 'R:R2;');
        Observer.Verify();
    end;

    [Test]
    procedure CardNoRow_SetCurrentKeyThenLast_Close()
    var
        H: TestPage "LT NCL Card No Row";
    begin
        Initialize();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', Log.Take());
        H.OpenView();
        Observer.Observe('open', Log.Take());
        Read84184('current', H, Act::Current);
        Call84184('call', H, Act::PartCurrentKey, '');
        Call84184('last', H, Act::Last, '');
        Call84184('close', H, Act::Close, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('call', 'ok');
        Observer.Expect('call_log', 'F:-=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;');
        Observer.Expect('last', 'Yes');
        Observer.Expect('last_log', '');
        Observer.Expect('close', 'ok');
        Observer.Expect('close_log', '');
        Observer.Verify();
    end;

    [Test]
    procedure CardNoRow_Descending_Close()
    var
        H: TestPage "LT NCL Card No Row";
    begin
        Initialize();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', Log.Take());
        H.OpenView();
        Observer.Observe('open', Log.Take());
        Read84184('current', H, Act::Current);
        Call84184('call', H, Act::PartDescending, '');
        Call84184('close', H, Act::Close, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('call', 'ok');
        Observer.Expect('call_log', 'F:-=Yes;R:R3;N:1=1;R:R2;N:1=1;R:R1;N:1=0;');
        Observer.Expect('close', 'ok');
        Observer.Expect('close_log', 'R:R3;');
        Observer.Verify();
    end;

    [Test]
    procedure CardNoRow_HostFilter_Close()
    var
        H: TestPage "LT NCL Card No Row";
    begin
        Initialize();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', Log.Take());
        H.OpenView();
        Observer.Observe('open', Log.Take());
        Read84184('current', H, Act::Current);
        Call84184('call', H, Act::HostFilterNo, 'H');
        Call84184('close', H, Act::Close, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('call', 'ok');
        Observer.Expect('call_log', '');
        Observer.Expect('close', 'ok');
        Observer.Expect('close_log', '');
        Observer.Verify();
    end;

    [Test]
    procedure CardNoRow_ReadsOnly_OK()
    var
        H: TestPage "LT NCL Card No Row";
    begin
        Initialize();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', Log.Take());
        H.OpenView();
        Observer.Observe('open', Log.Take());
        Read84184('current', H, Act::Current);
        Call84184('ok', H, Act::OKAction, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('ok', 'ok');
        Observer.Expect('ok_log', '');
        Observer.Verify();
    end;

    [Test]
    procedure CardNoRow_Next_OK()
    var
        H: TestPage "LT NCL Card No Row";
    begin
        Initialize();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', Log.Take());
        H.OpenView();
        Observer.Observe('open', Log.Take());
        Read84184('current', H, Act::Current);
        Call84184('call', H, Act::Next, '');
        Call84184('ok', H, Act::OKAction, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('call', 'Yes');
        Observer.Expect('call_log', '');
        Observer.Expect('ok', 'ok');
        Observer.Expect('ok_log', 'R:R2;');
        Observer.Verify();
    end;

    [Test]
    procedure CardNoRow_PartFilterMoves_OK()
    var
        H: TestPage "LT NCL Card No Row";
    begin
        Initialize();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', Log.Take());
        H.OpenView();
        Observer.Observe('open', Log.Take());
        Read84184('current', H, Act::Current);
        Call84184('call', H, Act::PartFilterNo, 'R2..R3');
        Call84184('ok', H, Act::OKAction, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('call', 'ok');
        Observer.Expect('call_log', 'F:-=Yes;R:R2;N:1=1;R:R3;N:1=0;');
        Observer.Expect('ok', 'ok');
        Observer.Expect('ok_log', 'R:R2;');
        Observer.Verify();
    end;

    [Test]
    procedure DocNoRow_ReadsOnly_Close()
    var
        H: TestPage "LT NCL Doc No Row";
    begin
        Initialize();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', Log.Take());
        H.OpenView();
        Observer.Observe('open', Log.Take());
        Read84185('current', H, Act::Current);
        Call84185('close', H, Act::Close, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('close', 'ok');
        Observer.Expect('close_log', '');
        Observer.Verify();
    end;

    [Test]
    procedure DocNoRow_PartFilterMoves_Close()
    var
        H: TestPage "LT NCL Doc No Row";
    begin
        Initialize();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', Log.Take());
        H.OpenView();
        Observer.Observe('open', Log.Take());
        Read84185('current', H, Act::Current);
        Call84185('call', H, Act::PartFilterNo, 'R2..R3');
        Call84185('close', H, Act::Close, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('call', 'ok');
        Observer.Expect('call_log', 'F:-=Yes;R:R2;N:1=1;R:R3;N:1=0;');
        Observer.Expect('close', 'ok');
        Observer.Expect('close_log', 'R:R2;');
        Observer.Verify();
    end;

    [Test]
    procedure DocNoRow_PartFilterStays_Close()
    var
        H: TestPage "LT NCL Doc No Row";
    begin
        Initialize();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', Log.Take());
        H.OpenView();
        Observer.Observe('open', Log.Take());
        Read84185('current', H, Act::Current);
        Call84185('call', H, Act::PartFilterNo, 'R1|R2');
        Call84185('close', H, Act::Close, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('call', 'ok');
        Observer.Expect('call_log', 'F:-=Yes;R:R1;N:1=1;R:R2;N:1=0;');
        Observer.Expect('close', 'ok');
        Observer.Expect('close_log', 'R:R1;');
        Observer.Verify();
    end;

    [Test]
    procedure DocNoRow_First_Close()
    var
        H: TestPage "LT NCL Doc No Row";
    begin
        Initialize();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', Log.Take());
        H.OpenView();
        Observer.Observe('open', Log.Take());
        Read84185('current', H, Act::Current);
        Call84185('call', H, Act::First, '');
        Call84185('close', H, Act::Close, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('call', 'Yes');
        Observer.Expect('call_log', '');
        Observer.Expect('close', 'ok');
        Observer.Expect('close_log', '');
        Observer.Verify();
    end;

    [Test]
    procedure DocNoRow_Next_Close()
    var
        H: TestPage "LT NCL Doc No Row";
    begin
        Initialize();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', Log.Take());
        H.OpenView();
        Observer.Observe('open', Log.Take());
        Read84185('current', H, Act::Current);
        Call84185('call', H, Act::Next, '');
        Call84185('close', H, Act::Close, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('call', 'Yes');
        Observer.Expect('call_log', '');
        Observer.Expect('close', 'ok');
        Observer.Expect('close_log', 'R:R2;');
        Observer.Verify();
    end;

    [Test]
    procedure DocNoRow_Last_Close()
    var
        H: TestPage "LT NCL Doc No Row";
    begin
        Initialize();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', Log.Take());
        H.OpenView();
        Observer.Observe('open', Log.Take());
        Read84185('current', H, Act::Current);
        Call84185('call', H, Act::Last, '');
        Call84185('close', H, Act::Close, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('call', 'Yes');
        Observer.Expect('call_log', '');
        Observer.Expect('close', 'ok');
        Observer.Expect('close_log', 'R:R3;');
        Observer.Verify();
    end;

    [Test]
    procedure DocNoRow_Previous_Close()
    var
        H: TestPage "LT NCL Doc No Row";
    begin
        Initialize();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', Log.Take());
        H.OpenView();
        Observer.Observe('open', Log.Take());
        Read84185('current', H, Act::Current);
        Call84185('call', H, Act::Previous, '');
        Call84185('close', H, Act::Close, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('call', 'No');
        Observer.Expect('call_log', '');
        Observer.Expect('close', 'ok');
        Observer.Expect('close_log', '');
        Observer.Verify();
    end;

    [Test]
    procedure DocNoRow_GoToKey_Close()
    var
        H: TestPage "LT NCL Doc No Row";
    begin
        Initialize();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', Log.Take());
        H.OpenView();
        Observer.Observe('open', Log.Take());
        Read84185('current', H, Act::Current);
        Call84185('call', H, Act::GoToKey, 'R2');
        Call84185('close', H, Act::Close, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('call', 'Yes');
        Observer.Expect('call_log', '');
        Observer.Expect('close', 'ok');
        Observer.Expect('close_log', 'R:R2;');
        Observer.Verify();
    end;

    [Test]
    procedure DocNoRow_SetCurrentKeyThenLast_Close()
    var
        H: TestPage "LT NCL Doc No Row";
    begin
        Initialize();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', Log.Take());
        H.OpenView();
        Observer.Observe('open', Log.Take());
        Read84185('current', H, Act::Current);
        Call84185('call', H, Act::PartCurrentKey, '');
        Call84185('last', H, Act::Last, '');
        Call84185('close', H, Act::Close, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('call', 'ok');
        Observer.Expect('call_log', 'F:-=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;');
        Observer.Expect('last', 'Yes');
        Observer.Expect('last_log', '');
        Observer.Expect('close', 'ok');
        Observer.Expect('close_log', '');
        Observer.Verify();
    end;

    [Test]
    procedure DocNoRow_Descending_Close()
    var
        H: TestPage "LT NCL Doc No Row";
    begin
        Initialize();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', Log.Take());
        H.OpenView();
        Observer.Observe('open', Log.Take());
        Read84185('current', H, Act::Current);
        Call84185('call', H, Act::PartDescending, '');
        Call84185('close', H, Act::Close, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('call', 'ok');
        Observer.Expect('call_log', 'F:-=Yes;R:R3;N:1=1;R:R2;N:1=1;R:R1;N:1=0;');
        Observer.Expect('close', 'ok');
        Observer.Expect('close_log', 'R:R3;');
        Observer.Verify();
    end;

    [Test]
    procedure DocNoRow_HostFilter_Close()
    var
        H: TestPage "LT NCL Doc No Row";
    begin
        Initialize();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', Log.Take());
        H.OpenView();
        Observer.Observe('open', Log.Take());
        Read84185('current', H, Act::Current);
        Call84185('call', H, Act::HostFilterNo, 'H');
        Call84185('close', H, Act::Close, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('call', 'ok');
        Observer.Expect('call_log', '');
        Observer.Expect('close', 'ok');
        Observer.Expect('close_log', '');
        Observer.Verify();
    end;

    [Test]
    procedure DocNoRow_ReadsOnly_OK()
    var
        H: TestPage "LT NCL Doc No Row";
    begin
        Initialize();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', Log.Take());
        H.OpenView();
        Observer.Observe('open', Log.Take());
        Read84185('current', H, Act::Current);
        Call84185('ok', H, Act::OKAction, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('ok', 'ok');
        Observer.Expect('ok_log', '');
        Observer.Verify();
    end;

    [Test]
    procedure DocNoRow_Next_OK()
    var
        H: TestPage "LT NCL Doc No Row";
    begin
        Initialize();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', Log.Take());
        H.OpenView();
        Observer.Observe('open', Log.Take());
        Read84185('current', H, Act::Current);
        Call84185('call', H, Act::Next, '');
        Call84185('ok', H, Act::OKAction, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('call', 'Yes');
        Observer.Expect('call_log', '');
        Observer.Expect('ok', 'ok');
        Observer.Expect('ok_log', 'R:R2;');
        Observer.Verify();
    end;

    [Test]
    procedure DocNoRow_PartFilterMoves_OK()
    var
        H: TestPage "LT NCL Doc No Row";
    begin
        Initialize();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', Log.Take());
        H.OpenView();
        Observer.Observe('open', Log.Take());
        Read84185('current', H, Act::Current);
        Call84185('call', H, Act::PartFilterNo, 'R2..R3');
        Call84185('ok', H, Act::OKAction, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('call', 'ok');
        Observer.Expect('call_log', 'F:-=Yes;R:R2;N:1=1;R:R3;N:1=0;');
        Observer.Expect('ok', 'ok');
        Observer.Expect('ok_log', 'R:R2;');
        Observer.Verify();
    end;

    [Test]
    procedure ListPlusNoRow_ReadsOnly_Close()
    var
        H: TestPage "LT NCL ListPlus No Row";
    begin
        Initialize();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', Log.Take());
        H.OpenView();
        Observer.Observe('open', Log.Take());
        Read84186('current', H, Act::Current);
        Call84186('close', H, Act::Close, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('close', 'ok');
        Observer.Expect('close_log', '');
        Observer.Verify();
    end;

    [Test]
    procedure ListPlusNoRow_PartFilterMoves_Close()
    var
        H: TestPage "LT NCL ListPlus No Row";
    begin
        Initialize();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', Log.Take());
        H.OpenView();
        Observer.Observe('open', Log.Take());
        Read84186('current', H, Act::Current);
        Call84186('call', H, Act::PartFilterNo, 'R2..R3');
        Call84186('close', H, Act::Close, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('call', 'ok');
        Observer.Expect('call_log', 'F:-=Yes;R:R2;N:1=1;R:R3;N:1=0;');
        Observer.Expect('close', 'ok');
        Observer.Expect('close_log', 'R:R2;');
        Observer.Verify();
    end;

    [Test]
    procedure ListPlusNoRow_PartFilterStays_Close()
    var
        H: TestPage "LT NCL ListPlus No Row";
    begin
        Initialize();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', Log.Take());
        H.OpenView();
        Observer.Observe('open', Log.Take());
        Read84186('current', H, Act::Current);
        Call84186('call', H, Act::PartFilterNo, 'R1|R2');
        Call84186('close', H, Act::Close, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('call', 'ok');
        Observer.Expect('call_log', 'F:-=Yes;R:R1;N:1=1;R:R2;N:1=0;');
        Observer.Expect('close', 'ok');
        Observer.Expect('close_log', 'R:R1;');
        Observer.Verify();
    end;

    [Test]
    procedure ListPlusNoRow_First_Close()
    var
        H: TestPage "LT NCL ListPlus No Row";
    begin
        Initialize();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', Log.Take());
        H.OpenView();
        Observer.Observe('open', Log.Take());
        Read84186('current', H, Act::Current);
        Call84186('call', H, Act::First, '');
        Call84186('close', H, Act::Close, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('call', 'Yes');
        Observer.Expect('call_log', '');
        Observer.Expect('close', 'ok');
        Observer.Expect('close_log', '');
        Observer.Verify();
    end;

    [Test]
    procedure ListPlusNoRow_Next_Close()
    var
        H: TestPage "LT NCL ListPlus No Row";
    begin
        Initialize();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', Log.Take());
        H.OpenView();
        Observer.Observe('open', Log.Take());
        Read84186('current', H, Act::Current);
        Call84186('call', H, Act::Next, '');
        Call84186('close', H, Act::Close, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('call', 'Yes');
        Observer.Expect('call_log', '');
        Observer.Expect('close', 'ok');
        Observer.Expect('close_log', 'R:R2;');
        Observer.Verify();
    end;

    [Test]
    procedure ListPlusNoRow_Last_Close()
    var
        H: TestPage "LT NCL ListPlus No Row";
    begin
        Initialize();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', Log.Take());
        H.OpenView();
        Observer.Observe('open', Log.Take());
        Read84186('current', H, Act::Current);
        Call84186('call', H, Act::Last, '');
        Call84186('close', H, Act::Close, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('call', 'Yes');
        Observer.Expect('call_log', '');
        Observer.Expect('close', 'ok');
        Observer.Expect('close_log', 'R:R3;');
        Observer.Verify();
    end;

    [Test]
    procedure ListPlusNoRow_Previous_Close()
    var
        H: TestPage "LT NCL ListPlus No Row";
    begin
        Initialize();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', Log.Take());
        H.OpenView();
        Observer.Observe('open', Log.Take());
        Read84186('current', H, Act::Current);
        Call84186('call', H, Act::Previous, '');
        Call84186('close', H, Act::Close, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('call', 'No');
        Observer.Expect('call_log', '');
        Observer.Expect('close', 'ok');
        Observer.Expect('close_log', '');
        Observer.Verify();
    end;

    [Test]
    procedure ListPlusNoRow_GoToKey_Close()
    var
        H: TestPage "LT NCL ListPlus No Row";
    begin
        Initialize();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', Log.Take());
        H.OpenView();
        Observer.Observe('open', Log.Take());
        Read84186('current', H, Act::Current);
        Call84186('call', H, Act::GoToKey, 'R2');
        Call84186('close', H, Act::Close, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('call', 'Yes');
        Observer.Expect('call_log', '');
        Observer.Expect('close', 'ok');
        Observer.Expect('close_log', 'R:R2;');
        Observer.Verify();
    end;

    [Test]
    procedure ListPlusNoRow_SetCurrentKeyThenLast_Close()
    var
        H: TestPage "LT NCL ListPlus No Row";
    begin
        Initialize();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', Log.Take());
        H.OpenView();
        Observer.Observe('open', Log.Take());
        Read84186('current', H, Act::Current);
        Call84186('call', H, Act::PartCurrentKey, '');
        Call84186('last', H, Act::Last, '');
        Call84186('close', H, Act::Close, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('call', 'ok');
        Observer.Expect('call_log', 'F:-=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;');
        Observer.Expect('last', 'Yes');
        Observer.Expect('last_log', '');
        Observer.Expect('close', 'ok');
        Observer.Expect('close_log', '');
        Observer.Verify();
    end;

    [Test]
    procedure ListPlusNoRow_Descending_Close()
    var
        H: TestPage "LT NCL ListPlus No Row";
    begin
        Initialize();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', Log.Take());
        H.OpenView();
        Observer.Observe('open', Log.Take());
        Read84186('current', H, Act::Current);
        Call84186('call', H, Act::PartDescending, '');
        Call84186('close', H, Act::Close, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('call', 'ok');
        Observer.Expect('call_log', 'F:-=Yes;R:R3;N:1=1;R:R2;N:1=1;R:R1;N:1=0;');
        Observer.Expect('close', 'ok');
        Observer.Expect('close_log', 'R:R3;');
        Observer.Verify();
    end;

    [Test]
    procedure ListPlusNoRow_HostFilter_Close()
    var
        H: TestPage "LT NCL ListPlus No Row";
    begin
        Initialize();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', Log.Take());
        H.OpenView();
        Observer.Observe('open', Log.Take());
        Read84186('current', H, Act::Current);
        Call84186('call', H, Act::HostFilterNo, 'H');
        Call84186('close', H, Act::Close, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('call', 'ok');
        Observer.Expect('call_log', '');
        Observer.Expect('close', 'ok');
        Observer.Expect('close_log', '');
        Observer.Verify();
    end;

    [Test]
    procedure ListPlusNoRow_ReadsOnly_OK()
    var
        H: TestPage "LT NCL ListPlus No Row";
    begin
        Initialize();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', Log.Take());
        H.OpenView();
        Observer.Observe('open', Log.Take());
        Read84186('current', H, Act::Current);
        Call84186('ok', H, Act::OKAction, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('ok', 'ok');
        Observer.Expect('ok_log', '');
        Observer.Verify();
    end;

    [Test]
    procedure ListPlusNoRow_Next_OK()
    var
        H: TestPage "LT NCL ListPlus No Row";
    begin
        Initialize();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', Log.Take());
        H.OpenView();
        Observer.Observe('open', Log.Take());
        Read84186('current', H, Act::Current);
        Call84186('call', H, Act::Next, '');
        Call84186('ok', H, Act::OKAction, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('call', 'Yes');
        Observer.Expect('call_log', '');
        Observer.Expect('ok', 'ok');
        Observer.Expect('ok_log', 'R:R2;');
        Observer.Verify();
    end;

    [Test]
    procedure ListPlusNoRow_PartFilterMoves_OK()
    var
        H: TestPage "LT NCL ListPlus No Row";
    begin
        Initialize();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', Log.Take());
        H.OpenView();
        Observer.Observe('open', Log.Take());
        Read84186('current', H, Act::Current);
        Call84186('call', H, Act::PartFilterNo, 'R2..R3');
        Call84186('ok', H, Act::OKAction, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('call', 'ok');
        Observer.Expect('call_log', 'F:-=Yes;R:R2;N:1=1;R:R3;N:1=0;');
        Observer.Expect('ok', 'ok');
        Observer.Expect('ok_log', 'R:R2;');
        Observer.Verify();
    end;

    [Test]
    procedure CardOpenNoRow_ReadsOnly_Close()
    var
        H: TestPage "LT NCL Card Open No Row";
    begin
        Initialize();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', Log.Take());
        H.OpenView();
        Observer.Observe('open', Log.Take());
        Read84187('current', H, Act::Current);
        Call84187('close', H, Act::Close, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('close', 'ok');
        Observer.Expect('close_log', '');
        Observer.Verify();
    end;

    [Test]
    procedure CardOpenNoRow_PartFilterMoves_Close()
    var
        H: TestPage "LT NCL Card Open No Row";
    begin
        Initialize();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', Log.Take());
        H.OpenView();
        Observer.Observe('open', Log.Take());
        Read84187('current', H, Act::Current);
        Call84187('call', H, Act::PartFilterNo, 'R2..R3');
        Call84187('close', H, Act::Close, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('call', 'ok');
        Observer.Expect('call_log', 'F:-=Yes;R:R2;N:1=1;R:R3;N:1=0;');
        Observer.Expect('close', 'ok');
        Observer.Expect('close_log', 'R:R2;');
        Observer.Verify();
    end;

    [Test]
    procedure CardOpenNoRow_PartFilterStays_Close()
    var
        H: TestPage "LT NCL Card Open No Row";
    begin
        Initialize();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', Log.Take());
        H.OpenView();
        Observer.Observe('open', Log.Take());
        Read84187('current', H, Act::Current);
        Call84187('call', H, Act::PartFilterNo, 'R1|R2');
        Call84187('close', H, Act::Close, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('call', 'ok');
        Observer.Expect('call_log', 'F:-=Yes;R:R1;N:1=1;R:R2;N:1=0;');
        Observer.Expect('close', 'ok');
        Observer.Expect('close_log', 'R:R1;');
        Observer.Verify();
    end;

    [Test]
    procedure CardOpenNoRow_First_Close()
    var
        H: TestPage "LT NCL Card Open No Row";
    begin
        Initialize();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', Log.Take());
        H.OpenView();
        Observer.Observe('open', Log.Take());
        Read84187('current', H, Act::Current);
        Call84187('call', H, Act::First, '');
        Call84187('close', H, Act::Close, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('call', 'Yes');
        Observer.Expect('call_log', '');
        Observer.Expect('close', 'ok');
        Observer.Expect('close_log', '');
        Observer.Verify();
    end;

    [Test]
    procedure CardOpenNoRow_Next_Close()
    var
        H: TestPage "LT NCL Card Open No Row";
    begin
        Initialize();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', Log.Take());
        H.OpenView();
        Observer.Observe('open', Log.Take());
        Read84187('current', H, Act::Current);
        Call84187('call', H, Act::Next, '');
        Call84187('close', H, Act::Close, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('call', 'Yes');
        Observer.Expect('call_log', '');
        Observer.Expect('close', 'ok');
        Observer.Expect('close_log', 'R:R2;');
        Observer.Verify();
    end;

    [Test]
    procedure CardOpenNoRow_Last_Close()
    var
        H: TestPage "LT NCL Card Open No Row";
    begin
        Initialize();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', Log.Take());
        H.OpenView();
        Observer.Observe('open', Log.Take());
        Read84187('current', H, Act::Current);
        Call84187('call', H, Act::Last, '');
        Call84187('close', H, Act::Close, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('call', 'Yes');
        Observer.Expect('call_log', '');
        Observer.Expect('close', 'ok');
        Observer.Expect('close_log', 'R:R3;');
        Observer.Verify();
    end;

    [Test]
    procedure CardOpenNoRow_Previous_Close()
    var
        H: TestPage "LT NCL Card Open No Row";
    begin
        Initialize();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', Log.Take());
        H.OpenView();
        Observer.Observe('open', Log.Take());
        Read84187('current', H, Act::Current);
        Call84187('call', H, Act::Previous, '');
        Call84187('close', H, Act::Close, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('call', 'No');
        Observer.Expect('call_log', '');
        Observer.Expect('close', 'ok');
        Observer.Expect('close_log', '');
        Observer.Verify();
    end;

    [Test]
    procedure CardOpenNoRow_GoToKey_Close()
    var
        H: TestPage "LT NCL Card Open No Row";
    begin
        Initialize();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', Log.Take());
        H.OpenView();
        Observer.Observe('open', Log.Take());
        Read84187('current', H, Act::Current);
        Call84187('call', H, Act::GoToKey, 'R2');
        Call84187('close', H, Act::Close, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('call', 'Yes');
        Observer.Expect('call_log', '');
        Observer.Expect('close', 'ok');
        Observer.Expect('close_log', 'R:R2;');
        Observer.Verify();
    end;

    [Test]
    procedure CardOpenNoRow_SetCurrentKeyThenLast_Close()
    var
        H: TestPage "LT NCL Card Open No Row";
    begin
        Initialize();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', Log.Take());
        H.OpenView();
        Observer.Observe('open', Log.Take());
        Read84187('current', H, Act::Current);
        Call84187('call', H, Act::PartCurrentKey, '');
        Call84187('last', H, Act::Last, '');
        Call84187('close', H, Act::Close, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('call', 'ok');
        Observer.Expect('call_log', 'F:-=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;');
        Observer.Expect('last', 'Yes');
        Observer.Expect('last_log', '');
        Observer.Expect('close', 'ok');
        Observer.Expect('close_log', '');
        Observer.Verify();
    end;

    [Test]
    procedure CardOpenNoRow_Descending_Close()
    var
        H: TestPage "LT NCL Card Open No Row";
    begin
        Initialize();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', Log.Take());
        H.OpenView();
        Observer.Observe('open', Log.Take());
        Read84187('current', H, Act::Current);
        Call84187('call', H, Act::PartDescending, '');
        Call84187('close', H, Act::Close, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('call', 'ok');
        Observer.Expect('call_log', 'F:-=Yes;R:R3;N:1=1;R:R2;N:1=1;R:R1;N:1=0;');
        Observer.Expect('close', 'ok');
        Observer.Expect('close_log', 'R:R3;');
        Observer.Verify();
    end;

    [Test]
    procedure CardOpenNoRow_HostFilter_Close()
    var
        H: TestPage "LT NCL Card Open No Row";
    begin
        Initialize();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', Log.Take());
        H.OpenView();
        Observer.Observe('open', Log.Take());
        Read84187('current', H, Act::Current);
        Call84187('call', H, Act::HostFilterNo, 'H');
        Call84187('close', H, Act::Close, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('call', 'ok');
        Observer.Expect('call_log', '');
        Observer.Expect('close', 'ok');
        Observer.Expect('close_log', '');
        Observer.Verify();
    end;

    [Test]
    procedure CardOpenNoRow_ReadsOnly_OK()
    var
        H: TestPage "LT NCL Card Open No Row";
    begin
        Initialize();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', Log.Take());
        H.OpenView();
        Observer.Observe('open', Log.Take());
        Read84187('current', H, Act::Current);
        Call84187('ok', H, Act::OKAction, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('ok', 'ok');
        Observer.Expect('ok_log', '');
        Observer.Verify();
    end;

    [Test]
    procedure CardOpenNoRow_Next_OK()
    var
        H: TestPage "LT NCL Card Open No Row";
    begin
        Initialize();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', Log.Take());
        H.OpenView();
        Observer.Observe('open', Log.Take());
        Read84187('current', H, Act::Current);
        Call84187('call', H, Act::Next, '');
        Call84187('ok', H, Act::OKAction, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('call', 'Yes');
        Observer.Expect('call_log', '');
        Observer.Expect('ok', 'ok');
        Observer.Expect('ok_log', 'R:R2;');
        Observer.Verify();
    end;

    [Test]
    procedure CardOpenNoRow_PartFilterMoves_OK()
    var
        H: TestPage "LT NCL Card Open No Row";
    begin
        Initialize();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', Log.Take());
        H.OpenView();
        Observer.Observe('open', Log.Take());
        Read84187('current', H, Act::Current);
        Call84187('call', H, Act::PartFilterNo, 'R2..R3');
        Call84187('ok', H, Act::OKAction, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('call', 'ok');
        Observer.Expect('call_log', 'F:-=Yes;R:R2;N:1=1;R:R3;N:1=0;');
        Observer.Expect('ok', 'ok');
        Observer.Expect('ok_log', 'R:R2;');
        Observer.Verify();
    end;

    [Test]
    procedure CardStored_ReadsOnly_Close()
    var
        H: TestPage "LT NCL Card Stored";
    begin
        Initialize();
        InsertStoredRows();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', Log.Take());
        H.OpenView();
        Observer.Observe('open', Log.Take());
        Read84188('current', H, Act::Current);
        Call84188('close', H, Act::Close, '');
        Observer.Expect('pre', 'F:=><=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=><=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('close', 'ok');
        Observer.Expect('close_log', '');
        Observer.Verify();
    end;

    [Test]
    procedure CardStored_PartFilterMoves_Close()
    var
        H: TestPage "LT NCL Card Stored";
    begin
        Initialize();
        InsertStoredRows();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', Log.Take());
        H.OpenView();
        Observer.Observe('open', Log.Take());
        Read84188('current', H, Act::Current);
        Call84188('call', H, Act::PartFilterNo, 'R2..R3');
        Call84188('close', H, Act::Close, '');
        Observer.Expect('pre', 'F:=><=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=><=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('call', 'ok');
        Observer.Expect('call_log', 'F:-=Yes;R:R2;N:1=1;R:R3;N:1=0;');
        Observer.Expect('close', 'ok');
        Observer.Expect('close_log', 'R:R2;');
        Observer.Verify();
    end;

    [Test]
    procedure CardStored_PartFilterStays_Close()
    var
        H: TestPage "LT NCL Card Stored";
    begin
        Initialize();
        InsertStoredRows();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', Log.Take());
        H.OpenView();
        Observer.Observe('open', Log.Take());
        Read84188('current', H, Act::Current);
        Call84188('call', H, Act::PartFilterNo, 'R1|R2');
        Call84188('close', H, Act::Close, '');
        Observer.Expect('pre', 'F:=><=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=><=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('call', 'ok');
        Observer.Expect('call_log', 'F:-=Yes;R:R1;N:1=1;R:R2;N:1=0;');
        Observer.Expect('close', 'ok');
        Observer.Expect('close_log', 'R:R1;');
        Observer.Verify();
    end;

    [Test]
    procedure CardStored_First_Close()
    var
        H: TestPage "LT NCL Card Stored";
    begin
        Initialize();
        InsertStoredRows();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', Log.Take());
        H.OpenView();
        Observer.Observe('open', Log.Take());
        Read84188('current', H, Act::Current);
        Call84188('call', H, Act::First, '');
        Call84188('close', H, Act::Close, '');
        Observer.Expect('pre', 'F:=><=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=><=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('call', 'Yes');
        Observer.Expect('call_log', '');
        Observer.Expect('close', 'ok');
        Observer.Expect('close_log', '');
        Observer.Verify();
    end;

    [Test]
    procedure CardStored_Next_Close()
    var
        H: TestPage "LT NCL Card Stored";
    begin
        Initialize();
        InsertStoredRows();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', Log.Take());
        H.OpenView();
        Observer.Observe('open', Log.Take());
        Read84188('current', H, Act::Current);
        Call84188('call', H, Act::Next, '');
        Call84188('close', H, Act::Close, '');
        Observer.Expect('pre', 'F:=><=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=><=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('call', 'Yes');
        Observer.Expect('call_log', '');
        Observer.Expect('close', 'ok');
        Observer.Expect('close_log', 'R:R2;');
        Observer.Verify();
    end;

    [Test]
    procedure CardStored_Last_Close()
    var
        H: TestPage "LT NCL Card Stored";
    begin
        Initialize();
        InsertStoredRows();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', Log.Take());
        H.OpenView();
        Observer.Observe('open', Log.Take());
        Read84188('current', H, Act::Current);
        Call84188('call', H, Act::Last, '');
        Call84188('close', H, Act::Close, '');
        Observer.Expect('pre', 'F:=><=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=><=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('call', 'Yes');
        Observer.Expect('call_log', '');
        Observer.Expect('close', 'ok');
        Observer.Expect('close_log', 'R:R3;');
        Observer.Verify();
    end;

    [Test]
    procedure CardStored_Previous_Close()
    var
        H: TestPage "LT NCL Card Stored";
    begin
        Initialize();
        InsertStoredRows();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', Log.Take());
        H.OpenView();
        Observer.Observe('open', Log.Take());
        Read84188('current', H, Act::Current);
        Call84188('call', H, Act::Previous, '');
        Call84188('close', H, Act::Close, '');
        Observer.Expect('pre', 'F:=><=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=><=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('call', 'No');
        Observer.Expect('call_log', '');
        Observer.Expect('close', 'ok');
        Observer.Expect('close_log', '');
        Observer.Verify();
    end;

    [Test]
    procedure CardStored_GoToKey_Close()
    var
        H: TestPage "LT NCL Card Stored";
    begin
        Initialize();
        InsertStoredRows();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', Log.Take());
        H.OpenView();
        Observer.Observe('open', Log.Take());
        Read84188('current', H, Act::Current);
        Call84188('call', H, Act::GoToKey, 'R2');
        Call84188('close', H, Act::Close, '');
        Observer.Expect('pre', 'F:=><=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=><=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('call', 'Yes');
        Observer.Expect('call_log', '');
        Observer.Expect('close', 'ok');
        Observer.Expect('close_log', 'R:R2;');
        Observer.Verify();
    end;

    [Test]
    procedure CardStored_SetCurrentKeyThenLast_Close()
    var
        H: TestPage "LT NCL Card Stored";
    begin
        Initialize();
        InsertStoredRows();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', Log.Take());
        H.OpenView();
        Observer.Observe('open', Log.Take());
        Read84188('current', H, Act::Current);
        Call84188('call', H, Act::PartCurrentKey, '');
        Call84188('last', H, Act::Last, '');
        Call84188('close', H, Act::Close, '');
        Observer.Expect('pre', 'F:=><=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=><=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('call', 'ok');
        Observer.Expect('call_log', 'F:-=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;');
        Observer.Expect('last', 'Yes');
        Observer.Expect('last_log', '');
        Observer.Expect('close', 'ok');
        Observer.Expect('close_log', '');
        Observer.Verify();
    end;

    [Test]
    procedure CardStored_Descending_Close()
    var
        H: TestPage "LT NCL Card Stored";
    begin
        Initialize();
        InsertStoredRows();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', Log.Take());
        H.OpenView();
        Observer.Observe('open', Log.Take());
        Read84188('current', H, Act::Current);
        Call84188('call', H, Act::PartDescending, '');
        Call84188('close', H, Act::Close, '');
        Observer.Expect('pre', 'F:=><=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=><=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('call', 'ok');
        Observer.Expect('call_log', 'F:-=Yes;R:R3;N:1=1;R:R2;N:1=1;R:R1;N:1=0;');
        Observer.Expect('close', 'ok');
        Observer.Expect('close_log', 'R:R3;');
        Observer.Verify();
    end;

    [Test]
    procedure CardStored_HostFilter_Close()
    var
        H: TestPage "LT NCL Card Stored";
    begin
        Initialize();
        InsertStoredRows();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', Log.Take());
        H.OpenView();
        Observer.Observe('open', Log.Take());
        Read84188('current', H, Act::Current);
        Call84188('call', H, Act::HostFilterNo, 'H');
        Call84188('close', H, Act::Close, '');
        Observer.Expect('pre', 'F:=><=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=><=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('call', 'ok');
        Observer.Expect('call_log', '');
        Observer.Expect('close', 'ok');
        Observer.Expect('close_log', '');
        Observer.Verify();
    end;

    [Test]
    procedure CardStored_ReadsOnly_OK()
    var
        H: TestPage "LT NCL Card Stored";
    begin
        Initialize();
        InsertStoredRows();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', Log.Take());
        H.OpenView();
        Observer.Observe('open', Log.Take());
        Read84188('current', H, Act::Current);
        Call84188('ok', H, Act::OKAction, '');
        Observer.Expect('pre', 'F:=><=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=><=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('ok', 'ok');
        Observer.Expect('ok_log', '');
        Observer.Verify();
    end;

    [Test]
    procedure CardStored_Next_OK()
    var
        H: TestPage "LT NCL Card Stored";
    begin
        Initialize();
        InsertStoredRows();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', Log.Take());
        H.OpenView();
        Observer.Observe('open', Log.Take());
        Read84188('current', H, Act::Current);
        Call84188('call', H, Act::Next, '');
        Call84188('ok', H, Act::OKAction, '');
        Observer.Expect('pre', 'F:=><=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=><=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('call', 'Yes');
        Observer.Expect('call_log', '');
        Observer.Expect('ok', 'ok');
        Observer.Expect('ok_log', 'R:R2;');
        Observer.Verify();
    end;

    [Test]
    procedure CardStored_PartFilterMoves_OK()
    var
        H: TestPage "LT NCL Card Stored";
    begin
        Initialize();
        InsertStoredRows();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', Log.Take());
        H.OpenView();
        Observer.Observe('open', Log.Take());
        Read84188('current', H, Act::Current);
        Call84188('call', H, Act::PartFilterNo, 'R2..R3');
        Call84188('ok', H, Act::OKAction, '');
        Observer.Expect('pre', 'F:=><=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=><=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('call', 'ok');
        Observer.Expect('call_log', 'F:-=Yes;R:R2;N:1=1;R:R3;N:1=0;');
        Observer.Expect('ok', 'ok');
        Observer.Expect('ok_log', 'R:R2;');
        Observer.Verify();
    end;

    [Test]
    procedure CardNoRow_FilterThenNext_Close()
    var
        H: TestPage "LT NCL Card No Row";
    begin
        Initialize();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', Log.Take());
        H.OpenView();
        Observer.Observe('open', Log.Take());
        Read84184('current', H, Act::Current);
        Call84184('call', H, Act::PartFilterNo, 'R2..R3');
        Call84184('call2', H, Act::Next, '');
        Call84184('close', H, Act::Close, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('call', 'ok');
        Observer.Expect('call_log', 'F:-=Yes;R:R2;N:1=1;R:R3;N:1=0;');
        Observer.Expect('call2', 'Yes');
        Observer.Expect('call2_log', '');
        Observer.Expect('close', 'ok');
        Observer.Expect('close_log', '');
        Observer.Verify();
    end;

    [Test]
    procedure CardNoRow_NextThenFilter_Close()
    var
        H: TestPage "LT NCL Card No Row";
    begin
        Initialize();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', Log.Take());
        H.OpenView();
        Observer.Observe('open', Log.Take());
        Read84184('current', H, Act::Current);
        Call84184('call', H, Act::Next, '');
        Call84184('call2', H, Act::PartFilterNo, 'R2..R3');
        Call84184('close', H, Act::Close, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('call', 'Yes');
        Observer.Expect('call_log', '');
        Observer.Expect('call2', 'ok');
        Observer.Expect('call2_log', 'F:-=Yes;R:R2;N:1=1;R:R3;N:1=0;');
        Observer.Expect('close', 'ok');
        Observer.Expect('close_log', 'R:R2;');
        Observer.Verify();
    end;

    [Test]
    procedure CardNoRow_FilterThenLast_Close()
    var
        H: TestPage "LT NCL Card No Row";
    begin
        Initialize();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', Log.Take());
        H.OpenView();
        Observer.Observe('open', Log.Take());
        Read84184('current', H, Act::Current);
        Call84184('call', H, Act::PartFilterNo, 'R2..R3');
        Call84184('call2', H, Act::Last, '');
        Call84184('close', H, Act::Close, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('call', 'ok');
        Observer.Expect('call_log', 'F:-=Yes;R:R2;N:1=1;R:R3;N:1=0;');
        Observer.Expect('call2', 'Yes');
        Observer.Expect('call2_log', '');
        Observer.Expect('close', 'ok');
        Observer.Expect('close_log', '');
        Observer.Verify();
    end;

    [Test]
    procedure CardNoRow_LastThenFilterStays_Close()
    var
        H: TestPage "LT NCL Card No Row";
    begin
        Initialize();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', Log.Take());
        H.OpenView();
        Observer.Observe('open', Log.Take());
        Read84184('current', H, Act::Current);
        Call84184('call', H, Act::Last, '');
        Call84184('call2', H, Act::PartFilterNo, 'R1|R2');
        Call84184('close', H, Act::Close, '');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('call', 'Yes');
        Observer.Expect('call_log', '');
        Observer.Expect('call2', 'ok');
        Observer.Expect('call2_log', 'F:-=Yes;R:R1;N:1=1;R:R2;N:1=0;');
        Observer.Expect('close', 'ok');
        Observer.Expect('close_log', 'R:R1;');
        Observer.Verify();
    end;
}

codeunit 84200 "LT NCL Scope Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT NCL Log";

    // Keeps the log: B1 and B2 read what the test before them left in it.
    local procedure Initialize()
    var
        Row: Record "LT NCL Row";
    begin
        Row.DeleteAll();
        Clear(Observer);
    end;

    [TryFunction]
    local procedure TryPartFilter(var H: TestPage "LT NCL Card No Row"; Filter: Text)
    begin
        H.Lines.Filter.SetFilter("No.", Filter);
    end;

    [Test]
    procedure A1_ServedOpen_PartFilter_NoClose()
    var
        H: TestPage "LT NCL Card No Row";
    begin
        Initialize();
        Log.Clear();
        H.OpenView();
        H.Close();
        H.OpenView();
        if not TryPartFilter(H, 'R2..R3') then
            Log.Add('A1:error');
        Log.Clear();
        Log.Add('A1:end');
    end;

    [Test]
    procedure B1_LogAfterA1()
    begin
        Initialize();
        Observer.Observe('log', Log.Take());
        Observer.Expect('log', 'A1:end;R:R2;');
        Observer.Verify();
    end;

    [Test]
    procedure A2_ServedOpen_NoClose()
    var
        H: TestPage "LT NCL Card No Row";
    begin
        Initialize();
        Log.Clear();
        H.OpenView();
        H.Close();
        H.OpenView();
        Log.Clear();
        Log.Add('A2:end');
    end;

    [Test]
    procedure B2_LogAfterA2()
    begin
        Initialize();
        Observer.Observe('log', Log.Take());
        Observer.Expect('log', 'A2:end;');
        Observer.Verify();
    end;
}
