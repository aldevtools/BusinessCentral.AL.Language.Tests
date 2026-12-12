// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testpart/testpart-data-type
// Scope: in-scope
// Fixtures used: Probe Observer (69160); own objects table 67227, codeunit 67228 (log), pages 67229 - 67247, test codeunit 67248
//   (writer NRC)
// local object: the parts' own OnOpenPage, OnFindRecord, OnNextRecord, OnAfterGetRecord and OnNewRecord are under test; the log must
//   be a SingleInstance codeunit of its own
// Probe: al-runner issues 10655 and 10682 (PRs 10669 and 10724): more opens and calls around OpenFirstRowWhich.al
//   HostNoRow_OpenView_PartFirstRow, NoRowHostNeighbors.al and NoRowHostNeighborsMore.al: an unlinked part on a host that shows no
//   row, opened with OpenView.
// Facts: the pages are those of NoRowHostNeighbors.al with own ids. The self-filled part (67229) is a ListPart over a temporary table
//   whose OnOpenPage inserts R1 alpha, R2 bravo, R3 charlie and calls Rec.FindFirst() (with the log's OneRow set: inserts R1 only and
//   finds nothing); OnFindRecord logs F:<Which>=<found> and returns Rec.Find(Which); OnNextRecord logs N:<steps>=<moved> and returns
//   Rec.Next(Steps); OnAfterGetRecord logs R:<No.>. The stored part (67230) is a ListPart over the normal table with no OnOpenPage, the
//   same three triggers and an OnNewRecord that logs W; its cells insert R1, R2, R3 first. Each host is over a temporary table, shows
//   no row, has a field HostNo and its part unlinked: Card (67231), Document (67232), ListPlus (67233), Card with an empty
//   OnOpenPage (67234), all with the self-filled part, and Card with the stored part (67235). 67236 - 67245 are a copy of each host
//   and of its part that only one cell opens, so that cell's open is the first one of both pages in the session; 67246 - 67247 a
//   second copy of the Card host and its part for the properties after a first open.
//   (1) Opens, on each host: one OpenView with no earlier open in the cell (SingleOpenView); OpenView, Close, OpenView with the log
//   kept (OpenCloseOpen_NoClear); a third open (ThirdOpen); an earlier open that reads the part's No. (EarlierOpenReadsPart), or that
//   calls the part's Next and Filter.SetFilter("No.", 'R2..R3') (EarlierOpenCalls); an earlier OpenEdit switched to view by the View
//   action (EarlierOpenEditThenView). On the Card host: the earlier open with the log's OneRow set, the second one without it.
//   (2) After a served open (OpenView, Close, OpenView) of the Card host: the host's Filter.SetFilter("No.", 'H'), (Name, 'bravo'),
//   ("No.", 'X') then (''); the part's Filter.SetFilter("No.", ...) with 'R1|R2', '<>R1', 'R2', '>R1', 'R2|R3', 'R2..', and
//   'R2..R3' then ''; SetCurrentKey("No.") or Ascending(false), then Last; Next; Previous. Each filter is followed by First.
//   (3) After a served open of each host, and after the first open of each copy: First, Next, Last, Previous, GoToKey('R2'),
//   Filter.SetFilter("No.", 'R2..R3') and First, in that order.
//   (4) After a served open of the stored-part host: a row R4 or R0 inserted into the table, or R1's Name changed, then reads.
//   (5) After a served open of the Card host and after the first open of its copy: the host's and the part's Caption, Editable,
//   ValidationErrorCount and GetValidationError; HostNo's and the part's NoCtl's Caption, Editable, Enabled, Visible, HideValue,
//   ShowMandatory, OptionCount, ValidationErrorCount and GetValidationError; the host's and the part's Filter.GetFilter("No.")
//   and Filter.CurrentKey(); the part's Enabled and Visible.
//   A cell observes 'pre' (the log of the earlier opens and closes), 'open' (the log of the observed open), 'current' (the part's No.
//   after it); for a call, its answer ('ok' for a call with none, or the error), <call>_log (its log) and <call>_cur (the part's No.
//   after it). Each read of the part and each call runs in a TryFunction: an error is observed (ObserveError) and the cell goes on.
// Not measured (kept fixed by every cell): a host that shows a row; a linked part (SubPageLink); part types other than ListPart and
//   hosts other than Card, Document and ListPlus; the observed open by a route other than OpenView (OpenEdit, OpenNew, Page.Run
//   behind TestPage.Trap, RunModal); rows other than R1, R2, R3 (R1 alone only in the OneRow cell); a key other than the primary
//   key; host triggers other than the empty OnOpenPage, and part triggers other than the four above (OnAfterGetCurrRecord, ...);
//   page extensions and event subscribers; TestField.GetOption on these Code controls (BC stops the test with a CLR
//   ArgumentOutOfRangeException that neither a TryFunction nor asserterror catches, so no cell can hold it).
// Result (27.5, 28.5, 29.0 alike):
//   Opens: every open on every host reads as a served open (self-filled part F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;,
//   stored part the same from '=><'), R1 shown: a single open, each open of OpenView, Close, OpenView (the kept log holds the read
//   twice), a third open, an open after an earlier one that read the part, called it or was an OpenEdit switched to view. In the
//   earlier open, Next answers Yes with no read (R2), SetFilter("No.", 'R2..R3') reads F:-=Yes;R:R2;N:1=1;R:R3;N:1=0; and its Close
//   logs R:R2;; the View action reads F:==Yes;R:R1; and the Close logs nothing. An earlier open with OneRow reads
//   F:=>=Yes;R:R1;N:1=0;N:-1=0;, and the next open without it reads as always.
//   Calls after a served open of the Card host: the host's Filter.SetFilter("No.", 'H'), (Name, 'bravo') and ("No.", 'X') then ('')
//   read nothing in the part, which stays on R1; HostNo reads '' before and after. The part's SetFilter reads the new view from '-'
//   with no step back: 'R1|R2' F:-=Yes;R:R1;N:1=1;R:R2;N:1=0; (R1); '<>R1', '>R1', 'R2|R3' and 'R2..' F:-=Yes;R:R2;N:1=1;R:R3;N:1=0;
//   (R2); 'R2' F:-=Yes;R:R2;N:1=0; (R2); '' after 'R2..R3' F:-=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0; (R1). First after each answers
//   Yes with no read and keeps the row. SetCurrentKey("No.") reads F:-=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0; (R1), then Last answers
//   Yes with no read (R3); Ascending(false) reads F:-=Yes;R:R3;N:1=1;R:R2;N:1=1;R:R1;N:1=0; (R3), then Last answers Yes (R1). Next
//   from R1 answers Yes (R2), Previous from R1 answers No (R1), neither reads.
//   The call sequence, on every host after a served open and after a first open alike: First Yes (R1), Next Yes (R2), Last Yes
//   (R3), Previous Yes (R2), GoToKey('R2') Yes (R2), none of them reads; SetFilter("No.", 'R2..R3') reads
//   F:-=Yes;R:R2;N:1=1;R:R3;N:1=0; (R2); First Yes with no read (R2).
//   The stored part after a write to its table reads nothing: after R4 is inserted it shows R1 and Last gives R3; after R0 is
//   inserted it shows R1 and First gives R1; after R1's Name is changed NameCtl still shows alpha, also after First.
//   Properties after a served open and after a first open alike: the host's and the part's Caption is the page name, Editable No,
//   ValidationErrorCount 0, GetValidationError ''; the part Enabled and Visible Yes; HostNo and NoCtl: Caption 'No.', Editable No,
//   Enabled and Visible Yes, HideValue and ShowMandatory No, OptionCount 0, ValidationErrorCount 0, GetValidationError ''; the host's
//   and the part's Filter.GetFilter("No.") '' and Filter.CurrentKey() 'No.'. None of them reads.
// BC versions: 27, 28, 29

table 67227 "LT NRC Row"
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

codeunit 67228 "LT NRC Log"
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
    procedure Fill(var Row: Record "LT NRC Row")
    begin
        if OneRow then begin
            Insert(Row, 'R1', 'alpha');
            exit;
        end;
        InsertRows(Row);
        Row.FindFirst();
    end;

    procedure InsertRows(var Row: Record "LT NRC Row")
    begin
        Insert(Row, 'R1', 'alpha');
        Insert(Row, 'R2', 'bravo');
        Insert(Row, 'R3', 'charlie');
    end;

    procedure Insert(var Row: Record "LT NRC Row"; No: Code[10]; RowName: Text[30])
    begin
        Row.Init();
        Row."No." := No;
        Row.Name := RowName;
        Row.Insert();
    end;

    procedure Find(var Row: Record "LT NRC Row"; Which: Text) Found: Boolean
    begin
        Found := Row.Find(Which);
        Add('F:' + Which + '=' + Format(Found));
    end;

    procedure Next(var Row: Record "LT NRC Row"; Steps: Integer) Moved: Integer
    begin
        Moved := Row.Next(Steps);
        Add('N:' + Format(Steps) + '=' + Format(Moved));
    end;
}
// The self-filled part (as "LT NRH Part").
page 67229 "LT NRC Part"
{
    PageType = ListPart;
    SourceTable = "LT NRC Row";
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
        Log: Codeunit "LT NRC Log";
    begin
        Log.Fill(Rec);
    end;

    trigger OnFindRecord(Which: Text): Boolean
    var
        Log: Codeunit "LT NRC Log";
    begin
        exit(Log.Find(Rec, Which));
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    var
        Log: Codeunit "LT NRC Log";
    begin
        exit(Log.Next(Rec, Steps));
    end;

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "LT NRC Log";
    begin
        Log.Add('R:' + Rec."No.");
    end;
}
// The part over the normal table (as "LT NRH Stored Part"): the cells insert the rows.
page 67230 "LT NRC Stored Part"
{
    PageType = ListPart;
    SourceTable = "LT NRC Row";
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
        Log: Codeunit "LT NRC Log";
    begin
        exit(Log.Find(Rec, Which));
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    var
        Log: Codeunit "LT NRC Log";
    begin
        exit(Log.Next(Rec, Steps));
    end;

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "LT NRC Log";
    begin
        Log.Add('R:' + Rec."No.");
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    var
        Log: Codeunit "LT NRC Log";
    begin
        Log.Add('W');
    end;
}
// A Card host with no row and no trigger.
page 67231 "LT NRC Card No Row"
{
    PageType = Card;
    SourceTable = "LT NRC Row";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(HostNo; Rec."No.") { ApplicationArea = All; }
            part(Lines; "LT NRC Part") { ApplicationArea = All; }
        }
    }
}
// A Document host with no row and no trigger.
page 67232 "LT NRC Doc No Row"
{
    PageType = Document;
    SourceTable = "LT NRC Row";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(HostNo; Rec."No.") { ApplicationArea = All; }
            part(Lines; "LT NRC Part") { ApplicationArea = All; }
        }
    }
}
// A ListPlus host with no row and no trigger.
page 67233 "LT NRC ListPlus No Row"
{
    PageType = ListPlus;
    SourceTable = "LT NRC Row";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(HostNo; Rec."No.") { ApplicationArea = All; }
            part(Lines; "LT NRC Part") { ApplicationArea = All; }
        }
    }
}
// A Card host with no row whose only trigger is an empty OnOpenPage.
page 67234 "LT NRC Card Open No Row"
{
    PageType = Card;
    SourceTable = "LT NRC Row";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(HostNo; Rec."No.") { ApplicationArea = All; }
            part(Lines; "LT NRC Part") { ApplicationArea = All; }
        }
    }

    trigger OnOpenPage()
    begin
    end;
}
// A Card host with no row over the stored part.
page 67235 "LT NRC Card Stored"
{
    PageType = Card;
    SourceTable = "LT NRC Row";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(HostNo; Rec."No.") { ApplicationArea = All; }
            part(Lines; "LT NRC Stored Part") { ApplicationArea = All; }
        }
    }
}
// A copy of the self-filled part that only FirstOpen_CardNoRow_ThenCallSequence opens.
page 67236 "LT NRC CP CardNoRow"
{
    PageType = ListPart;
    SourceTable = "LT NRC Row";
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
        Log: Codeunit "LT NRC Log";
    begin
        Log.Fill(Rec);
    end;

    trigger OnFindRecord(Which: Text): Boolean
    var
        Log: Codeunit "LT NRC Log";
    begin
        exit(Log.Find(Rec, Which));
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    var
        Log: Codeunit "LT NRC Log";
    begin
        exit(Log.Next(Rec, Steps));
    end;

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "LT NRC Log";
    begin
        Log.Add('R:' + Rec."No.");
    end;
}
// A copy of a Card host with no row and no trigger that only FirstOpen_CardNoRow_ThenCallSequence opens.
page 67237 "LT NRC CH CardNoRow"
{
    PageType = Card;
    SourceTable = "LT NRC Row";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(HostNo; Rec."No.") { ApplicationArea = All; }
            part(Lines; "LT NRC CP CardNoRow") { ApplicationArea = All; }
        }
    }
}
// A copy of the self-filled part that only FirstOpen_DocNoRow_ThenCallSequence opens.
page 67238 "LT NRC CP DocNoRow"
{
    PageType = ListPart;
    SourceTable = "LT NRC Row";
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
        Log: Codeunit "LT NRC Log";
    begin
        Log.Fill(Rec);
    end;

    trigger OnFindRecord(Which: Text): Boolean
    var
        Log: Codeunit "LT NRC Log";
    begin
        exit(Log.Find(Rec, Which));
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    var
        Log: Codeunit "LT NRC Log";
    begin
        exit(Log.Next(Rec, Steps));
    end;

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "LT NRC Log";
    begin
        Log.Add('R:' + Rec."No.");
    end;
}
// A copy of a Document host with no row and no trigger that only FirstOpen_DocNoRow_ThenCallSequence opens.
page 67239 "LT NRC CH DocNoRow"
{
    PageType = Document;
    SourceTable = "LT NRC Row";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(HostNo; Rec."No.") { ApplicationArea = All; }
            part(Lines; "LT NRC CP DocNoRow") { ApplicationArea = All; }
        }
    }
}
// A copy of the self-filled part that only FirstOpen_ListPlusNoRow_ThenCallSequence opens.
page 67240 "LT NRC CP ListPlusNoRow"
{
    PageType = ListPart;
    SourceTable = "LT NRC Row";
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
        Log: Codeunit "LT NRC Log";
    begin
        Log.Fill(Rec);
    end;

    trigger OnFindRecord(Which: Text): Boolean
    var
        Log: Codeunit "LT NRC Log";
    begin
        exit(Log.Find(Rec, Which));
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    var
        Log: Codeunit "LT NRC Log";
    begin
        exit(Log.Next(Rec, Steps));
    end;

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "LT NRC Log";
    begin
        Log.Add('R:' + Rec."No.");
    end;
}
// A copy of a ListPlus host with no row and no trigger that only FirstOpen_ListPlusNoRow_ThenCallSequence opens.
page 67241 "LT NRC CH ListPlusNoRow"
{
    PageType = ListPlus;
    SourceTable = "LT NRC Row";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(HostNo; Rec."No.") { ApplicationArea = All; }
            part(Lines; "LT NRC CP ListPlusNoRow") { ApplicationArea = All; }
        }
    }
}
// A copy of the self-filled part that only FirstOpen_CardOpenNoRow_ThenCallSequence opens.
page 67242 "LT NRC CP CardOpenNoRow"
{
    PageType = ListPart;
    SourceTable = "LT NRC Row";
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
        Log: Codeunit "LT NRC Log";
    begin
        Log.Fill(Rec);
    end;

    trigger OnFindRecord(Which: Text): Boolean
    var
        Log: Codeunit "LT NRC Log";
    begin
        exit(Log.Find(Rec, Which));
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    var
        Log: Codeunit "LT NRC Log";
    begin
        exit(Log.Next(Rec, Steps));
    end;

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "LT NRC Log";
    begin
        Log.Add('R:' + Rec."No.");
    end;
}
// A copy of a Card host with no row whose only trigger is an empty OnOpenPage that only FirstOpen_CardOpenNoRow_ThenCallSequence opens.
page 67243 "LT NRC CH CardOpenNoRow"
{
    PageType = Card;
    SourceTable = "LT NRC Row";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(HostNo; Rec."No.") { ApplicationArea = All; }
            part(Lines; "LT NRC CP CardOpenNoRow") { ApplicationArea = All; }
        }
    }

    trigger OnOpenPage()
    begin
    end;
}
// A copy of the stored part that only FirstOpen_CardStored_ThenCallSequence opens.
page 67244 "LT NRC CP CardStored"
{
    PageType = ListPart;
    SourceTable = "LT NRC Row";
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
        Log: Codeunit "LT NRC Log";
    begin
        exit(Log.Find(Rec, Which));
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    var
        Log: Codeunit "LT NRC Log";
    begin
        exit(Log.Next(Rec, Steps));
    end;

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "LT NRC Log";
    begin
        Log.Add('R:' + Rec."No.");
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    var
        Log: Codeunit "LT NRC Log";
    begin
        Log.Add('W');
    end;
}
// A copy of a Card host with no row over the stored part that only FirstOpen_CardStored_ThenCallSequence opens.
page 67245 "LT NRC CH CardStored"
{
    PageType = Card;
    SourceTable = "LT NRC Row";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(HostNo; Rec."No.") { ApplicationArea = All; }
            part(Lines; "LT NRC CP CardStored") { ApplicationArea = All; }
        }
    }
}
// A copy of the self-filled part that only FirstOpen_CardNoRow_ThenProperties opens.
page 67246 "LT NRC CP CardNoRowProps"
{
    PageType = ListPart;
    SourceTable = "LT NRC Row";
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
        Log: Codeunit "LT NRC Log";
    begin
        Log.Fill(Rec);
    end;

    trigger OnFindRecord(Which: Text): Boolean
    var
        Log: Codeunit "LT NRC Log";
    begin
        exit(Log.Find(Rec, Which));
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    var
        Log: Codeunit "LT NRC Log";
    begin
        exit(Log.Next(Rec, Steps));
    end;

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "LT NRC Log";
    begin
        Log.Add('R:' + Rec."No.");
    end;
}
// A copy of a Card host with no row and no trigger that only FirstOpen_CardNoRow_ThenProperties opens.
page 67247 "LT NRC CH CardNoRowProps"
{
    PageType = Card;
    SourceTable = "LT NRC Row";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(HostNo; Rec."No.") { ApplicationArea = All; }
            part(Lines; "LT NRC CP CardNoRowProps") { ApplicationArea = All; }
        }
    }
}
codeunit 67248 "LT NRC Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT NRC Log";
        Act: Option
            Current,First,Next,Last,Previous,GoToKey,PartFilterNo,
            PartFilterName,PartCurrentKey,PartDescending,HostFilterNo,HostFilterName,HostNo,PartName,
            ViewAction;
        Prop: Option
            HostCaption,HostEditable,HostErrCount,HostErr,HostNoCaption,HostNoEditable,HostNoEnabled,
            HostNoVisible,HostNoHideValue,HostNoShowMandatory,HostNoOptionCount,HostNoErrCount,HostNoErr,PartCaption,
            PartEditable,PartEnabled,PartVisible,PartErrCount,PartErr,NoCaption,NoEditable,
            NoEnabled,NoVisible,NoHideValue,NoShowMandatory,NoOptionCount,NoErrCount,NoErr,
            HostGetFilter,HostCurrentKeyGet,PartGetFilter,PartCurrentKeyGet;

    // The rows of the temporary parts are their own (each fills them in its OnOpenPage); the normal table's are deleted.
    local procedure Initialize()
    var
        Row: Record "LT NRC Row";
    begin
        Row.DeleteAll();
        Log.Clear();
        Clear(Observer);
    end;

    local procedure InsertStoredRows()
    var
        Row: Record "LT NRC Row";
    begin
        Log.InsertRows(Row);
    end;

    local procedure InsertRow(No: Code[10]; RowName: Text[30])
    var
        Row: Record "LT NRC Row";
    begin
        Log.Insert(Row, No, RowName);
    end;

    local procedure RenameRow(No: Code[10]; RowName: Text[30])
    var
        Row: Record "LT NRC Row";
    begin
        Row.Get(No);
        Row.Name := RowName;
        Row.Modify();
    end;

    [TryFunction]
    local procedure TryStep67231(var H: TestPage "LT NRC Card No Row"; Act: Option
            Current,First,Next,Last,Previous,GoToKey,PartFilterNo,
            PartFilterName,PartCurrentKey,PartDescending,HostFilterNo,HostFilterName,HostNo,PartName,
            ViewAction; Arg: Text; var Result: Text)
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
            Act::PartName:
                Result := H.Lines.NameCtl.Value();
            Act::ViewAction:
                H.View().Invoke();
        end;
    end;

    // Observes the call's answer (or its error) as Name, then the log of the call as Name_log.
    local procedure Call67231(Name: Text; var H: TestPage "LT NRC Card No Row"; Act: Option
            Current,First,Next,Last,Previous,GoToKey,PartFilterNo,
            PartFilterName,PartCurrentKey,PartDescending,HostFilterNo,HostFilterName,HostNo,PartName,
            ViewAction; Arg: Text)
    var
        Result: Text;
    begin
        ClearLastError();
        if TryStep67231(H, Act, Arg, Result) then
            Observer.Observe(Name, Result)
        else
            Observer.ObserveError(Name);
        Observer.Observe(Name + '_log', Log.Take());
    end;

    // Observes a read with no log of its own (the part's current row, a property).
    local procedure Read67231(Name: Text; var H: TestPage "LT NRC Card No Row"; Act: Option
            Current,First,Next,Last,Previous,GoToKey,PartFilterNo,
            PartFilterName,PartCurrentKey,PartDescending,HostFilterNo,HostFilterName,HostNo,PartName,
            ViewAction)
    var
        Result: Text;
    begin
        ClearLastError();
        if TryStep67231(H, Act, '', Result) then
            Observer.Observe(Name, Result)
        else
            Observer.ObserveError(Name);
    end;

    // A call, then the part's current row as Name_cur.
    local procedure Step67231(Name: Text; var H: TestPage "LT NRC Card No Row"; Act: Option
            Current,First,Next,Last,Previous,GoToKey,PartFilterNo,
            PartFilterName,PartCurrentKey,PartDescending,HostFilterNo,HostFilterName,HostNo,PartName,
            ViewAction; Arg: Text)
    begin
        Call67231(Name, H, Act, Arg);
        Read67231(Name + '_cur', H, Act::Current);
    end;

    [TryFunction]
    local procedure TryProp67231(var H: TestPage "LT NRC Card No Row"; Prop: Option
            HostCaption,HostEditable,HostErrCount,HostErr,HostNoCaption,HostNoEditable,HostNoEnabled,
            HostNoVisible,HostNoHideValue,HostNoShowMandatory,HostNoOptionCount,HostNoErrCount,HostNoErr,PartCaption,
            PartEditable,PartEnabled,PartVisible,PartErrCount,PartErr,NoCaption,NoEditable,
            NoEnabled,NoVisible,NoHideValue,NoShowMandatory,NoOptionCount,NoErrCount,NoErr,
            HostGetFilter,HostCurrentKeyGet,PartGetFilter,PartCurrentKeyGet; var Result: Text)
    begin
        case Prop of
            Prop::HostCaption:
                Result := H.Caption();
            Prop::HostEditable:
                Result := Format(H.Editable());
            Prop::HostErrCount:
                Result := Format(H.ValidationErrorCount());
            Prop::HostErr:
                Result := H.GetValidationError();
            Prop::HostNoCaption:
                Result := H.HostNo.Caption();
            Prop::HostNoEditable:
                Result := Format(H.HostNo.Editable());
            Prop::HostNoEnabled:
                Result := Format(H.HostNo.Enabled());
            Prop::HostNoVisible:
                Result := Format(H.HostNo.Visible());
            Prop::HostNoHideValue:
                Result := Format(H.HostNo.HideValue());
            Prop::HostNoShowMandatory:
                Result := Format(H.HostNo.ShowMandatory());
            Prop::HostNoOptionCount:
                Result := Format(H.HostNo.OptionCount());
            Prop::HostNoErrCount:
                Result := Format(H.HostNo.ValidationErrorCount());
            Prop::HostNoErr:
                Result := H.HostNo.GetValidationError();
            Prop::PartCaption:
                Result := H.Lines.Caption();
            Prop::PartEditable:
                Result := Format(H.Lines.Editable());
            Prop::PartEnabled:
                Result := Format(H.Lines.Enabled());
            Prop::PartVisible:
                Result := Format(H.Lines.Visible());
            Prop::PartErrCount:
                Result := Format(H.Lines.ValidationErrorCount());
            Prop::PartErr:
                Result := H.Lines.GetValidationError();
            Prop::NoCaption:
                Result := H.Lines.NoCtl.Caption();
            Prop::NoEditable:
                Result := Format(H.Lines.NoCtl.Editable());
            Prop::NoEnabled:
                Result := Format(H.Lines.NoCtl.Enabled());
            Prop::NoVisible:
                Result := Format(H.Lines.NoCtl.Visible());
            Prop::NoHideValue:
                Result := Format(H.Lines.NoCtl.HideValue());
            Prop::NoShowMandatory:
                Result := Format(H.Lines.NoCtl.ShowMandatory());
            Prop::NoOptionCount:
                Result := Format(H.Lines.NoCtl.OptionCount());
            Prop::NoErrCount:
                Result := Format(H.Lines.NoCtl.ValidationErrorCount());
            Prop::NoErr:
                Result := H.Lines.NoCtl.GetValidationError();
            Prop::HostGetFilter:
                Result := H.Filter.GetFilter("No.");
            Prop::HostCurrentKeyGet:
                Result := H.Filter.CurrentKey();
            Prop::PartGetFilter:
                Result := H.Lines.Filter.GetFilter("No.");
            Prop::PartCurrentKeyGet:
                Result := H.Lines.Filter.CurrentKey();
        end;
    end;

    // Observes a property of the host, the part or their fields (or its error).
    local procedure ReadProp67231(Name: Text; var H: TestPage "LT NRC Card No Row"; Prop: Option
            HostCaption,HostEditable,HostErrCount,HostErr,HostNoCaption,HostNoEditable,HostNoEnabled,
            HostNoVisible,HostNoHideValue,HostNoShowMandatory,HostNoOptionCount,HostNoErrCount,HostNoErr,PartCaption,
            PartEditable,PartEnabled,PartVisible,PartErrCount,PartErr,NoCaption,NoEditable,
            NoEnabled,NoVisible,NoHideValue,NoShowMandatory,NoOptionCount,NoErrCount,NoErr,
            HostGetFilter,HostCurrentKeyGet,PartGetFilter,PartCurrentKeyGet)
    var
        Result: Text;
    begin
        ClearLastError();
        if TryProp67231(H, Prop, Result) then
            Observer.Observe(Name, Result)
        else
            Observer.ObserveError(Name);
    end;

    [TryFunction]
    local procedure TryStep67232(var H: TestPage "LT NRC Doc No Row"; Act: Option
            Current,First,Next,Last,Previous,GoToKey,PartFilterNo,
            PartFilterName,PartCurrentKey,PartDescending,HostFilterNo,HostFilterName,HostNo,PartName,
            ViewAction; Arg: Text; var Result: Text)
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
            Act::PartName:
                Result := H.Lines.NameCtl.Value();
            Act::ViewAction:
                H.View().Invoke();
        end;
    end;

    // Observes the call's answer (or its error) as Name, then the log of the call as Name_log.
    local procedure Call67232(Name: Text; var H: TestPage "LT NRC Doc No Row"; Act: Option
            Current,First,Next,Last,Previous,GoToKey,PartFilterNo,
            PartFilterName,PartCurrentKey,PartDescending,HostFilterNo,HostFilterName,HostNo,PartName,
            ViewAction; Arg: Text)
    var
        Result: Text;
    begin
        ClearLastError();
        if TryStep67232(H, Act, Arg, Result) then
            Observer.Observe(Name, Result)
        else
            Observer.ObserveError(Name);
        Observer.Observe(Name + '_log', Log.Take());
    end;

    // Observes a read with no log of its own (the part's current row, a property).
    local procedure Read67232(Name: Text; var H: TestPage "LT NRC Doc No Row"; Act: Option
            Current,First,Next,Last,Previous,GoToKey,PartFilterNo,
            PartFilterName,PartCurrentKey,PartDescending,HostFilterNo,HostFilterName,HostNo,PartName,
            ViewAction)
    var
        Result: Text;
    begin
        ClearLastError();
        if TryStep67232(H, Act, '', Result) then
            Observer.Observe(Name, Result)
        else
            Observer.ObserveError(Name);
    end;

    // A call, then the part's current row as Name_cur.
    local procedure Step67232(Name: Text; var H: TestPage "LT NRC Doc No Row"; Act: Option
            Current,First,Next,Last,Previous,GoToKey,PartFilterNo,
            PartFilterName,PartCurrentKey,PartDescending,HostFilterNo,HostFilterName,HostNo,PartName,
            ViewAction; Arg: Text)
    begin
        Call67232(Name, H, Act, Arg);
        Read67232(Name + '_cur', H, Act::Current);
    end;

    [TryFunction]
    local procedure TryStep67233(var H: TestPage "LT NRC ListPlus No Row"; Act: Option
            Current,First,Next,Last,Previous,GoToKey,PartFilterNo,
            PartFilterName,PartCurrentKey,PartDescending,HostFilterNo,HostFilterName,HostNo,PartName,
            ViewAction; Arg: Text; var Result: Text)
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
            Act::PartName:
                Result := H.Lines.NameCtl.Value();
            Act::ViewAction:
                H.View().Invoke();
        end;
    end;

    // Observes the call's answer (or its error) as Name, then the log of the call as Name_log.
    local procedure Call67233(Name: Text; var H: TestPage "LT NRC ListPlus No Row"; Act: Option
            Current,First,Next,Last,Previous,GoToKey,PartFilterNo,
            PartFilterName,PartCurrentKey,PartDescending,HostFilterNo,HostFilterName,HostNo,PartName,
            ViewAction; Arg: Text)
    var
        Result: Text;
    begin
        ClearLastError();
        if TryStep67233(H, Act, Arg, Result) then
            Observer.Observe(Name, Result)
        else
            Observer.ObserveError(Name);
        Observer.Observe(Name + '_log', Log.Take());
    end;

    // Observes a read with no log of its own (the part's current row, a property).
    local procedure Read67233(Name: Text; var H: TestPage "LT NRC ListPlus No Row"; Act: Option
            Current,First,Next,Last,Previous,GoToKey,PartFilterNo,
            PartFilterName,PartCurrentKey,PartDescending,HostFilterNo,HostFilterName,HostNo,PartName,
            ViewAction)
    var
        Result: Text;
    begin
        ClearLastError();
        if TryStep67233(H, Act, '', Result) then
            Observer.Observe(Name, Result)
        else
            Observer.ObserveError(Name);
    end;

    // A call, then the part's current row as Name_cur.
    local procedure Step67233(Name: Text; var H: TestPage "LT NRC ListPlus No Row"; Act: Option
            Current,First,Next,Last,Previous,GoToKey,PartFilterNo,
            PartFilterName,PartCurrentKey,PartDescending,HostFilterNo,HostFilterName,HostNo,PartName,
            ViewAction; Arg: Text)
    begin
        Call67233(Name, H, Act, Arg);
        Read67233(Name + '_cur', H, Act::Current);
    end;

    [TryFunction]
    local procedure TryStep67234(var H: TestPage "LT NRC Card Open No Row"; Act: Option
            Current,First,Next,Last,Previous,GoToKey,PartFilterNo,
            PartFilterName,PartCurrentKey,PartDescending,HostFilterNo,HostFilterName,HostNo,PartName,
            ViewAction; Arg: Text; var Result: Text)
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
            Act::PartName:
                Result := H.Lines.NameCtl.Value();
            Act::ViewAction:
                H.View().Invoke();
        end;
    end;

    // Observes the call's answer (or its error) as Name, then the log of the call as Name_log.
    local procedure Call67234(Name: Text; var H: TestPage "LT NRC Card Open No Row"; Act: Option
            Current,First,Next,Last,Previous,GoToKey,PartFilterNo,
            PartFilterName,PartCurrentKey,PartDescending,HostFilterNo,HostFilterName,HostNo,PartName,
            ViewAction; Arg: Text)
    var
        Result: Text;
    begin
        ClearLastError();
        if TryStep67234(H, Act, Arg, Result) then
            Observer.Observe(Name, Result)
        else
            Observer.ObserveError(Name);
        Observer.Observe(Name + '_log', Log.Take());
    end;

    // Observes a read with no log of its own (the part's current row, a property).
    local procedure Read67234(Name: Text; var H: TestPage "LT NRC Card Open No Row"; Act: Option
            Current,First,Next,Last,Previous,GoToKey,PartFilterNo,
            PartFilterName,PartCurrentKey,PartDescending,HostFilterNo,HostFilterName,HostNo,PartName,
            ViewAction)
    var
        Result: Text;
    begin
        ClearLastError();
        if TryStep67234(H, Act, '', Result) then
            Observer.Observe(Name, Result)
        else
            Observer.ObserveError(Name);
    end;

    // A call, then the part's current row as Name_cur.
    local procedure Step67234(Name: Text; var H: TestPage "LT NRC Card Open No Row"; Act: Option
            Current,First,Next,Last,Previous,GoToKey,PartFilterNo,
            PartFilterName,PartCurrentKey,PartDescending,HostFilterNo,HostFilterName,HostNo,PartName,
            ViewAction; Arg: Text)
    begin
        Call67234(Name, H, Act, Arg);
        Read67234(Name + '_cur', H, Act::Current);
    end;

    [TryFunction]
    local procedure TryStep67235(var H: TestPage "LT NRC Card Stored"; Act: Option
            Current,First,Next,Last,Previous,GoToKey,PartFilterNo,
            PartFilterName,PartCurrentKey,PartDescending,HostFilterNo,HostFilterName,HostNo,PartName,
            ViewAction; Arg: Text; var Result: Text)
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
            Act::PartName:
                Result := H.Lines.NameCtl.Value();
            Act::ViewAction:
                H.View().Invoke();
        end;
    end;

    // Observes the call's answer (or its error) as Name, then the log of the call as Name_log.
    local procedure Call67235(Name: Text; var H: TestPage "LT NRC Card Stored"; Act: Option
            Current,First,Next,Last,Previous,GoToKey,PartFilterNo,
            PartFilterName,PartCurrentKey,PartDescending,HostFilterNo,HostFilterName,HostNo,PartName,
            ViewAction; Arg: Text)
    var
        Result: Text;
    begin
        ClearLastError();
        if TryStep67235(H, Act, Arg, Result) then
            Observer.Observe(Name, Result)
        else
            Observer.ObserveError(Name);
        Observer.Observe(Name + '_log', Log.Take());
    end;

    // Observes a read with no log of its own (the part's current row, a property).
    local procedure Read67235(Name: Text; var H: TestPage "LT NRC Card Stored"; Act: Option
            Current,First,Next,Last,Previous,GoToKey,PartFilterNo,
            PartFilterName,PartCurrentKey,PartDescending,HostFilterNo,HostFilterName,HostNo,PartName,
            ViewAction)
    var
        Result: Text;
    begin
        ClearLastError();
        if TryStep67235(H, Act, '', Result) then
            Observer.Observe(Name, Result)
        else
            Observer.ObserveError(Name);
    end;

    // A call, then the part's current row as Name_cur.
    local procedure Step67235(Name: Text; var H: TestPage "LT NRC Card Stored"; Act: Option
            Current,First,Next,Last,Previous,GoToKey,PartFilterNo,
            PartFilterName,PartCurrentKey,PartDescending,HostFilterNo,HostFilterName,HostNo,PartName,
            ViewAction; Arg: Text)
    begin
        Call67235(Name, H, Act, Arg);
        Read67235(Name + '_cur', H, Act::Current);
    end;

    [TryFunction]
    local procedure TryStep67237(var H: TestPage "LT NRC CH CardNoRow"; Act: Option
            Current,First,Next,Last,Previous,GoToKey,PartFilterNo,
            PartFilterName,PartCurrentKey,PartDescending,HostFilterNo,HostFilterName,HostNo,PartName,
            ViewAction; Arg: Text; var Result: Text)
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
            Act::PartName:
                Result := H.Lines.NameCtl.Value();
            Act::ViewAction:
                H.View().Invoke();
        end;
    end;

    // Observes the call's answer (or its error) as Name, then the log of the call as Name_log.
    local procedure Call67237(Name: Text; var H: TestPage "LT NRC CH CardNoRow"; Act: Option
            Current,First,Next,Last,Previous,GoToKey,PartFilterNo,
            PartFilterName,PartCurrentKey,PartDescending,HostFilterNo,HostFilterName,HostNo,PartName,
            ViewAction; Arg: Text)
    var
        Result: Text;
    begin
        ClearLastError();
        if TryStep67237(H, Act, Arg, Result) then
            Observer.Observe(Name, Result)
        else
            Observer.ObserveError(Name);
        Observer.Observe(Name + '_log', Log.Take());
    end;

    // Observes a read with no log of its own (the part's current row, a property).
    local procedure Read67237(Name: Text; var H: TestPage "LT NRC CH CardNoRow"; Act: Option
            Current,First,Next,Last,Previous,GoToKey,PartFilterNo,
            PartFilterName,PartCurrentKey,PartDescending,HostFilterNo,HostFilterName,HostNo,PartName,
            ViewAction)
    var
        Result: Text;
    begin
        ClearLastError();
        if TryStep67237(H, Act, '', Result) then
            Observer.Observe(Name, Result)
        else
            Observer.ObserveError(Name);
    end;

    // A call, then the part's current row as Name_cur.
    local procedure Step67237(Name: Text; var H: TestPage "LT NRC CH CardNoRow"; Act: Option
            Current,First,Next,Last,Previous,GoToKey,PartFilterNo,
            PartFilterName,PartCurrentKey,PartDescending,HostFilterNo,HostFilterName,HostNo,PartName,
            ViewAction; Arg: Text)
    begin
        Call67237(Name, H, Act, Arg);
        Read67237(Name + '_cur', H, Act::Current);
    end;

    [TryFunction]
    local procedure TryStep67239(var H: TestPage "LT NRC CH DocNoRow"; Act: Option
            Current,First,Next,Last,Previous,GoToKey,PartFilterNo,
            PartFilterName,PartCurrentKey,PartDescending,HostFilterNo,HostFilterName,HostNo,PartName,
            ViewAction; Arg: Text; var Result: Text)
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
            Act::PartName:
                Result := H.Lines.NameCtl.Value();
            Act::ViewAction:
                H.View().Invoke();
        end;
    end;

    // Observes the call's answer (or its error) as Name, then the log of the call as Name_log.
    local procedure Call67239(Name: Text; var H: TestPage "LT NRC CH DocNoRow"; Act: Option
            Current,First,Next,Last,Previous,GoToKey,PartFilterNo,
            PartFilterName,PartCurrentKey,PartDescending,HostFilterNo,HostFilterName,HostNo,PartName,
            ViewAction; Arg: Text)
    var
        Result: Text;
    begin
        ClearLastError();
        if TryStep67239(H, Act, Arg, Result) then
            Observer.Observe(Name, Result)
        else
            Observer.ObserveError(Name);
        Observer.Observe(Name + '_log', Log.Take());
    end;

    // Observes a read with no log of its own (the part's current row, a property).
    local procedure Read67239(Name: Text; var H: TestPage "LT NRC CH DocNoRow"; Act: Option
            Current,First,Next,Last,Previous,GoToKey,PartFilterNo,
            PartFilterName,PartCurrentKey,PartDescending,HostFilterNo,HostFilterName,HostNo,PartName,
            ViewAction)
    var
        Result: Text;
    begin
        ClearLastError();
        if TryStep67239(H, Act, '', Result) then
            Observer.Observe(Name, Result)
        else
            Observer.ObserveError(Name);
    end;

    // A call, then the part's current row as Name_cur.
    local procedure Step67239(Name: Text; var H: TestPage "LT NRC CH DocNoRow"; Act: Option
            Current,First,Next,Last,Previous,GoToKey,PartFilterNo,
            PartFilterName,PartCurrentKey,PartDescending,HostFilterNo,HostFilterName,HostNo,PartName,
            ViewAction; Arg: Text)
    begin
        Call67239(Name, H, Act, Arg);
        Read67239(Name + '_cur', H, Act::Current);
    end;

    [TryFunction]
    local procedure TryStep67241(var H: TestPage "LT NRC CH ListPlusNoRow"; Act: Option
            Current,First,Next,Last,Previous,GoToKey,PartFilterNo,
            PartFilterName,PartCurrentKey,PartDescending,HostFilterNo,HostFilterName,HostNo,PartName,
            ViewAction; Arg: Text; var Result: Text)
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
            Act::PartName:
                Result := H.Lines.NameCtl.Value();
            Act::ViewAction:
                H.View().Invoke();
        end;
    end;

    // Observes the call's answer (or its error) as Name, then the log of the call as Name_log.
    local procedure Call67241(Name: Text; var H: TestPage "LT NRC CH ListPlusNoRow"; Act: Option
            Current,First,Next,Last,Previous,GoToKey,PartFilterNo,
            PartFilterName,PartCurrentKey,PartDescending,HostFilterNo,HostFilterName,HostNo,PartName,
            ViewAction; Arg: Text)
    var
        Result: Text;
    begin
        ClearLastError();
        if TryStep67241(H, Act, Arg, Result) then
            Observer.Observe(Name, Result)
        else
            Observer.ObserveError(Name);
        Observer.Observe(Name + '_log', Log.Take());
    end;

    // Observes a read with no log of its own (the part's current row, a property).
    local procedure Read67241(Name: Text; var H: TestPage "LT NRC CH ListPlusNoRow"; Act: Option
            Current,First,Next,Last,Previous,GoToKey,PartFilterNo,
            PartFilterName,PartCurrentKey,PartDescending,HostFilterNo,HostFilterName,HostNo,PartName,
            ViewAction)
    var
        Result: Text;
    begin
        ClearLastError();
        if TryStep67241(H, Act, '', Result) then
            Observer.Observe(Name, Result)
        else
            Observer.ObserveError(Name);
    end;

    // A call, then the part's current row as Name_cur.
    local procedure Step67241(Name: Text; var H: TestPage "LT NRC CH ListPlusNoRow"; Act: Option
            Current,First,Next,Last,Previous,GoToKey,PartFilterNo,
            PartFilterName,PartCurrentKey,PartDescending,HostFilterNo,HostFilterName,HostNo,PartName,
            ViewAction; Arg: Text)
    begin
        Call67241(Name, H, Act, Arg);
        Read67241(Name + '_cur', H, Act::Current);
    end;

    [TryFunction]
    local procedure TryStep67243(var H: TestPage "LT NRC CH CardOpenNoRow"; Act: Option
            Current,First,Next,Last,Previous,GoToKey,PartFilterNo,
            PartFilterName,PartCurrentKey,PartDescending,HostFilterNo,HostFilterName,HostNo,PartName,
            ViewAction; Arg: Text; var Result: Text)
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
            Act::PartName:
                Result := H.Lines.NameCtl.Value();
            Act::ViewAction:
                H.View().Invoke();
        end;
    end;

    // Observes the call's answer (or its error) as Name, then the log of the call as Name_log.
    local procedure Call67243(Name: Text; var H: TestPage "LT NRC CH CardOpenNoRow"; Act: Option
            Current,First,Next,Last,Previous,GoToKey,PartFilterNo,
            PartFilterName,PartCurrentKey,PartDescending,HostFilterNo,HostFilterName,HostNo,PartName,
            ViewAction; Arg: Text)
    var
        Result: Text;
    begin
        ClearLastError();
        if TryStep67243(H, Act, Arg, Result) then
            Observer.Observe(Name, Result)
        else
            Observer.ObserveError(Name);
        Observer.Observe(Name + '_log', Log.Take());
    end;

    // Observes a read with no log of its own (the part's current row, a property).
    local procedure Read67243(Name: Text; var H: TestPage "LT NRC CH CardOpenNoRow"; Act: Option
            Current,First,Next,Last,Previous,GoToKey,PartFilterNo,
            PartFilterName,PartCurrentKey,PartDescending,HostFilterNo,HostFilterName,HostNo,PartName,
            ViewAction)
    var
        Result: Text;
    begin
        ClearLastError();
        if TryStep67243(H, Act, '', Result) then
            Observer.Observe(Name, Result)
        else
            Observer.ObserveError(Name);
    end;

    // A call, then the part's current row as Name_cur.
    local procedure Step67243(Name: Text; var H: TestPage "LT NRC CH CardOpenNoRow"; Act: Option
            Current,First,Next,Last,Previous,GoToKey,PartFilterNo,
            PartFilterName,PartCurrentKey,PartDescending,HostFilterNo,HostFilterName,HostNo,PartName,
            ViewAction; Arg: Text)
    begin
        Call67243(Name, H, Act, Arg);
        Read67243(Name + '_cur', H, Act::Current);
    end;

    [TryFunction]
    local procedure TryStep67245(var H: TestPage "LT NRC CH CardStored"; Act: Option
            Current,First,Next,Last,Previous,GoToKey,PartFilterNo,
            PartFilterName,PartCurrentKey,PartDescending,HostFilterNo,HostFilterName,HostNo,PartName,
            ViewAction; Arg: Text; var Result: Text)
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
            Act::PartName:
                Result := H.Lines.NameCtl.Value();
            Act::ViewAction:
                H.View().Invoke();
        end;
    end;

    // Observes the call's answer (or its error) as Name, then the log of the call as Name_log.
    local procedure Call67245(Name: Text; var H: TestPage "LT NRC CH CardStored"; Act: Option
            Current,First,Next,Last,Previous,GoToKey,PartFilterNo,
            PartFilterName,PartCurrentKey,PartDescending,HostFilterNo,HostFilterName,HostNo,PartName,
            ViewAction; Arg: Text)
    var
        Result: Text;
    begin
        ClearLastError();
        if TryStep67245(H, Act, Arg, Result) then
            Observer.Observe(Name, Result)
        else
            Observer.ObserveError(Name);
        Observer.Observe(Name + '_log', Log.Take());
    end;

    // Observes a read with no log of its own (the part's current row, a property).
    local procedure Read67245(Name: Text; var H: TestPage "LT NRC CH CardStored"; Act: Option
            Current,First,Next,Last,Previous,GoToKey,PartFilterNo,
            PartFilterName,PartCurrentKey,PartDescending,HostFilterNo,HostFilterName,HostNo,PartName,
            ViewAction)
    var
        Result: Text;
    begin
        ClearLastError();
        if TryStep67245(H, Act, '', Result) then
            Observer.Observe(Name, Result)
        else
            Observer.ObserveError(Name);
    end;

    // A call, then the part's current row as Name_cur.
    local procedure Step67245(Name: Text; var H: TestPage "LT NRC CH CardStored"; Act: Option
            Current,First,Next,Last,Previous,GoToKey,PartFilterNo,
            PartFilterName,PartCurrentKey,PartDescending,HostFilterNo,HostFilterName,HostNo,PartName,
            ViewAction; Arg: Text)
    begin
        Call67245(Name, H, Act, Arg);
        Read67245(Name + '_cur', H, Act::Current);
    end;

    [TryFunction]
    local procedure TryStep67247(var H: TestPage "LT NRC CH CardNoRowProps"; Act: Option
            Current,First,Next,Last,Previous,GoToKey,PartFilterNo,
            PartFilterName,PartCurrentKey,PartDescending,HostFilterNo,HostFilterName,HostNo,PartName,
            ViewAction; Arg: Text; var Result: Text)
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
            Act::PartName:
                Result := H.Lines.NameCtl.Value();
            Act::ViewAction:
                H.View().Invoke();
        end;
    end;

    // Observes the call's answer (or its error) as Name, then the log of the call as Name_log.
    local procedure Call67247(Name: Text; var H: TestPage "LT NRC CH CardNoRowProps"; Act: Option
            Current,First,Next,Last,Previous,GoToKey,PartFilterNo,
            PartFilterName,PartCurrentKey,PartDescending,HostFilterNo,HostFilterName,HostNo,PartName,
            ViewAction; Arg: Text)
    var
        Result: Text;
    begin
        ClearLastError();
        if TryStep67247(H, Act, Arg, Result) then
            Observer.Observe(Name, Result)
        else
            Observer.ObserveError(Name);
        Observer.Observe(Name + '_log', Log.Take());
    end;

    // Observes a read with no log of its own (the part's current row, a property).
    local procedure Read67247(Name: Text; var H: TestPage "LT NRC CH CardNoRowProps"; Act: Option
            Current,First,Next,Last,Previous,GoToKey,PartFilterNo,
            PartFilterName,PartCurrentKey,PartDescending,HostFilterNo,HostFilterName,HostNo,PartName,
            ViewAction)
    var
        Result: Text;
    begin
        ClearLastError();
        if TryStep67247(H, Act, '', Result) then
            Observer.Observe(Name, Result)
        else
            Observer.ObserveError(Name);
    end;

    // A call, then the part's current row as Name_cur.
    local procedure Step67247(Name: Text; var H: TestPage "LT NRC CH CardNoRowProps"; Act: Option
            Current,First,Next,Last,Previous,GoToKey,PartFilterNo,
            PartFilterName,PartCurrentKey,PartDescending,HostFilterNo,HostFilterName,HostNo,PartName,
            ViewAction; Arg: Text)
    begin
        Call67247(Name, H, Act, Arg);
        Read67247(Name + '_cur', H, Act::Current);
    end;

    [TryFunction]
    local procedure TryProp67247(var H: TestPage "LT NRC CH CardNoRowProps"; Prop: Option
            HostCaption,HostEditable,HostErrCount,HostErr,HostNoCaption,HostNoEditable,HostNoEnabled,
            HostNoVisible,HostNoHideValue,HostNoShowMandatory,HostNoOptionCount,HostNoErrCount,HostNoErr,PartCaption,
            PartEditable,PartEnabled,PartVisible,PartErrCount,PartErr,NoCaption,NoEditable,
            NoEnabled,NoVisible,NoHideValue,NoShowMandatory,NoOptionCount,NoErrCount,NoErr,
            HostGetFilter,HostCurrentKeyGet,PartGetFilter,PartCurrentKeyGet; var Result: Text)
    begin
        case Prop of
            Prop::HostCaption:
                Result := H.Caption();
            Prop::HostEditable:
                Result := Format(H.Editable());
            Prop::HostErrCount:
                Result := Format(H.ValidationErrorCount());
            Prop::HostErr:
                Result := H.GetValidationError();
            Prop::HostNoCaption:
                Result := H.HostNo.Caption();
            Prop::HostNoEditable:
                Result := Format(H.HostNo.Editable());
            Prop::HostNoEnabled:
                Result := Format(H.HostNo.Enabled());
            Prop::HostNoVisible:
                Result := Format(H.HostNo.Visible());
            Prop::HostNoHideValue:
                Result := Format(H.HostNo.HideValue());
            Prop::HostNoShowMandatory:
                Result := Format(H.HostNo.ShowMandatory());
            Prop::HostNoOptionCount:
                Result := Format(H.HostNo.OptionCount());
            Prop::HostNoErrCount:
                Result := Format(H.HostNo.ValidationErrorCount());
            Prop::HostNoErr:
                Result := H.HostNo.GetValidationError();
            Prop::PartCaption:
                Result := H.Lines.Caption();
            Prop::PartEditable:
                Result := Format(H.Lines.Editable());
            Prop::PartEnabled:
                Result := Format(H.Lines.Enabled());
            Prop::PartVisible:
                Result := Format(H.Lines.Visible());
            Prop::PartErrCount:
                Result := Format(H.Lines.ValidationErrorCount());
            Prop::PartErr:
                Result := H.Lines.GetValidationError();
            Prop::NoCaption:
                Result := H.Lines.NoCtl.Caption();
            Prop::NoEditable:
                Result := Format(H.Lines.NoCtl.Editable());
            Prop::NoEnabled:
                Result := Format(H.Lines.NoCtl.Enabled());
            Prop::NoVisible:
                Result := Format(H.Lines.NoCtl.Visible());
            Prop::NoHideValue:
                Result := Format(H.Lines.NoCtl.HideValue());
            Prop::NoShowMandatory:
                Result := Format(H.Lines.NoCtl.ShowMandatory());
            Prop::NoOptionCount:
                Result := Format(H.Lines.NoCtl.OptionCount());
            Prop::NoErrCount:
                Result := Format(H.Lines.NoCtl.ValidationErrorCount());
            Prop::NoErr:
                Result := H.Lines.NoCtl.GetValidationError();
            Prop::HostGetFilter:
                Result := H.Filter.GetFilter("No.");
            Prop::HostCurrentKeyGet:
                Result := H.Filter.CurrentKey();
            Prop::PartGetFilter:
                Result := H.Lines.Filter.GetFilter("No.");
            Prop::PartCurrentKeyGet:
                Result := H.Lines.Filter.CurrentKey();
        end;
    end;

    // Observes a property of the host, the part or their fields (or its error).
    local procedure ReadProp67247(Name: Text; var H: TestPage "LT NRC CH CardNoRowProps"; Prop: Option
            HostCaption,HostEditable,HostErrCount,HostErr,HostNoCaption,HostNoEditable,HostNoEnabled,
            HostNoVisible,HostNoHideValue,HostNoShowMandatory,HostNoOptionCount,HostNoErrCount,HostNoErr,PartCaption,
            PartEditable,PartEnabled,PartVisible,PartErrCount,PartErr,NoCaption,NoEditable,
            NoEnabled,NoVisible,NoHideValue,NoShowMandatory,NoOptionCount,NoErrCount,NoErr,
            HostGetFilter,HostCurrentKeyGet,PartGetFilter,PartCurrentKeyGet)
    var
        Result: Text;
    begin
        ClearLastError();
        if TryProp67247(H, Prop, Result) then
            Observer.Observe(Name, Result)
        else
            Observer.ObserveError(Name);
    end;

    [Test]
    procedure CardNoRow_SingleOpenView()
    var
        H: TestPage "LT NRC Card No Row";
    begin
        Initialize();
        H.OpenView();
        Observer.Observe('open', Log.Take());
        Read67231('current', H, Act::Current);
        H.Close();
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Verify();
    end;

    [Test]
    procedure CardNoRow_OpenCloseOpen_NoClear()
    var
        H: TestPage "LT NRC Card No Row";
    begin
        Initialize();
        H.OpenView();
        H.Close();
        H.OpenView();
        Observer.Observe('log', Log.Take());
        Read67231('current', H, Act::Current);
        H.Close();
        Observer.Expect('log', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Verify();
    end;

    [Test]
    procedure CardNoRow_ThirdOpen()
    var
        H: TestPage "LT NRC Card No Row";
    begin
        Initialize();
        H.OpenView();
        H.Close();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', Log.Take());
        H.OpenView();
        Observer.Observe('open', Log.Take());
        Read67231('current', H, Act::Current);
        H.Close();
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Verify();
    end;

    [Test]
    procedure CardNoRow_EarlierOpenReadsPart()
    var
        H: TestPage "LT NRC Card No Row";
    begin
        Initialize();
        H.OpenView();
        Read67231('pre_current', H, Act::Current);
        H.Close();
        Observer.Observe('pre', Log.Take());
        H.OpenView();
        Observer.Observe('open', Log.Take());
        Read67231('current', H, Act::Current);
        H.Close();
        Observer.Expect('pre_current', 'R1');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Verify();
    end;

    [Test]
    procedure CardNoRow_EarlierOpenCalls()
    var
        H: TestPage "LT NRC Card No Row";
    begin
        Initialize();
        H.OpenView();
        Observer.Observe('pre', Log.Take());
        Step67231('pre_next', H, Act::Next, '');
        Step67231('pre_filter', H, Act::PartFilterNo, 'R2..R3');
        H.Close();
        Observer.Observe('pre_close', Log.Take());
        H.OpenView();
        Observer.Observe('open', Log.Take());
        Read67231('current', H, Act::Current);
        H.Close();
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('pre_next', 'Yes');
        Observer.Expect('pre_next_log', '');
        Observer.Expect('pre_next_cur', 'R2');
        Observer.Expect('pre_filter', 'ok');
        Observer.Expect('pre_filter_log', 'F:-=Yes;R:R2;N:1=1;R:R3;N:1=0;');
        Observer.Expect('pre_filter_cur', 'R2');
        Observer.Expect('pre_close', 'R:R2;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Verify();
    end;

    [Test]
    procedure CardNoRow_EarlierOpenEditThenView()
    var
        H: TestPage "LT NRC Card No Row";
    begin
        Initialize();
        H.OpenEdit();
        Observer.Observe('pre', Log.Take());
        Step67231('pre_view', H, Act::ViewAction, '');
        H.Close();
        Observer.Observe('pre_close', Log.Take());
        H.OpenView();
        Observer.Observe('open', Log.Take());
        Read67231('current', H, Act::Current);
        H.Close();
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('pre_view', 'ok');
        Observer.Expect('pre_view_log', 'F:==Yes;R:R1;');
        Observer.Expect('pre_view_cur', 'R1');
        Observer.Expect('pre_close', '');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Verify();
    end;

    [Test]
    procedure DocNoRow_SingleOpenView()
    var
        H: TestPage "LT NRC Doc No Row";
    begin
        Initialize();
        H.OpenView();
        Observer.Observe('open', Log.Take());
        Read67232('current', H, Act::Current);
        H.Close();
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Verify();
    end;

    [Test]
    procedure DocNoRow_OpenCloseOpen_NoClear()
    var
        H: TestPage "LT NRC Doc No Row";
    begin
        Initialize();
        H.OpenView();
        H.Close();
        H.OpenView();
        Observer.Observe('log', Log.Take());
        Read67232('current', H, Act::Current);
        H.Close();
        Observer.Expect('log', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Verify();
    end;

    [Test]
    procedure DocNoRow_ThirdOpen()
    var
        H: TestPage "LT NRC Doc No Row";
    begin
        Initialize();
        H.OpenView();
        H.Close();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', Log.Take());
        H.OpenView();
        Observer.Observe('open', Log.Take());
        Read67232('current', H, Act::Current);
        H.Close();
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Verify();
    end;

    [Test]
    procedure DocNoRow_EarlierOpenReadsPart()
    var
        H: TestPage "LT NRC Doc No Row";
    begin
        Initialize();
        H.OpenView();
        Read67232('pre_current', H, Act::Current);
        H.Close();
        Observer.Observe('pre', Log.Take());
        H.OpenView();
        Observer.Observe('open', Log.Take());
        Read67232('current', H, Act::Current);
        H.Close();
        Observer.Expect('pre_current', 'R1');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Verify();
    end;

    [Test]
    procedure DocNoRow_EarlierOpenCalls()
    var
        H: TestPage "LT NRC Doc No Row";
    begin
        Initialize();
        H.OpenView();
        Observer.Observe('pre', Log.Take());
        Step67232('pre_next', H, Act::Next, '');
        Step67232('pre_filter', H, Act::PartFilterNo, 'R2..R3');
        H.Close();
        Observer.Observe('pre_close', Log.Take());
        H.OpenView();
        Observer.Observe('open', Log.Take());
        Read67232('current', H, Act::Current);
        H.Close();
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('pre_next', 'Yes');
        Observer.Expect('pre_next_log', '');
        Observer.Expect('pre_next_cur', 'R2');
        Observer.Expect('pre_filter', 'ok');
        Observer.Expect('pre_filter_log', 'F:-=Yes;R:R2;N:1=1;R:R3;N:1=0;');
        Observer.Expect('pre_filter_cur', 'R2');
        Observer.Expect('pre_close', 'R:R2;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Verify();
    end;

    [Test]
    procedure DocNoRow_EarlierOpenEditThenView()
    var
        H: TestPage "LT NRC Doc No Row";
    begin
        Initialize();
        H.OpenEdit();
        Observer.Observe('pre', Log.Take());
        Step67232('pre_view', H, Act::ViewAction, '');
        H.Close();
        Observer.Observe('pre_close', Log.Take());
        H.OpenView();
        Observer.Observe('open', Log.Take());
        Read67232('current', H, Act::Current);
        H.Close();
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('pre_view', 'ok');
        Observer.Expect('pre_view_log', 'F:==Yes;R:R1;');
        Observer.Expect('pre_view_cur', 'R1');
        Observer.Expect('pre_close', '');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Verify();
    end;

    [Test]
    procedure ListPlusNoRow_SingleOpenView()
    var
        H: TestPage "LT NRC ListPlus No Row";
    begin
        Initialize();
        H.OpenView();
        Observer.Observe('open', Log.Take());
        Read67233('current', H, Act::Current);
        H.Close();
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Verify();
    end;

    [Test]
    procedure ListPlusNoRow_OpenCloseOpen_NoClear()
    var
        H: TestPage "LT NRC ListPlus No Row";
    begin
        Initialize();
        H.OpenView();
        H.Close();
        H.OpenView();
        Observer.Observe('log', Log.Take());
        Read67233('current', H, Act::Current);
        H.Close();
        Observer.Expect('log', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Verify();
    end;

    [Test]
    procedure ListPlusNoRow_ThirdOpen()
    var
        H: TestPage "LT NRC ListPlus No Row";
    begin
        Initialize();
        H.OpenView();
        H.Close();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', Log.Take());
        H.OpenView();
        Observer.Observe('open', Log.Take());
        Read67233('current', H, Act::Current);
        H.Close();
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Verify();
    end;

    [Test]
    procedure ListPlusNoRow_EarlierOpenReadsPart()
    var
        H: TestPage "LT NRC ListPlus No Row";
    begin
        Initialize();
        H.OpenView();
        Read67233('pre_current', H, Act::Current);
        H.Close();
        Observer.Observe('pre', Log.Take());
        H.OpenView();
        Observer.Observe('open', Log.Take());
        Read67233('current', H, Act::Current);
        H.Close();
        Observer.Expect('pre_current', 'R1');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Verify();
    end;

    [Test]
    procedure ListPlusNoRow_EarlierOpenCalls()
    var
        H: TestPage "LT NRC ListPlus No Row";
    begin
        Initialize();
        H.OpenView();
        Observer.Observe('pre', Log.Take());
        Step67233('pre_next', H, Act::Next, '');
        Step67233('pre_filter', H, Act::PartFilterNo, 'R2..R3');
        H.Close();
        Observer.Observe('pre_close', Log.Take());
        H.OpenView();
        Observer.Observe('open', Log.Take());
        Read67233('current', H, Act::Current);
        H.Close();
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('pre_next', 'Yes');
        Observer.Expect('pre_next_log', '');
        Observer.Expect('pre_next_cur', 'R2');
        Observer.Expect('pre_filter', 'ok');
        Observer.Expect('pre_filter_log', 'F:-=Yes;R:R2;N:1=1;R:R3;N:1=0;');
        Observer.Expect('pre_filter_cur', 'R2');
        Observer.Expect('pre_close', 'R:R2;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Verify();
    end;

    [Test]
    procedure ListPlusNoRow_EarlierOpenEditThenView()
    var
        H: TestPage "LT NRC ListPlus No Row";
    begin
        Initialize();
        H.OpenEdit();
        Observer.Observe('pre', Log.Take());
        Step67233('pre_view', H, Act::ViewAction, '');
        H.Close();
        Observer.Observe('pre_close', Log.Take());
        H.OpenView();
        Observer.Observe('open', Log.Take());
        Read67233('current', H, Act::Current);
        H.Close();
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('pre_view', 'ok');
        Observer.Expect('pre_view_log', 'F:==Yes;R:R1;');
        Observer.Expect('pre_view_cur', 'R1');
        Observer.Expect('pre_close', '');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Verify();
    end;

    [Test]
    procedure CardOpenNoRow_SingleOpenView()
    var
        H: TestPage "LT NRC Card Open No Row";
    begin
        Initialize();
        H.OpenView();
        Observer.Observe('open', Log.Take());
        Read67234('current', H, Act::Current);
        H.Close();
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Verify();
    end;

    [Test]
    procedure CardOpenNoRow_OpenCloseOpen_NoClear()
    var
        H: TestPage "LT NRC Card Open No Row";
    begin
        Initialize();
        H.OpenView();
        H.Close();
        H.OpenView();
        Observer.Observe('log', Log.Take());
        Read67234('current', H, Act::Current);
        H.Close();
        Observer.Expect('log', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Verify();
    end;

    [Test]
    procedure CardOpenNoRow_ThirdOpen()
    var
        H: TestPage "LT NRC Card Open No Row";
    begin
        Initialize();
        H.OpenView();
        H.Close();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', Log.Take());
        H.OpenView();
        Observer.Observe('open', Log.Take());
        Read67234('current', H, Act::Current);
        H.Close();
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Verify();
    end;

    [Test]
    procedure CardOpenNoRow_EarlierOpenReadsPart()
    var
        H: TestPage "LT NRC Card Open No Row";
    begin
        Initialize();
        H.OpenView();
        Read67234('pre_current', H, Act::Current);
        H.Close();
        Observer.Observe('pre', Log.Take());
        H.OpenView();
        Observer.Observe('open', Log.Take());
        Read67234('current', H, Act::Current);
        H.Close();
        Observer.Expect('pre_current', 'R1');
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Verify();
    end;

    [Test]
    procedure CardOpenNoRow_EarlierOpenCalls()
    var
        H: TestPage "LT NRC Card Open No Row";
    begin
        Initialize();
        H.OpenView();
        Observer.Observe('pre', Log.Take());
        Step67234('pre_next', H, Act::Next, '');
        Step67234('pre_filter', H, Act::PartFilterNo, 'R2..R3');
        H.Close();
        Observer.Observe('pre_close', Log.Take());
        H.OpenView();
        Observer.Observe('open', Log.Take());
        Read67234('current', H, Act::Current);
        H.Close();
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('pre_next', 'Yes');
        Observer.Expect('pre_next_log', '');
        Observer.Expect('pre_next_cur', 'R2');
        Observer.Expect('pre_filter', 'ok');
        Observer.Expect('pre_filter_log', 'F:-=Yes;R:R2;N:1=1;R:R3;N:1=0;');
        Observer.Expect('pre_filter_cur', 'R2');
        Observer.Expect('pre_close', 'R:R2;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Verify();
    end;

    [Test]
    procedure CardOpenNoRow_EarlierOpenEditThenView()
    var
        H: TestPage "LT NRC Card Open No Row";
    begin
        Initialize();
        H.OpenEdit();
        Observer.Observe('pre', Log.Take());
        Step67234('pre_view', H, Act::ViewAction, '');
        H.Close();
        Observer.Observe('pre_close', Log.Take());
        H.OpenView();
        Observer.Observe('open', Log.Take());
        Read67234('current', H, Act::Current);
        H.Close();
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('pre_view', 'ok');
        Observer.Expect('pre_view_log', 'F:==Yes;R:R1;');
        Observer.Expect('pre_view_cur', 'R1');
        Observer.Expect('pre_close', '');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Verify();
    end;

    [Test]
    procedure CardStored_SingleOpenView()
    var
        H: TestPage "LT NRC Card Stored";
    begin
        Initialize();
        InsertStoredRows();
        H.OpenView();
        Observer.Observe('open', Log.Take());
        Read67235('current', H, Act::Current);
        H.Close();
        Observer.Expect('open', 'F:=><=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Verify();
    end;

    [Test]
    procedure CardStored_OpenCloseOpen_NoClear()
    var
        H: TestPage "LT NRC Card Stored";
    begin
        Initialize();
        InsertStoredRows();
        H.OpenView();
        H.Close();
        H.OpenView();
        Observer.Observe('log', Log.Take());
        Read67235('current', H, Act::Current);
        H.Close();
        Observer.Expect('log', 'F:=><=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=><=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Verify();
    end;

    [Test]
    procedure CardStored_ThirdOpen()
    var
        H: TestPage "LT NRC Card Stored";
    begin
        Initialize();
        InsertStoredRows();
        H.OpenView();
        H.Close();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', Log.Take());
        H.OpenView();
        Observer.Observe('open', Log.Take());
        Read67235('current', H, Act::Current);
        H.Close();
        Observer.Expect('pre', 'F:=><=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=><=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=><=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Verify();
    end;

    [Test]
    procedure CardStored_EarlierOpenReadsPart()
    var
        H: TestPage "LT NRC Card Stored";
    begin
        Initialize();
        InsertStoredRows();
        H.OpenView();
        Read67235('pre_current', H, Act::Current);
        H.Close();
        Observer.Observe('pre', Log.Take());
        H.OpenView();
        Observer.Observe('open', Log.Take());
        Read67235('current', H, Act::Current);
        H.Close();
        Observer.Expect('pre_current', 'R1');
        Observer.Expect('pre', 'F:=><=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=><=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Verify();
    end;

    [Test]
    procedure CardStored_EarlierOpenCalls()
    var
        H: TestPage "LT NRC Card Stored";
    begin
        Initialize();
        InsertStoredRows();
        H.OpenView();
        Observer.Observe('pre', Log.Take());
        Step67235('pre_next', H, Act::Next, '');
        Step67235('pre_filter', H, Act::PartFilterNo, 'R2..R3');
        H.Close();
        Observer.Observe('pre_close', Log.Take());
        H.OpenView();
        Observer.Observe('open', Log.Take());
        Read67235('current', H, Act::Current);
        H.Close();
        Observer.Expect('pre', 'F:=><=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('pre_next', 'Yes');
        Observer.Expect('pre_next_log', '');
        Observer.Expect('pre_next_cur', 'R2');
        Observer.Expect('pre_filter', 'ok');
        Observer.Expect('pre_filter_log', 'F:-=Yes;R:R2;N:1=1;R:R3;N:1=0;');
        Observer.Expect('pre_filter_cur', 'R2');
        Observer.Expect('pre_close', 'R:R2;');
        Observer.Expect('open', 'F:=><=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Verify();
    end;

    [Test]
    procedure CardStored_EarlierOpenEditThenView()
    var
        H: TestPage "LT NRC Card Stored";
    begin
        Initialize();
        InsertStoredRows();
        H.OpenEdit();
        Observer.Observe('pre', Log.Take());
        Step67235('pre_view', H, Act::ViewAction, '');
        H.Close();
        Observer.Observe('pre_close', Log.Take());
        H.OpenView();
        Observer.Observe('open', Log.Take());
        Read67235('current', H, Act::Current);
        H.Close();
        Observer.Expect('pre', 'F:=><=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('pre_view', 'ok');
        Observer.Expect('pre_view_log', 'F:==Yes;R:R1;');
        Observer.Expect('pre_view_cur', 'R1');
        Observer.Expect('pre_close', '');
        Observer.Expect('open', 'F:=><=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Verify();
    end;

    [Test]
    procedure CardNoRow_FirstOpenOneRowMode()
    var
        H: TestPage "LT NRC Card No Row";
    begin
        Initialize();
        Log.SetOneRow(true);
        H.OpenView();
        H.Close();
        Observer.Observe('pre', Log.Take());
        Log.SetOneRow(false);
        H.OpenView();
        Observer.Observe('open', Log.Take());
        Read67231('current', H, Act::Current);
        H.Close();
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=0;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Verify();
    end;

    [Test]
    procedure CardNoRow_ThenHostFilterH()
    var
        H: TestPage "LT NRC Card No Row";
    begin
        Initialize();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', Log.Take());
        H.OpenView();
        Observer.Observe('open', Log.Take());
        Read67231('current', H, Act::Current);
        Step67231('host_no', H, Act::HostNo, '');
        Step67231('call', H, Act::HostFilterNo, 'H');
        Step67231('host_no_after', H, Act::HostNo, '');
        Step67231('first', H, Act::First, '');
        H.Close();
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
        Observer.Verify();
    end;

    [Test]
    procedure CardNoRow_ThenHostFilterName()
    var
        H: TestPage "LT NRC Card No Row";
    begin
        Initialize();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', Log.Take());
        H.OpenView();
        Observer.Observe('open', Log.Take());
        Read67231('current', H, Act::Current);
        Step67231('call', H, Act::HostFilterName, 'bravo');
        Step67231('host_no_after', H, Act::HostNo, '');
        Step67231('first', H, Act::First, '');
        H.Close();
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
        Observer.Verify();
    end;

    [Test]
    procedure CardNoRow_ThenHostFilterXThenCleared()
    var
        H: TestPage "LT NRC Card No Row";
    begin
        Initialize();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', Log.Take());
        H.OpenView();
        Observer.Observe('open', Log.Take());
        Read67231('current', H, Act::Current);
        Step67231('call', H, Act::HostFilterNo, 'X');
        Step67231('call2', H, Act::HostFilterNo, '');
        Step67231('first', H, Act::First, '');
        H.Close();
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
        Observer.Verify();
    end;

    [Test]
    procedure CardNoRow_ThenPartFilterR1OrR2()
    var
        H: TestPage "LT NRC Card No Row";
    begin
        Initialize();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', Log.Take());
        H.OpenView();
        Observer.Observe('open', Log.Take());
        Read67231('current', H, Act::Current);
        Step67231('call', H, Act::PartFilterNo, 'R1|R2');
        Step67231('first', H, Act::First, '');
        H.Close();
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('call', 'ok');
        Observer.Expect('call_log', 'F:-=Yes;R:R1;N:1=1;R:R2;N:1=0;');
        Observer.Expect('call_cur', 'R1');
        Observer.Expect('first', 'Yes');
        Observer.Expect('first_log', '');
        Observer.Expect('first_cur', 'R1');
        Observer.Verify();
    end;

    [Test]
    procedure CardNoRow_ThenPartFilterNotR1()
    var
        H: TestPage "LT NRC Card No Row";
    begin
        Initialize();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', Log.Take());
        H.OpenView();
        Observer.Observe('open', Log.Take());
        Read67231('current', H, Act::Current);
        Step67231('call', H, Act::PartFilterNo, '<>R1');
        Step67231('first', H, Act::First, '');
        H.Close();
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('call', 'ok');
        Observer.Expect('call_log', 'F:-=Yes;R:R2;N:1=1;R:R3;N:1=0;');
        Observer.Expect('call_cur', 'R2');
        Observer.Expect('first', 'Yes');
        Observer.Expect('first_log', '');
        Observer.Expect('first_cur', 'R2');
        Observer.Verify();
    end;

    [Test]
    procedure CardNoRow_ThenPartFilterR2Only()
    var
        H: TestPage "LT NRC Card No Row";
    begin
        Initialize();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', Log.Take());
        H.OpenView();
        Observer.Observe('open', Log.Take());
        Read67231('current', H, Act::Current);
        Step67231('call', H, Act::PartFilterNo, 'R2');
        Step67231('first', H, Act::First, '');
        H.Close();
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('call', 'ok');
        Observer.Expect('call_log', 'F:-=Yes;R:R2;N:1=0;');
        Observer.Expect('call_cur', 'R2');
        Observer.Expect('first', 'Yes');
        Observer.Expect('first_log', '');
        Observer.Expect('first_cur', 'R2');
        Observer.Verify();
    end;

    [Test]
    procedure CardNoRow_ThenPartFilterAfterR1()
    var
        H: TestPage "LT NRC Card No Row";
    begin
        Initialize();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', Log.Take());
        H.OpenView();
        Observer.Observe('open', Log.Take());
        Read67231('current', H, Act::Current);
        Step67231('call', H, Act::PartFilterNo, '>R1');
        Step67231('first', H, Act::First, '');
        H.Close();
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('call', 'ok');
        Observer.Expect('call_log', 'F:-=Yes;R:R2;N:1=1;R:R3;N:1=0;');
        Observer.Expect('call_cur', 'R2');
        Observer.Expect('first', 'Yes');
        Observer.Expect('first_log', '');
        Observer.Expect('first_cur', 'R2');
        Observer.Verify();
    end;

    [Test]
    procedure CardNoRow_ThenPartFilterR2OrR3()
    var
        H: TestPage "LT NRC Card No Row";
    begin
        Initialize();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', Log.Take());
        H.OpenView();
        Observer.Observe('open', Log.Take());
        Read67231('current', H, Act::Current);
        Step67231('call', H, Act::PartFilterNo, 'R2|R3');
        Step67231('first', H, Act::First, '');
        H.Close();
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('call', 'ok');
        Observer.Expect('call_log', 'F:-=Yes;R:R2;N:1=1;R:R3;N:1=0;');
        Observer.Expect('call_cur', 'R2');
        Observer.Expect('first', 'Yes');
        Observer.Expect('first_log', '');
        Observer.Expect('first_cur', 'R2');
        Observer.Verify();
    end;

    [Test]
    procedure CardNoRow_ThenPartFilterR2Open()
    var
        H: TestPage "LT NRC Card No Row";
    begin
        Initialize();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', Log.Take());
        H.OpenView();
        Observer.Observe('open', Log.Take());
        Read67231('current', H, Act::Current);
        Step67231('call', H, Act::PartFilterNo, 'R2..');
        Step67231('first', H, Act::First, '');
        H.Close();
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('call', 'ok');
        Observer.Expect('call_log', 'F:-=Yes;R:R2;N:1=1;R:R3;N:1=0;');
        Observer.Expect('call_cur', 'R2');
        Observer.Expect('first', 'Yes');
        Observer.Expect('first_log', '');
        Observer.Expect('first_cur', 'R2');
        Observer.Verify();
    end;

    [Test]
    procedure CardNoRow_ThenPartFilterCleared()
    var
        H: TestPage "LT NRC Card No Row";
    begin
        Initialize();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', Log.Take());
        H.OpenView();
        Observer.Observe('open', Log.Take());
        Read67231('current', H, Act::Current);
        Step67231('call', H, Act::PartFilterNo, 'R2..R3');
        Step67231('call2', H, Act::PartFilterNo, '');
        Step67231('first', H, Act::First, '');
        H.Close();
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
        Observer.Verify();
    end;

    [Test]
    procedure CardNoRow_ThenSetCurrentKeyThenLast()
    var
        H: TestPage "LT NRC Card No Row";
    begin
        Initialize();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', Log.Take());
        H.OpenView();
        Observer.Observe('open', Log.Take());
        Read67231('current', H, Act::Current);
        Step67231('call', H, Act::PartCurrentKey, '');
        Step67231('last', H, Act::Last, '');
        H.Close();
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('call', 'ok');
        Observer.Expect('call_log', 'F:-=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;');
        Observer.Expect('call_cur', 'R1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('last_log', '');
        Observer.Expect('last_cur', 'R3');
        Observer.Verify();
    end;

    [Test]
    procedure CardNoRow_ThenDescendingThenLast()
    var
        H: TestPage "LT NRC Card No Row";
    begin
        Initialize();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', Log.Take());
        H.OpenView();
        Observer.Observe('open', Log.Take());
        Read67231('current', H, Act::Current);
        Step67231('call', H, Act::PartDescending, '');
        Step67231('last', H, Act::Last, '');
        H.Close();
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('call', 'ok');
        Observer.Expect('call_log', 'F:-=Yes;R:R3;N:1=1;R:R2;N:1=1;R:R1;N:1=0;');
        Observer.Expect('call_cur', 'R3');
        Observer.Expect('last', 'Yes');
        Observer.Expect('last_log', '');
        Observer.Expect('last_cur', 'R1');
        Observer.Verify();
    end;

    [Test]
    procedure CardNoRow_ThenNext()
    var
        H: TestPage "LT NRC Card No Row";
    begin
        Initialize();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', Log.Take());
        H.OpenView();
        Observer.Observe('open', Log.Take());
        Read67231('current', H, Act::Current);
        Step67231('next', H, Act::Next, '');
        H.Close();
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('next', 'Yes');
        Observer.Expect('next_log', '');
        Observer.Expect('next_cur', 'R2');
        Observer.Verify();
    end;

    [Test]
    procedure CardNoRow_ThenPrevious()
    var
        H: TestPage "LT NRC Card No Row";
    begin
        Initialize();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', Log.Take());
        H.OpenView();
        Observer.Observe('open', Log.Take());
        Read67231('current', H, Act::Current);
        Step67231('previous', H, Act::Previous, '');
        H.Close();
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('previous', 'No');
        Observer.Expect('previous_log', '');
        Observer.Expect('previous_cur', 'R1');
        Observer.Verify();
    end;

    [Test]
    procedure CardNoRow_ThenCallSequence()
    var
        H: TestPage "LT NRC Card No Row";
    begin
        Initialize();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', Log.Take());
        H.OpenView();
        Observer.Observe('open', Log.Take());
        Read67231('current', H, Act::Current);
        Step67231('first', H, Act::First, '');
        Step67231('next', H, Act::Next, '');
        Step67231('last', H, Act::Last, '');
        Step67231('previous', H, Act::Previous, '');
        Step67231('gotokey', H, Act::GoToKey, 'R2');
        Step67231('filter', H, Act::PartFilterNo, 'R2..R3');
        Step67231('first2', H, Act::First, '');
        H.Close();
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
        Observer.Verify();
    end;

    [Test]
    procedure DocNoRow_ThenCallSequence()
    var
        H: TestPage "LT NRC Doc No Row";
    begin
        Initialize();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', Log.Take());
        H.OpenView();
        Observer.Observe('open', Log.Take());
        Read67232('current', H, Act::Current);
        Step67232('first', H, Act::First, '');
        Step67232('next', H, Act::Next, '');
        Step67232('last', H, Act::Last, '');
        Step67232('previous', H, Act::Previous, '');
        Step67232('gotokey', H, Act::GoToKey, 'R2');
        Step67232('filter', H, Act::PartFilterNo, 'R2..R3');
        Step67232('first2', H, Act::First, '');
        H.Close();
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
        Observer.Verify();
    end;

    [Test]
    procedure ListPlusNoRow_ThenCallSequence()
    var
        H: TestPage "LT NRC ListPlus No Row";
    begin
        Initialize();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', Log.Take());
        H.OpenView();
        Observer.Observe('open', Log.Take());
        Read67233('current', H, Act::Current);
        Step67233('first', H, Act::First, '');
        Step67233('next', H, Act::Next, '');
        Step67233('last', H, Act::Last, '');
        Step67233('previous', H, Act::Previous, '');
        Step67233('gotokey', H, Act::GoToKey, 'R2');
        Step67233('filter', H, Act::PartFilterNo, 'R2..R3');
        Step67233('first2', H, Act::First, '');
        H.Close();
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
        Observer.Verify();
    end;

    [Test]
    procedure CardOpenNoRow_ThenCallSequence()
    var
        H: TestPage "LT NRC Card Open No Row";
    begin
        Initialize();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', Log.Take());
        H.OpenView();
        Observer.Observe('open', Log.Take());
        Read67234('current', H, Act::Current);
        Step67234('first', H, Act::First, '');
        Step67234('next', H, Act::Next, '');
        Step67234('last', H, Act::Last, '');
        Step67234('previous', H, Act::Previous, '');
        Step67234('gotokey', H, Act::GoToKey, 'R2');
        Step67234('filter', H, Act::PartFilterNo, 'R2..R3');
        Step67234('first2', H, Act::First, '');
        H.Close();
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
        Observer.Verify();
    end;

    [Test]
    procedure CardStored_ThenCallSequence()
    var
        H: TestPage "LT NRC Card Stored";
    begin
        Initialize();
        InsertStoredRows();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', Log.Take());
        H.OpenView();
        Observer.Observe('open', Log.Take());
        Read67235('current', H, Act::Current);
        Step67235('first', H, Act::First, '');
        Step67235('next', H, Act::Next, '');
        Step67235('last', H, Act::Last, '');
        Step67235('previous', H, Act::Previous, '');
        Step67235('gotokey', H, Act::GoToKey, 'R2');
        Step67235('filter', H, Act::PartFilterNo, 'R2..R3');
        Step67235('first2', H, Act::First, '');
        H.Close();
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
        Observer.Verify();
    end;

    [Test]
    procedure CardStored_ThenInsertAfter()
    var
        H: TestPage "LT NRC Card Stored";
    begin
        Initialize();
        InsertStoredRows();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', Log.Take());
        H.OpenView();
        Observer.Observe('open', Log.Take());
        Read67235('current', H, Act::Current);
        InsertRow('R4', 'delta');
        Observer.Observe('write_log', Log.Take());
        Step67235('read', H, Act::Current, '');
        Step67235('last', H, Act::Last, '');
        H.Close();
        Observer.Expect('pre', 'F:=><=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=><=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('write_log', '');
        Observer.Expect('read', 'R1');
        Observer.Expect('read_log', '');
        Observer.Expect('read_cur', 'R1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('last_log', '');
        Observer.Expect('last_cur', 'R3');
        Observer.Verify();
    end;

    [Test]
    procedure CardStored_ThenInsertBefore()
    var
        H: TestPage "LT NRC Card Stored";
    begin
        Initialize();
        InsertStoredRows();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', Log.Take());
        H.OpenView();
        Observer.Observe('open', Log.Take());
        Read67235('current', H, Act::Current);
        InsertRow('R0', 'zero');
        Observer.Observe('write_log', Log.Take());
        Step67235('read', H, Act::Current, '');
        Step67235('first', H, Act::First, '');
        H.Close();
        Observer.Expect('pre', 'F:=><=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=><=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('write_log', '');
        Observer.Expect('read', 'R1');
        Observer.Expect('read_log', '');
        Observer.Expect('read_cur', 'R1');
        Observer.Expect('first', 'Yes');
        Observer.Expect('first_log', '');
        Observer.Expect('first_cur', 'R1');
        Observer.Verify();
    end;

    [Test]
    procedure CardStored_ThenModifyCurrent()
    var
        H: TestPage "LT NRC Card Stored";
    begin
        Initialize();
        InsertStoredRows();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', Log.Take());
        H.OpenView();
        Observer.Observe('open', Log.Take());
        Read67235('current', H, Act::Current);
        Read67235('name_before', H, Act::PartName);
        RenameRow('R1', 'alpha2');
        Observer.Observe('write_log', Log.Take());
        Step67235('name', H, Act::PartName, '');
        Step67235('first', H, Act::First, '');
        Step67235('name_after_first', H, Act::PartName, '');
        H.Close();
        Observer.Expect('pre', 'F:=><=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=><=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('name_before', 'alpha');
        Observer.Expect('write_log', '');
        Observer.Expect('name', 'alpha');
        Observer.Expect('name_log', '');
        Observer.Expect('name_cur', 'R1');
        Observer.Expect('first', 'Yes');
        Observer.Expect('first_log', '');
        Observer.Expect('first_cur', 'R1');
        Observer.Expect('name_after_first', 'alpha');
        Observer.Expect('name_after_first_log', '');
        Observer.Expect('name_after_first_cur', 'R1');
        Observer.Verify();
    end;

    [Test]
    procedure CardNoRow_ThenProperties()
    var
        H: TestPage "LT NRC Card No Row";
    begin
        Initialize();
        H.OpenView();
        H.Close();
        Observer.Observe('pre', Log.Take());
        H.OpenView();
        Observer.Observe('open', Log.Take());
        Read67231('current', H, Act::Current);
        ReadProp67231('HostCaption', H, Prop::HostCaption);
        ReadProp67231('HostEditable', H, Prop::HostEditable);
        ReadProp67231('HostErrCount', H, Prop::HostErrCount);
        ReadProp67231('HostErr', H, Prop::HostErr);
        ReadProp67231('HostNoCaption', H, Prop::HostNoCaption);
        ReadProp67231('HostNoEditable', H, Prop::HostNoEditable);
        ReadProp67231('HostNoEnabled', H, Prop::HostNoEnabled);
        ReadProp67231('HostNoVisible', H, Prop::HostNoVisible);
        ReadProp67231('HostNoHideValue', H, Prop::HostNoHideValue);
        ReadProp67231('HostNoShowMandatory', H, Prop::HostNoShowMandatory);
        ReadProp67231('HostNoOptionCount', H, Prop::HostNoOptionCount);
        ReadProp67231('HostNoErrCount', H, Prop::HostNoErrCount);
        ReadProp67231('HostNoErr', H, Prop::HostNoErr);
        ReadProp67231('PartCaption', H, Prop::PartCaption);
        ReadProp67231('PartEditable', H, Prop::PartEditable);
        ReadProp67231('PartEnabled', H, Prop::PartEnabled);
        ReadProp67231('PartVisible', H, Prop::PartVisible);
        ReadProp67231('PartErrCount', H, Prop::PartErrCount);
        ReadProp67231('PartErr', H, Prop::PartErr);
        ReadProp67231('NoCaption', H, Prop::NoCaption);
        ReadProp67231('NoEditable', H, Prop::NoEditable);
        ReadProp67231('NoEnabled', H, Prop::NoEnabled);
        ReadProp67231('NoVisible', H, Prop::NoVisible);
        ReadProp67231('NoHideValue', H, Prop::NoHideValue);
        ReadProp67231('NoShowMandatory', H, Prop::NoShowMandatory);
        ReadProp67231('NoOptionCount', H, Prop::NoOptionCount);
        ReadProp67231('NoErrCount', H, Prop::NoErrCount);
        ReadProp67231('NoErr', H, Prop::NoErr);
        ReadProp67231('HostGetFilter', H, Prop::HostGetFilter);
        ReadProp67231('HostCurrentKeyGet', H, Prop::HostCurrentKeyGet);
        ReadProp67231('PartGetFilter', H, Prop::PartGetFilter);
        ReadProp67231('PartCurrentKeyGet', H, Prop::PartCurrentKeyGet);
        Observer.Observe('props_log', Log.Take());
        H.Close();
        Observer.Expect('pre', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('HostCaption', 'LT NRC Card No Row');
        Observer.Expect('HostEditable', 'No');
        Observer.Expect('HostErrCount', '0');
        Observer.Expect('HostErr', '');
        Observer.Expect('HostNoCaption', 'No.');
        Observer.Expect('HostNoEditable', 'No');
        Observer.Expect('HostNoEnabled', 'Yes');
        Observer.Expect('HostNoVisible', 'Yes');
        Observer.Expect('HostNoHideValue', 'No');
        Observer.Expect('HostNoShowMandatory', 'No');
        Observer.Expect('HostNoOptionCount', '0');
        Observer.Expect('HostNoErrCount', '0');
        Observer.Expect('HostNoErr', '');
        Observer.Expect('PartCaption', 'LT NRC Part');
        Observer.Expect('PartEditable', 'No');
        Observer.Expect('PartEnabled', 'Yes');
        Observer.Expect('PartVisible', 'Yes');
        Observer.Expect('PartErrCount', '0');
        Observer.Expect('PartErr', '');
        Observer.Expect('NoCaption', 'No.');
        Observer.Expect('NoEditable', 'No');
        Observer.Expect('NoEnabled', 'Yes');
        Observer.Expect('NoVisible', 'Yes');
        Observer.Expect('NoHideValue', 'No');
        Observer.Expect('NoShowMandatory', 'No');
        Observer.Expect('NoOptionCount', '0');
        Observer.Expect('NoErrCount', '0');
        Observer.Expect('NoErr', '');
        Observer.Expect('HostGetFilter', '');
        Observer.Expect('HostCurrentKeyGet', 'No.');
        Observer.Expect('PartGetFilter', '');
        Observer.Expect('PartCurrentKeyGet', 'No.');
        Observer.Expect('props_log', '');
        Observer.Verify();
    end;

    [Test]
    procedure FirstOpen_CardNoRow_ThenCallSequence()
    var
        H: TestPage "LT NRC CH CardNoRow";
    begin
        Initialize();
        H.OpenView();
        Observer.Observe('open', Log.Take());
        Read67237('current', H, Act::Current);
        Step67237('first', H, Act::First, '');
        Step67237('next', H, Act::Next, '');
        Step67237('last', H, Act::Last, '');
        Step67237('previous', H, Act::Previous, '');
        Step67237('gotokey', H, Act::GoToKey, 'R2');
        Step67237('filter', H, Act::PartFilterNo, 'R2..R3');
        Step67237('first2', H, Act::First, '');
        H.Close();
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
        Observer.Verify();
    end;

    [Test]
    procedure FirstOpen_DocNoRow_ThenCallSequence()
    var
        H: TestPage "LT NRC CH DocNoRow";
    begin
        Initialize();
        H.OpenView();
        Observer.Observe('open', Log.Take());
        Read67239('current', H, Act::Current);
        Step67239('first', H, Act::First, '');
        Step67239('next', H, Act::Next, '');
        Step67239('last', H, Act::Last, '');
        Step67239('previous', H, Act::Previous, '');
        Step67239('gotokey', H, Act::GoToKey, 'R2');
        Step67239('filter', H, Act::PartFilterNo, 'R2..R3');
        Step67239('first2', H, Act::First, '');
        H.Close();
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
        Observer.Verify();
    end;

    [Test]
    procedure FirstOpen_ListPlusNoRow_ThenCallSequence()
    var
        H: TestPage "LT NRC CH ListPlusNoRow";
    begin
        Initialize();
        H.OpenView();
        Observer.Observe('open', Log.Take());
        Read67241('current', H, Act::Current);
        Step67241('first', H, Act::First, '');
        Step67241('next', H, Act::Next, '');
        Step67241('last', H, Act::Last, '');
        Step67241('previous', H, Act::Previous, '');
        Step67241('gotokey', H, Act::GoToKey, 'R2');
        Step67241('filter', H, Act::PartFilterNo, 'R2..R3');
        Step67241('first2', H, Act::First, '');
        H.Close();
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
        Observer.Verify();
    end;

    [Test]
    procedure FirstOpen_CardOpenNoRow_ThenCallSequence()
    var
        H: TestPage "LT NRC CH CardOpenNoRow";
    begin
        Initialize();
        H.OpenView();
        Observer.Observe('open', Log.Take());
        Read67243('current', H, Act::Current);
        Step67243('first', H, Act::First, '');
        Step67243('next', H, Act::Next, '');
        Step67243('last', H, Act::Last, '');
        Step67243('previous', H, Act::Previous, '');
        Step67243('gotokey', H, Act::GoToKey, 'R2');
        Step67243('filter', H, Act::PartFilterNo, 'R2..R3');
        Step67243('first2', H, Act::First, '');
        H.Close();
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
        Observer.Verify();
    end;

    [Test]
    procedure FirstOpen_CardStored_ThenCallSequence()
    var
        H: TestPage "LT NRC CH CardStored";
    begin
        Initialize();
        InsertStoredRows();
        H.OpenView();
        Observer.Observe('open', Log.Take());
        Read67245('current', H, Act::Current);
        Step67245('first', H, Act::First, '');
        Step67245('next', H, Act::Next, '');
        Step67245('last', H, Act::Last, '');
        Step67245('previous', H, Act::Previous, '');
        Step67245('gotokey', H, Act::GoToKey, 'R2');
        Step67245('filter', H, Act::PartFilterNo, 'R2..R3');
        Step67245('first2', H, Act::First, '');
        H.Close();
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
        Observer.Verify();
    end;

    [Test]
    procedure FirstOpen_CardNoRow_ThenProperties()
    var
        H: TestPage "LT NRC CH CardNoRowProps";
    begin
        Initialize();
        H.OpenView();
        Observer.Observe('open', Log.Take());
        Read67247('current', H, Act::Current);
        ReadProp67247('HostCaption', H, Prop::HostCaption);
        ReadProp67247('HostEditable', H, Prop::HostEditable);
        ReadProp67247('HostErrCount', H, Prop::HostErrCount);
        ReadProp67247('HostErr', H, Prop::HostErr);
        ReadProp67247('HostNoCaption', H, Prop::HostNoCaption);
        ReadProp67247('HostNoEditable', H, Prop::HostNoEditable);
        ReadProp67247('HostNoEnabled', H, Prop::HostNoEnabled);
        ReadProp67247('HostNoVisible', H, Prop::HostNoVisible);
        ReadProp67247('HostNoHideValue', H, Prop::HostNoHideValue);
        ReadProp67247('HostNoShowMandatory', H, Prop::HostNoShowMandatory);
        ReadProp67247('HostNoOptionCount', H, Prop::HostNoOptionCount);
        ReadProp67247('HostNoErrCount', H, Prop::HostNoErrCount);
        ReadProp67247('HostNoErr', H, Prop::HostNoErr);
        ReadProp67247('PartCaption', H, Prop::PartCaption);
        ReadProp67247('PartEditable', H, Prop::PartEditable);
        ReadProp67247('PartEnabled', H, Prop::PartEnabled);
        ReadProp67247('PartVisible', H, Prop::PartVisible);
        ReadProp67247('PartErrCount', H, Prop::PartErrCount);
        ReadProp67247('PartErr', H, Prop::PartErr);
        ReadProp67247('NoCaption', H, Prop::NoCaption);
        ReadProp67247('NoEditable', H, Prop::NoEditable);
        ReadProp67247('NoEnabled', H, Prop::NoEnabled);
        ReadProp67247('NoVisible', H, Prop::NoVisible);
        ReadProp67247('NoHideValue', H, Prop::NoHideValue);
        ReadProp67247('NoShowMandatory', H, Prop::NoShowMandatory);
        ReadProp67247('NoOptionCount', H, Prop::NoOptionCount);
        ReadProp67247('NoErrCount', H, Prop::NoErrCount);
        ReadProp67247('NoErr', H, Prop::NoErr);
        ReadProp67247('HostGetFilter', H, Prop::HostGetFilter);
        ReadProp67247('HostCurrentKeyGet', H, Prop::HostCurrentKeyGet);
        ReadProp67247('PartGetFilter', H, Prop::PartGetFilter);
        ReadProp67247('PartCurrentKeyGet', H, Prop::PartCurrentKeyGet);
        Observer.Observe('props_log', Log.Take());
        H.Close();
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('HostCaption', 'LT NRC CH CardNoRowProps');
        Observer.Expect('HostEditable', 'No');
        Observer.Expect('HostErrCount', '0');
        Observer.Expect('HostErr', '');
        Observer.Expect('HostNoCaption', 'No.');
        Observer.Expect('HostNoEditable', 'No');
        Observer.Expect('HostNoEnabled', 'Yes');
        Observer.Expect('HostNoVisible', 'Yes');
        Observer.Expect('HostNoHideValue', 'No');
        Observer.Expect('HostNoShowMandatory', 'No');
        Observer.Expect('HostNoOptionCount', '0');
        Observer.Expect('HostNoErrCount', '0');
        Observer.Expect('HostNoErr', '');
        Observer.Expect('PartCaption', 'LT NRC CP CardNoRowProps');
        Observer.Expect('PartEditable', 'No');
        Observer.Expect('PartEnabled', 'Yes');
        Observer.Expect('PartVisible', 'Yes');
        Observer.Expect('PartErrCount', '0');
        Observer.Expect('PartErr', '');
        Observer.Expect('NoCaption', 'No.');
        Observer.Expect('NoEditable', 'No');
        Observer.Expect('NoEnabled', 'Yes');
        Observer.Expect('NoVisible', 'Yes');
        Observer.Expect('NoHideValue', 'No');
        Observer.Expect('NoShowMandatory', 'No');
        Observer.Expect('NoOptionCount', '0');
        Observer.Expect('NoErrCount', '0');
        Observer.Expect('NoErr', '');
        Observer.Expect('HostGetFilter', '');
        Observer.Expect('HostCurrentKeyGet', 'No.');
        Observer.Expect('PartGetFilter', '');
        Observer.Expect('PartCurrentKeyGet', 'No.');
        Observer.Expect('props_log', '');
        Observer.Verify();
    end;
}
