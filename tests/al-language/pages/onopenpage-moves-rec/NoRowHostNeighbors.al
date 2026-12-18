// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testpage/testpage-openview-method
// Scope: in-scope
// Fixtures used: Probe Observer (69160); own objects table 68787, codeunit 68788 (log), pages 68789 - 68798, test codeunit 68799 (writer NRH)
// local object: the parts' own OnOpenPage, OnFindRecord, OnNextRecord, OnAfterGetRecord and OnNewRecord are under test; the log must be a
//   SingleInstance codeunit of its own
// Probe: al-runner issue 10655: the neighbors of OpenFirstRowWhich.al HostNoRow_OpenView_PartFirstRow, a host
//   page that shows no row, opened with OpenView, whose part is unlinked.
// Facts: a ListPart over a temporary table (68789, the same as "LT OFR Part" in mode FirstRow): its OnOpenPage inserts R1, R2, R3 and calls
//   Rec.FindFirst(); OnFindRecord logs F:<Which>=<found> and returns Rec.Find(Which); OnNextRecord logs N:<steps>=<moved> and returns
//   Rec.Next(Steps); OnAfterGetRecord logs R:<No.>. A ListPart over the normal table (68793), with no OnOpenPage, the same three triggers
//   and an OnNewRecord that logs W. Each host is over a temporary table and has the part unlinked; a host "with a row" inserts H in its
//   OnOpenPage, a host "with no row" inserts nothing.
//   (1) The temporary part on a Document host and on a ListPlus host with no row and no trigger. (2) The normal-table part, with R1, R2, R3
//   inserted by the test and with no row, on a Card host with no row and no trigger. (3) The temporary part on a Card host with no row
//   whose only trigger is an empty OnOpenPage. (4) After the open of the temporary part on a Card host with no row and no trigger, the
//   test calls the part's Filter.SetFilter("No.", 'R2..R3'), First, Next or Last. Controls: the temporary part on a Card host with no row
//   and no trigger (as HostNoRow_OpenView_PartFirstRow); the same parts on hosts with a row (Document, ListPlus, Card); the calls of (4)
//   on the Document host with a row.
//   Every cell opens and closes its host once first, so the measured open is not the first one of the page in the session.
//   A cell observes 'open' (the log of the open), 'current' (the part's No. after the open) and, in (4), 'call' (what the call
//   returned), 'call_log' (the log of the call) and 'after' (the part's No. after the call).
// Result (27.5, 28.5, 29.0 alike): a host that shows no row does not stop its unlinked part from reading. The self-filled
//   temporary part reads as on a host with a row on every host: Document, ListPlus and Card with no row, and a Card with no row and an
//   empty OnOpenPage, each F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0; with R1 shown. The part over the normal table reads its
//   rows from '=><' on the Card host with no row as on the one with a row (R1 shown); with no rows it asks '=><', finds nothing and
//   then runs OnNewRecord (F:=><=No;W;), showing no row. After the open on the Card host with no row, the part answers the test's
//   calls as on the Document host with a row: Filter.SetFilter reads the new view from '-' with no step back
//   (F:-=Yes;R:R2;N:1=1;R:R3;N:1=0;) and shows R2; First, Next and Last answer Yes with no read and show R1, R2 and R3.
// BC versions: 27, 28, 29

table 68787 "LT NRH Row"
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

codeunit 68788 "LT NRH Log"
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

    procedure InsertRows(var Row: Record "LT NRH Row")
    begin
        Insert(Row, 'R1', 'alpha');
        Insert(Row, 'R2', 'bravo');
        Insert(Row, 'R3', 'charlie');
    end;

    local procedure Insert(var Row: Record "LT NRH Row"; No: Code[10]; RowName: Text[30])
    begin
        Row.Init();
        Row."No." := No;
        Row.Name := RowName;
        Row.Insert();
    end;

    procedure Find(var Row: Record "LT NRH Row"; Which: Text) Found: Boolean
    begin
        Found := Row.Find(Which);
        Add('F:' + Which + '=' + Format(Found));
    end;

    procedure Next(var Row: Record "LT NRH Row"; Steps: Integer) Moved: Integer
    begin
        Moved := Row.Next(Steps);
        Add('N:' + Format(Steps) + '=' + Format(Moved));
    end;
}

// The part over a temporary table that fills itself in its OnOpenPage (as "LT OFR Part" in mode FirstRow).
page 68789 "LT NRH Part"
{
    PageType = ListPart;
    SourceTable = "LT NRH Row";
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
        Log: Codeunit "LT NRH Log";
    begin
        Log.InsertRows(Rec);
        Rec.FindFirst();
    end;

    trigger OnFindRecord(Which: Text): Boolean
    var
        Log: Codeunit "LT NRH Log";
    begin
        exit(Log.Find(Rec, Which));
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    var
        Log: Codeunit "LT NRH Log";
    begin
        exit(Log.Next(Rec, Steps));
    end;

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "LT NRH Log";
    begin
        Log.Add('R:' + Rec."No.");
    end;
}

// A Document host with no row and no trigger.
page 68790 "LT NRH Doc Host No Row"
{
    PageType = Document;
    SourceTable = "LT NRH Row";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(HostNo; Rec."No.") { ApplicationArea = All; }
            part(Lines; "LT NRH Part") { ApplicationArea = All; }
        }
    }
}

// A ListPlus host with no row and no trigger.
page 68791 "LT NRH ListPlus Host No Row"
{
    PageType = ListPlus;
    SourceTable = "LT NRH Row";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(HostNo; Rec."No.") { ApplicationArea = All; }
            part(Lines; "LT NRH Part") { ApplicationArea = All; }
        }
    }
}

// A Card host with no row and no trigger (as "LT OFR Host No Row").
page 68792 "LT NRH Card Host No Row"
{
    PageType = Card;
    SourceTable = "LT NRH Row";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(HostNo; Rec."No.") { ApplicationArea = All; }
            part(Lines; "LT NRH Part") { ApplicationArea = All; }
        }
    }
}

// The part over the normal table: the test inserts the rows.
page 68793 "LT NRH Stored Part"
{
    PageType = ListPart;
    SourceTable = "LT NRH Row";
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
        Log: Codeunit "LT NRH Log";
    begin
        exit(Log.Find(Rec, Which));
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    var
        Log: Codeunit "LT NRH Log";
    begin
        exit(Log.Next(Rec, Steps));
    end;

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "LT NRH Log";
    begin
        Log.Add('R:' + Rec."No.");
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    var
        Log: Codeunit "LT NRH Log";
    begin
        Log.Add('W');
    end;
}

// A Card host with no row and no trigger, over the part of the normal table.
page 68794 "LT NRH Card Host Stored"
{
    PageType = Card;
    SourceTable = "LT NRH Row";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(HostNo; Rec."No.") { ApplicationArea = All; }
            part(Lines; "LT NRH Stored Part") { ApplicationArea = All; }
        }
    }
}

// A Card host with no row whose only trigger is an empty OnOpenPage.
page 68795 "LT NRH Card Host Open"
{
    PageType = Card;
    SourceTable = "LT NRH Row";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(HostNo; Rec."No.") { ApplicationArea = All; }
            part(Lines; "LT NRH Part") { ApplicationArea = All; }
        }
    }

    trigger OnOpenPage()
    begin
    end;
}

// A Document host with a row.
page 68796 "LT NRH Doc Host Row"
{
    PageType = Document;
    SourceTable = "LT NRH Row";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(HostNo; Rec."No.") { ApplicationArea = All; }
            part(Lines; "LT NRH Part") { ApplicationArea = All; }
        }
    }

    trigger OnOpenPage()
    begin
        Rec.Init();
        Rec."No." := 'H';
        Rec.Insert();
    end;
}

// A ListPlus host with a row.
page 68797 "LT NRH ListPlus Host Row"
{
    PageType = ListPlus;
    SourceTable = "LT NRH Row";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(HostNo; Rec."No.") { ApplicationArea = All; }
            part(Lines; "LT NRH Part") { ApplicationArea = All; }
        }
    }

    trigger OnOpenPage()
    begin
        Rec.Init();
        Rec."No." := 'H';
        Rec.Insert();
    end;
}

// A Card host with a row, over the part of the normal table.
page 68798 "LT NRH Card Host Stored Row"
{
    PageType = Card;
    SourceTable = "LT NRH Row";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(HostNo; Rec."No.") { ApplicationArea = All; }
            part(Lines; "LT NRH Stored Part") { ApplicationArea = All; }
        }
    }

    trigger OnOpenPage()
    begin
        Rec.Init();
        Rec."No." := 'H';
        Rec.Insert();
    end;
}

codeunit 68799 "LT NRH Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT NRH Log";

    // The rows of the temporary parts are their own (each fills them in its OnOpenPage); the normal table's are deleted.
    local procedure Initialize()
    var
        Row: Record "LT NRH Row";
    begin
        Row.DeleteAll();
        Log.Clear();
        Clear(Observer);
    end;

    // (1) The temporary part on a Document and a ListPlus host with no row; the Card host is the control.
    [Test]
    procedure DocHostNoRow_OpenView_SelfFilledPart()
    var
        H: TestPage "LT NRH Doc Host No Row";
    begin
        Initialize();
        H.OpenView();
        H.Close();
        Log.Clear();
        H.OpenView();
        Observer.Observe('open', Log.Take());
        Observer.Observe('current', H.Lines.NoCtl.Value());
        H.Close();
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Verify();
    end;

    [Test]
    procedure ListPlusHostNoRow_OpenView_SelfFilledPart()
    var
        H: TestPage "LT NRH ListPlus Host No Row";
    begin
        Initialize();
        H.OpenView();
        H.Close();
        Log.Clear();
        H.OpenView();
        Observer.Observe('open', Log.Take());
        Observer.Observe('current', H.Lines.NoCtl.Value());
        H.Close();
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Verify();
    end;

    [Test]
    procedure CardHostNoRow_OpenView_SelfFilledPart()
    var
        H: TestPage "LT NRH Card Host No Row";
    begin
        Initialize();
        H.OpenView();
        H.Close();
        Log.Clear();
        H.OpenView();
        Observer.Observe('open', Log.Take());
        Observer.Observe('current', H.Lines.NoCtl.Value());
        H.Close();
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Verify();
    end;

    [Test]
    procedure DocHostRow_OpenView_SelfFilledPart()
    var
        H: TestPage "LT NRH Doc Host Row";
    begin
        Initialize();
        H.OpenView();
        H.Close();
        Log.Clear();
        H.OpenView();
        Observer.Observe('open', Log.Take());
        Observer.Observe('current', H.Lines.NoCtl.Value());
        H.Close();
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Verify();
    end;

    [Test]
    procedure ListPlusHostRow_OpenView_SelfFilledPart()
    var
        H: TestPage "LT NRH ListPlus Host Row";
    begin
        Initialize();
        H.OpenView();
        H.Close();
        Log.Clear();
        H.OpenView();
        Observer.Observe('open', Log.Take());
        Observer.Observe('current', H.Lines.NoCtl.Value());
        H.Close();
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Verify();
    end;

    // (2) The part over the normal table on a Card host with no row: with rows, without rows, and on a host with a row.
    [Test]
    procedure CardHostNoRow_OpenView_StoredPartRows()
    var
        H: TestPage "LT NRH Card Host Stored";
        Row: Record "LT NRH Row";
    begin
        Initialize();
        Log.InsertRows(Row);
        H.OpenView();
        H.Close();
        Log.Clear();
        H.OpenView();
        Observer.Observe('open', Log.Take());
        Observer.Observe('current', H.Lines.NoCtl.Value());
        H.Close();
        Observer.Expect('open', 'F:=><=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Verify();
    end;

    [Test]
    procedure CardHostNoRow_OpenView_StoredPartEmpty()
    var
        H: TestPage "LT NRH Card Host Stored";
    begin
        Initialize();
        H.OpenView();
        H.Close();
        Log.Clear();
        H.OpenView();
        Observer.Observe('open', Log.Take());
        Observer.Observe('current', H.Lines.NoCtl.Value());
        H.Close();
        Observer.Expect('open', 'F:=><=No;W;');
        Observer.Expect('current', '');
        Observer.Verify();
    end;

    [Test]
    procedure CardHostRow_OpenView_StoredPartRows()
    var
        H: TestPage "LT NRH Card Host Stored Row";
        Row: Record "LT NRH Row";
    begin
        Initialize();
        Log.InsertRows(Row);
        H.OpenView();
        H.Close();
        Log.Clear();
        H.OpenView();
        Observer.Observe('open', Log.Take());
        Observer.Observe('current', H.Lines.NoCtl.Value());
        H.Close();
        Observer.Expect('open', 'F:=><=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Verify();
    end;

    // (3) The temporary part on a Card host with no row whose only trigger is an empty OnOpenPage.
    [Test]
    procedure CardHostOpenPageNoRow_OpenView_SelfFilledPart()
    var
        H: TestPage "LT NRH Card Host Open";
    begin
        Initialize();
        H.OpenView();
        H.Close();
        Log.Clear();
        H.OpenView();
        Observer.Observe('open', Log.Take());
        Observer.Observe('current', H.Lines.NoCtl.Value());
        H.Close();
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Verify();
    end;

    // (4) A call of the test on the part after the open, on the Card host with no row and on the Document host with a row.
    [Test]
    procedure CardHostNoRow_OpenView_SelfFilledPart_ThenSetFilter()
    var
        H: TestPage "LT NRH Card Host No Row";
    begin
        Initialize();
        H.OpenView();
        H.Close();
        Log.Clear();
        H.OpenView();
        Observer.Observe('open', Log.Take());
        Observer.Observe('current', H.Lines.NoCtl.Value());
        H.Lines.Filter.SetFilter("No.", 'R2..R3');
        Observer.Observe('call', '');
        Observer.Observe('call_log', Log.Take());
        Observer.Observe('after', H.Lines.NoCtl.Value());
        H.Close();
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('call', '');
        Observer.Expect('call_log', 'F:-=Yes;R:R2;N:1=1;R:R3;N:1=0;');
        Observer.Expect('after', 'R2');
        Observer.Verify();
    end;

    [Test]
    procedure CardHostNoRow_OpenView_SelfFilledPart_ThenFirst()
    var
        H: TestPage "LT NRH Card Host No Row";
    begin
        Initialize();
        H.OpenView();
        H.Close();
        Log.Clear();
        H.OpenView();
        Observer.Observe('open', Log.Take());
        Observer.Observe('current', H.Lines.NoCtl.Value());
        Observer.Observe('call', Format(H.Lines.First()));
        Observer.Observe('call_log', Log.Take());
        Observer.Observe('after', H.Lines.NoCtl.Value());
        H.Close();
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('call', 'Yes');
        Observer.Expect('call_log', '');
        Observer.Expect('after', 'R1');
        Observer.Verify();
    end;

    [Test]
    procedure CardHostNoRow_OpenView_SelfFilledPart_ThenNext()
    var
        H: TestPage "LT NRH Card Host No Row";
    begin
        Initialize();
        H.OpenView();
        H.Close();
        Log.Clear();
        H.OpenView();
        Observer.Observe('open', Log.Take());
        Observer.Observe('current', H.Lines.NoCtl.Value());
        Observer.Observe('call', Format(H.Lines.Next()));
        Observer.Observe('call_log', Log.Take());
        Observer.Observe('after', H.Lines.NoCtl.Value());
        H.Close();
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('call', 'Yes');
        Observer.Expect('call_log', '');
        Observer.Expect('after', 'R2');
        Observer.Verify();
    end;

    [Test]
    procedure CardHostNoRow_OpenView_SelfFilledPart_ThenLast()
    var
        H: TestPage "LT NRH Card Host No Row";
    begin
        Initialize();
        H.OpenView();
        H.Close();
        Log.Clear();
        H.OpenView();
        Observer.Observe('open', Log.Take());
        Observer.Observe('current', H.Lines.NoCtl.Value());
        Observer.Observe('call', Format(H.Lines.Last()));
        Observer.Observe('call_log', Log.Take());
        Observer.Observe('after', H.Lines.NoCtl.Value());
        H.Close();
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('call', 'Yes');
        Observer.Expect('call_log', '');
        Observer.Expect('after', 'R3');
        Observer.Verify();
    end;

    [Test]
    procedure DocHostRow_OpenView_SelfFilledPart_ThenSetFilter()
    var
        H: TestPage "LT NRH Doc Host Row";
    begin
        Initialize();
        H.OpenView();
        H.Close();
        Log.Clear();
        H.OpenView();
        Observer.Observe('open', Log.Take());
        Observer.Observe('current', H.Lines.NoCtl.Value());
        H.Lines.Filter.SetFilter("No.", 'R2..R3');
        Observer.Observe('call', '');
        Observer.Observe('call_log', Log.Take());
        Observer.Observe('after', H.Lines.NoCtl.Value());
        H.Close();
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('call', '');
        Observer.Expect('call_log', 'F:-=Yes;R:R2;N:1=1;R:R3;N:1=0;');
        Observer.Expect('after', 'R2');
        Observer.Verify();
    end;

    [Test]
    procedure DocHostRow_OpenView_SelfFilledPart_ThenFirst()
    var
        H: TestPage "LT NRH Doc Host Row";
    begin
        Initialize();
        H.OpenView();
        H.Close();
        Log.Clear();
        H.OpenView();
        Observer.Observe('open', Log.Take());
        Observer.Observe('current', H.Lines.NoCtl.Value());
        Observer.Observe('call', Format(H.Lines.First()));
        Observer.Observe('call_log', Log.Take());
        Observer.Observe('after', H.Lines.NoCtl.Value());
        H.Close();
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('call', 'Yes');
        Observer.Expect('call_log', '');
        Observer.Expect('after', 'R1');
        Observer.Verify();
    end;

    [Test]
    procedure DocHostRow_OpenView_SelfFilledPart_ThenNext()
    var
        H: TestPage "LT NRH Doc Host Row";
    begin
        Initialize();
        H.OpenView();
        H.Close();
        Log.Clear();
        H.OpenView();
        Observer.Observe('open', Log.Take());
        Observer.Observe('current', H.Lines.NoCtl.Value());
        Observer.Observe('call', Format(H.Lines.Next()));
        Observer.Observe('call_log', Log.Take());
        Observer.Observe('after', H.Lines.NoCtl.Value());
        H.Close();
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('call', 'Yes');
        Observer.Expect('call_log', '');
        Observer.Expect('after', 'R2');
        Observer.Verify();
    end;

    [Test]
    procedure DocHostRow_OpenView_SelfFilledPart_ThenLast()
    var
        H: TestPage "LT NRH Doc Host Row";
    begin
        Initialize();
        H.OpenView();
        H.Close();
        Log.Clear();
        H.OpenView();
        Observer.Observe('open', Log.Take());
        Observer.Observe('current', H.Lines.NoCtl.Value());
        Observer.Observe('call', Format(H.Lines.Last()));
        Observer.Observe('call_log', Log.Take());
        Observer.Observe('after', H.Lines.NoCtl.Value());
        H.Close();
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('call', 'Yes');
        Observer.Expect('call_log', '');
        Observer.Expect('after', 'R3');
        Observer.Verify();
    end;
}
