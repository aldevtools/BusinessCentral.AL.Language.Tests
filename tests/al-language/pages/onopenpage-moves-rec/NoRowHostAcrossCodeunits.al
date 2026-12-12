// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testpage/testpage-openview-method
// Scope: in-scope
// Fixtures used: Probe Observer (69160); own objects table 67269, codeunit 67270 (log), pages 67271 - 67272, test codeunits 67273 and
//   67274 (writer NRA)
// local object: the part's own OnOpenPage, OnFindRecord, OnNextRecord and OnAfterGetRecord are under test; the log is a SingleInstance
//   codeunit of its own that both test codeunits read
// singleinstance-shared-on-purpose: "LT NRA Log" (67270) is written when test codeunit 67273 opens the host and read by test codeunit 67274 in its own first open of the same host; that is the measurement.
// Probe: al-runner issues 10655 and 10682 (PRs 10669 and 10724): the first open of a page across test codeunits. The host and part
//   are those of NoRowHostNeighborsMore.al FirstOpen_CardHostNoRow_OpenView_SelfFilledPart with own ids.
// Facts: the part (67271) is a ListPart over a temporary table whose OnOpenPage inserts R1 alpha, R2 bravo, R3 charlie and calls
//   Rec.FindFirst(); OnFindRecord logs F:<Which>=<found> and returns Rec.Find(Which); OnNextRecord logs N:<steps>=<moved> and returns
//   Rec.Next(Steps); OnAfterGetRecord logs R:<No.>. The host (67272) is a Card over a temporary table with no row, a field HostNo and
//   the part unlinked. No other test opens these two pages. Test codeunit 67273 opens the host once with OpenView and closes it, and
//   marks the log. Test codeunit 67274, later in the same run, opens the host once with OpenView: its first open of the page.
//   Each cell observes 'open' (the log of the open) and 'current' (the part's No. after it); 67274 also observes 'a_ran' (whether
//   67273's open ran before it, from the log's mark), so a run that orders the codeunits the other way shows it.
// Not measured (kept fixed): the codeunits in the other order; an open in 67273 that made calls or was not OpenView; the stored part;
//   hosts other than a Card with no row.
// Result (27.5, 28.5, 29.0 alike): 67273's open reads F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0; and shows R1. 67274
//   runs after it (a_ran Yes), and its first open of the page reads the same and shows R1.
// BC versions: 27, 28, 29

table 67269 "LT NRA Row"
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

codeunit 67270 "LT NRA Log"
{
    SingleInstance = true;

    var
        Entries: Text;
        ARan: Boolean;

    procedure Add(Entry: Text)
    begin
        Entries += Entry + ';';
    end;

    procedure Take() Taken: Text
    begin
        Taken := Entries;
        Entries := '';
    end;

    procedure MarkA()
    begin
        ARan := true;
    end;

    procedure DidARun(): Boolean
    begin
        exit(ARan);
    end;

    procedure InsertRows(var Row: Record "LT NRA Row")
    begin
        Insert(Row, 'R1', 'alpha');
        Insert(Row, 'R2', 'bravo');
        Insert(Row, 'R3', 'charlie');
    end;

    local procedure Insert(var Row: Record "LT NRA Row"; No: Code[10]; RowName: Text[30])
    begin
        Row.Init();
        Row."No." := No;
        Row.Name := RowName;
        Row.Insert();
    end;

    procedure Find(var Row: Record "LT NRA Row"; Which: Text) Found: Boolean
    begin
        Found := Row.Find(Which);
        Add('F:' + Which + '=' + Format(Found));
    end;

    procedure Next(var Row: Record "LT NRA Row"; Steps: Integer) Moved: Integer
    begin
        Moved := Row.Next(Steps);
        Add('N:' + Format(Steps) + '=' + Format(Moved));
    end;
}

// The self-filled part (as "LT NRX CP CardNoRow").
page 67271 "LT NRA Part"
{
    PageType = ListPart;
    SourceTable = "LT NRA Row";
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
        Log: Codeunit "LT NRA Log";
    begin
        Log.InsertRows(Rec);
        Rec.FindFirst();
    end;

    trigger OnFindRecord(Which: Text): Boolean
    var
        Log: Codeunit "LT NRA Log";
    begin
        exit(Log.Find(Rec, Which));
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    var
        Log: Codeunit "LT NRA Log";
    begin
        exit(Log.Next(Rec, Steps));
    end;

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "LT NRA Log";
    begin
        Log.Add('R:' + Rec."No.");
    end;
}

// A Card host with no row and no trigger (as "LT NRX CH CardNoRow").
page 67272 "LT NRA Host"
{
    PageType = Card;
    SourceTable = "LT NRA Row";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(HostNo; Rec."No.") { ApplicationArea = All; }
            part(Lines; "LT NRA Part") { ApplicationArea = All; }
        }
    }
}

// The first test codeunit: opens the host once.
codeunit 67273 "LT NRA Tests A"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT NRA Log";

    local procedure Initialize()
    var
        Row: Record "LT NRA Row";
    begin
        Row.DeleteAll();
        Log.Take();
        Clear(Observer);
    end;

    [TryFunction]
    local procedure TryCurrent(var H: TestPage "LT NRA Host"; var Value: Text)
    begin
        Value := H.Lines.NoCtl.Value();
    end;

    [Test]
    procedure CodeunitA_CardHostNoRow_OpenView_SelfFilledPart()
    var
        H: TestPage "LT NRA Host";
        Value: Text;
    begin
        Initialize();
        H.OpenView();
        Observer.Observe('open', Log.Take());
        ClearLastError();
        if TryCurrent(H, Value) then
            Observer.Observe('current', Value)
        else
            Observer.ObserveError('current');
        H.Close();
        Log.Take();
        Log.MarkA();
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Verify();
    end;
}

// The second test codeunit: its first open of the host, after 67273's.
codeunit 67274 "LT NRA Tests B"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT NRA Log";

    local procedure Initialize()
    var
        Row: Record "LT NRA Row";
    begin
        Row.DeleteAll();
        Log.Take();
        Clear(Observer);
    end;

    [TryFunction]
    local procedure TryCurrent(var H: TestPage "LT NRA Host"; var Value: Text)
    begin
        Value := H.Lines.NoCtl.Value();
    end;

    [Test]
    procedure CodeunitB_CardHostNoRow_OpenView_SelfFilledPart()
    var
        H: TestPage "LT NRA Host";
        Value: Text;
    begin
        Initialize();
        Observer.Observe('a_ran', Format(Log.DidARun()));
        H.OpenView();
        Observer.Observe('open', Log.Take());
        ClearLastError();
        if TryCurrent(H, Value) then
            Observer.Observe('current', Value)
        else
            Observer.ObserveError('current');
        H.Close();
        Observer.Expect('a_ran', 'Yes');
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Verify();
    end;
}
