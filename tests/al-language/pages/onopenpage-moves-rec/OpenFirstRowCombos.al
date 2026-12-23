// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/triggers-auto/page/devenv-onfindrecord-page-trigger
// Scope: in-scope
// Fixtures used: Probe Observer (69160); own objects tables 72190 and 72191, codeunit 72190 (log), pages 72190 - 72195,
//   test codeunit 72191 (writer OFN)
// local object: the pages' own OnOpenPage, OnFindRecord, OnNextRecord and OnAfterGetRecord and a later part's OnOpenPage are under
//   test; the log must be a SingleInstance codeunit of its own; the tables carry the FlowField, FlowFilter and counted key under test
// Probe: al-runner issue 11156: the combinations OpenFirstRowAnswers.al lists as not measured.
// Facts: the log, the modes A to J and the states are those of OpenFirstRowAnswers.al (same bodies, own objects): OnFindRecord logs
//   V:<No.>/<id> before it does anything (<id> assigned, null or other), then L:<LinesAlt> (setalt, calcalt) or D:<Date Filter>
//   (date), and F:<Which>=<answer>:<No.> after its answer; OnNextRecord logs N:<steps>=<moved>; OnAfterGetRecord logs R:<No.>/<id>.
//   Two more modes answer false to '=>': K answers '=><' with Rec.FindLast(), M runs Rec.Get('R2') on '=><' and answers true; both
//   answer any other Which with Rec.Find(Which). In the filtered view (R2 to R4) Rec starts on R2, so the comparison with 'R1' (H1)
//   is false there and the one with 'R2' (H2) true. Every cell opens and closes its page once first, then clears the log, opens it
//   again and records 'open' (the log of the open) and 'current' (the row the page or its first part shows; 'later current' the
//   row of the later part).
// Cells: A, C, D, F, G1, G2, H1, H2, I, J over a normal table (OpenView), on OpenEdit, trapped Page.Run, RunModal, in an unlinked
//   ListPart and in a filtered view; A, F, G1, G2, H1, H2, I, J in the states sysid, setalt, calcalt and date (not A with date,
//   which OpenFirstRowAnswers.al holds); B, E, J in a ListPart followed by a second unlinked ListPart; K, M on a List and a ListPart.
// Not measured: the states other than plain outside OpenView over the temporary table; other row counts; modes other than B, E
//   and J next to a later part; page types other than List and ListPart.
// BC versions: 27, 28, 29

table 72190 "LT OFN Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[10]) { }
        field(2; Name; Text[30]) { }
        field(3; LinesAlt; Integer)
        {
            FieldClass = FlowField;
            CalcFormula = count("LT OFN Other" where("Alt No." = field("No.")));
        }
        field(4; "Date Filter"; Date)
        {
            FieldClass = FlowFilter;
        }
    }
    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

table 72191 "LT OFN Other"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Row No."; Code[10]) { }
        field(2; "Line No."; Integer) { }
        field(3; "Alt No."; Code[10]) { }
    }
    keys
    {
        key(PK; "Row No.", "Line No.") { Clustered = true; }
    }
}

codeunit 72190 "LT OFN Log"
{
    SingleInstance = true;

    var
        Entries: Text;
        AssignedId: Guid;
        Mode: Code[10];
        State: Code[10];
        RowCount: Integer;
        Filtered: Boolean;

    procedure Setup(NewMode: Code[10]; NewState: Code[10]; NewRowCount: Integer; NewFiltered: Boolean)
    begin
        Mode := NewMode;
        State := NewState;
        RowCount := NewRowCount;
        Filtered := NewFiltered;
    end;

    procedure Clear()
    var
        NoId: Guid;
    begin
        Entries := '';
        AssignedId := NoId;
    end;

    procedure Add(Entry: Text)
    begin
        Entries += Entry + ';';
    end;

    procedure Dump(): Text
    begin
        exit(Entries);
    end;

    procedure IdKind(var Row: Record "LT OFN Row"): Text
    begin
        if IsNullGuid(Row.SystemId) then
            exit('null');
        if Row.SystemId = AssignedId then
            exit('assigned');
        exit('other');
    end;

    // R1, R2, ...; with ten rows or more R01, R02, ... so that the key order is the insert order.
    local procedure RowNo(Index: Integer): Code[10]
    begin
        if (RowCount > 9) and (Index < 10) then
            exit('R0' + Format(Index));
        exit('R' + Format(Index));
    end;

    procedure InsertRows(var Row: Record "LT OFN Row")
    var
        Index: Integer;
    begin
        for Index := 1 to RowCount do begin
            Row.Init();
            Row."No." := RowNo(Index);
            Row.Name := 'name';
            Row.Insert();
        end;
    end;

    // Two rows of the other table count for the first row.
    procedure InsertOthers()
    begin
        InsertOther(10, RowNo(1));
        InsertOther(20, RowNo(1));
    end;

    local procedure InsertOther(LineNo: Integer; AltNo: Code[10])
    var
        Other: Record "LT OFN Other";
    begin
        Other.Init();
        Other."Row No." := 'X';
        Other."Line No." := LineNo;
        Other."Alt No." := AltNo;
        Other.Insert();
    end;

    // The temporary page's own rows, then as Position.
    procedure FillPositioned(var Row: Record "LT OFN Row")
    begin
        InsertRows(Row);
        Position(Row);
    end;

    // Rec on the first row of its view (R2 to R4 when filtered), then the state's change.
    procedure Position(var Row: Record "LT OFN Row")
    begin
        if Filtered then
            Row.SetRange("No.", 'R2', 'R4');
        Row.FindFirst();
        case State of
            'SYSID':
                Row.SystemId := NewId();
            'SETALT':
                Row.LinesAlt := 7;
            'CALCALT':
                Row.CalcFields(LinesAlt);
            'DATE':
                Row."Date Filter" := DMY2Date(1, 1, 2030);
        end;
    end;

    local procedure NewId(): Guid
    begin
        AssignedId := CreateGuid();
        exit(AssignedId);
    end;

    procedure Find(var Row: Record "LT OFN Row"; Which: Text): Boolean
    var
        Found: Boolean;
    begin
        Add('V:' + Row."No." + '/' + IdKind(Row));
        if (State = 'SETALT') or (State = 'CALCALT') then
            Add('L:' + Format(Row.LinesAlt));
        if State = 'DATE' then
            Add('D:' + Format(Row."Date Filter", 0, 9));
        Found := Answer(Row, Which);
        Add('F:' + Which + '=' + Format(Found) + ':' + Row."No.");
        exit(Found);
    end;

    local procedure Answer(var Row: Record "LT OFN Row"; Which: Text): Boolean
    begin
        if Which <> '=>' then begin
            if (Mode = 'K') and (Which = '=><') then
                exit(Row.FindLast());
            if (Mode = 'M') and (Which = '=><') then begin
                Row.Get('R2');
                exit(true);
            end;
            if Mode = 'J' then
                exit(false);
            if (Mode = 'I') and (Which = '=><') then
                exit(true);
            exit(Row.Find(Which));
        end;
        case Mode of
            'A':
                exit(Row.Find(Which));
            'B', 'I', 'J':
                exit(false);
            'C':
                begin
                    Row.Find(Which);
                    exit(false);
                end;
            'D':
                exit(true);
            'E':
                exit(Row.FindLast());
            'F':
                begin
                    Row.FindLast();
                    exit(false);
                end;
            'G1':
                exit(Row.FindSet());
            'G2':
                exit(Row.Find('+'));
            'H1':
                exit(Row."No." = 'R1');
            'H2':
                exit(Row."No." = 'R2');
            'K', 'M':
                exit(false);
        end;
        Error('unknown mode %1', Mode);
    end;

    procedure Next(var Row: Record "LT OFN Row"; Steps: Integer) Moved: Integer
    begin
        Moved := Row.Next(Steps);
        Add('N:' + Format(Steps) + '=' + Format(Moved));
    end;

    procedure AfterGet(var Row: Record "LT OFN Row")
    begin
        Add('R:' + Row."No." + '/' + IdKind(Row));
    end;
}

page 72190 "LT OFN List"
{
    PageType = List;
    SourceTable = "LT OFN Row";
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
        Log: Codeunit "LT OFN Log";
    begin
        Log.FillPositioned(Rec);
    end;

    trigger OnFindRecord(Which: Text): Boolean
    var
        Log: Codeunit "LT OFN Log";
    begin
        exit(Log.Find(Rec, Which));
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    var
        Log: Codeunit "LT OFN Log";
    begin
        exit(Log.Next(Rec, Steps));
    end;

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "LT OFN Log";
    begin
        Log.AfterGet(Rec);
    end;
}

page 72191 "LT OFN Real List"
{
    PageType = List;
    SourceTable = "LT OFN Row";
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
        Log: Codeunit "LT OFN Log";
    begin
        Log.Position(Rec);
    end;

    trigger OnFindRecord(Which: Text): Boolean
    var
        Log: Codeunit "LT OFN Log";
    begin
        exit(Log.Find(Rec, Which));
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    var
        Log: Codeunit "LT OFN Log";
    begin
        exit(Log.Next(Rec, Steps));
    end;

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "LT OFN Log";
    begin
        Log.AfterGet(Rec);
    end;
}

page 72192 "LT OFN Part"
{
    PageType = ListPart;
    SourceTable = "LT OFN Row";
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
        Log: Codeunit "LT OFN Log";
    begin
        Log.FillPositioned(Rec);
    end;

    trigger OnFindRecord(Which: Text): Boolean
    var
        Log: Codeunit "LT OFN Log";
    begin
        exit(Log.Find(Rec, Which));
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    var
        Log: Codeunit "LT OFN Log";
    begin
        exit(Log.Next(Rec, Steps));
    end;

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "LT OFN Log";
    begin
        Log.AfterGet(Rec);
    end;
}

page 72193 "LT OFN Host"
{
    PageType = Card;
    SourceTable = "LT OFN Row";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(HostNoCtl; Rec."No.") { ApplicationArea = All; }
            part(Lines; "LT OFN Part") { ApplicationArea = All; }
        }
    }

    trigger OnOpenPage()
    begin
        Rec.Init();
        Rec."No." := 'H';
        Rec.Insert();
    end;
}

// The later unlinked part (as "LT OFX Later" of OpenFirstRowLaterParts.al): its own OnOpenPage inserts one row.
page 72194 "LT OFN Later"
{
    PageType = ListPart;
    SourceTable = "LT OFN Row";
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

page 72195 "LT OFN Host Two"
{
    PageType = Card;
    SourceTable = "LT OFN Row";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(HostNoCtl; Rec."No.") { ApplicationArea = All; }
            part(Lines; "LT OFN Part") { ApplicationArea = All; }
            part(LinesB; "LT OFN Later") { ApplicationArea = All; }
        }
    }

    trigger OnOpenPage()
    begin
        Rec.Init();
        Rec."No." := 'H';
        Rec.Insert();
    end;
}

codeunit 72191 "LT OFN Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT OFN Log";

    // The rows of the temporary pages are their own (each fills them in OnOpenPage); the normal tables' are deleted.
    local procedure Initialize()
    var
        Row: Record "LT OFN Row";
        Other: Record "LT OFN Other";
    begin
        Row.DeleteAll();
        Other.DeleteAll();
        Log.Clear();
        Log.Setup('A', 'PLAIN', 3, false);
        Clear(Observer);
    end;

    local procedure Arrange(Mode: Code[10]; State: Code[10]; RowCount: Integer; Filtered: Boolean)
    begin
        Log.Setup(Mode, State, RowCount, Filtered);
        Log.InsertOthers();
    end;

    local procedure StartLog()
    begin
        Log.Clear();
        ClearLastError();
    end;

    [TryFunction]
    local procedure TryOpenList(var P: TestPage "LT OFN List"; Edit: Boolean)
    begin
        if Edit then
            P.OpenEdit()
        else
            P.OpenView();
    end;

    [TryFunction]
    local procedure TryCurrentList(var P: TestPage "LT OFN List"; var Value: Text)
    begin
        Value := P.NoCtl.Value();
    end;

    [TryFunction]
    local procedure TryCloseList(var P: TestPage "LT OFN List")
    begin
        P.Close();
    end;

    local procedure ReadAndCloseList(var P: TestPage "LT OFN List")
    var
        Value: Text;
    begin
        Observer.Observe('open', Log.Dump());
        ClearLastError();
        if TryCurrentList(P, Value) then
            Observer.Observe('current', Value)
        else
            Observer.ObserveError('current');
        if not TryCloseList(P) then
            Observer.ObserveError('close');
    end;

    local procedure ObserveList(Edit: Boolean)
    var
        P: TestPage "LT OFN List";
    begin
        ClearLastError();
        if not TryOpenList(P, Edit) then
            Observer.ObserveError('warm open')
        else
            if not TryCloseList(P) then
                Observer.ObserveError('warm close');
        StartLog();
        if not TryOpenList(P, Edit) then begin
            Observer.ObserveError('open');
            Observer.Observe('open log', Log.Dump());
            exit;
        end;
        ReadAndCloseList(P);
    end;

    [TryFunction]
    local procedure TryOpenReal(var P: TestPage "LT OFN Real List")
    begin
        P.OpenView();
    end;

    [TryFunction]
    local procedure TryCurrentReal(var P: TestPage "LT OFN Real List"; var Value: Text)
    begin
        Value := P.NoCtl.Value();
    end;

    [TryFunction]
    local procedure TryCloseReal(var P: TestPage "LT OFN Real List")
    begin
        P.Close();
    end;

    local procedure ReadAndCloseReal(var P: TestPage "LT OFN Real List")
    var
        Value: Text;
    begin
        Observer.Observe('open', Log.Dump());
        ClearLastError();
        if TryCurrentReal(P, Value) then
            Observer.Observe('current', Value)
        else
            Observer.ObserveError('current');
        if not TryCloseReal(P) then
            Observer.ObserveError('close');
    end;

    local procedure ObserveReal()
    var
        P: TestPage "LT OFN Real List";
    begin
        ClearLastError();
        if not TryOpenReal(P) then
            Observer.ObserveError('warm open')
        else
            if not TryCloseReal(P) then
                Observer.ObserveError('warm close');
        StartLog();
        if not TryOpenReal(P) then begin
            Observer.ObserveError('open');
            Observer.Observe('open log', Log.Dump());
            exit;
        end;
        ReadAndCloseReal(P);
    end;

    [TryFunction]
    local procedure TryOpenHost(var P: TestPage "LT OFN Host")
    begin
        P.OpenView();
    end;

    [TryFunction]
    local procedure TryCurrentHost(var P: TestPage "LT OFN Host"; var Value: Text)
    begin
        Value := P.Lines.NoCtl.Value();
    end;

    [TryFunction]
    local procedure TryCloseHost(var P: TestPage "LT OFN Host")
    begin
        P.Close();
    end;

    local procedure ReadAndCloseHost(var P: TestPage "LT OFN Host")
    var
        Value: Text;
    begin
        Observer.Observe('open', Log.Dump());
        ClearLastError();
        if TryCurrentHost(P, Value) then
            Observer.Observe('current', Value)
        else
            Observer.ObserveError('current');
        if not TryCloseHost(P) then
            Observer.ObserveError('close');
    end;

    local procedure ObserveHost()
    var
        P: TestPage "LT OFN Host";
    begin
        ClearLastError();
        if not TryOpenHost(P) then
            Observer.ObserveError('warm open')
        else
            if not TryCloseHost(P) then
                Observer.ObserveError('warm close');
        StartLog();
        if not TryOpenHost(P) then begin
            Observer.ObserveError('open');
            Observer.Observe('open log', Log.Dump());
            exit;
        end;
        ReadAndCloseHost(P);
    end;

    [TryFunction]
    local procedure TryRun()
    begin
        Page.Run(Page::"LT OFN List");
    end;

    [TryFunction]
    local procedure TryRunModal()
    begin
        Page.RunModal(Page::"LT OFN List");
    end;

    local procedure WarmList()
    var
        P: TestPage "LT OFN List";
    begin
        ClearLastError();
        if not TryOpenList(P, false) then
            Observer.ObserveError('warm open')
        else
            if not TryCloseList(P) then
                Observer.ObserveError('warm close');
    end;

    local procedure ObserveRun()
    var
        P: TestPage "LT OFN List";
    begin
        WarmList();
        StartLog();
        P.Trap();
        if not TryRun() then begin
            Observer.ObserveError('open');
            Observer.Observe('open log', Log.Dump());
            exit;
        end;
        ReadAndCloseList(P);
    end;

    local procedure ObserveRunModal()
    begin
        WarmList();
        // RunModal is refused inside a write transaction.
        Commit();
        StartLog();
        if not TryRunModal() then begin
            Observer.ObserveError('open');
            Observer.Observe('open log', Log.Dump());
        end;
    end;

    [ModalPageHandler]
    procedure ListModalHandler(var P: TestPage "LT OFN List")
    var
        Value: Text;
    begin
        Observer.Observe('open', Log.Dump());
        ClearLastError();
        if TryCurrentList(P, Value) then
            Observer.Observe('current', Value)
        else
            Observer.ObserveError('current');
    end;

    [TryFunction]
    local procedure TryOpenTwo(var P: TestPage "LT OFN Host Two")
    begin
        P.OpenView();
    end;

    [TryFunction]
    local procedure TryCurrentTwo(var P: TestPage "LT OFN Host Two"; var Value: Text)
    begin
        Value := P.Lines.NoCtl.Value();
    end;

    [TryFunction]
    local procedure TryLaterTwo(var P: TestPage "LT OFN Host Two"; var Value: Text)
    begin
        Value := P.LinesB.NoCtl.Value();
    end;

    [TryFunction]
    local procedure TryCloseTwo(var P: TestPage "LT OFN Host Two")
    begin
        P.Close();
    end;

    local procedure ObserveTwo()
    var
        P: TestPage "LT OFN Host Two";
        Value: Text;
    begin
        ClearLastError();
        if not TryOpenTwo(P) then
            Observer.ObserveError('warm open')
        else
            if not TryCloseTwo(P) then
                Observer.ObserveError('warm close');
        StartLog();
        if not TryOpenTwo(P) then begin
            Observer.ObserveError('open');
            Observer.Observe('open log', Log.Dump());
            exit;
        end;
        Observer.Observe('open', Log.Dump());
        ClearLastError();
        if TryCurrentTwo(P, Value) then
            Observer.Observe('current', Value)
        else
            Observer.ObserveError('current');
        ClearLastError();
        if TryLaterTwo(P, Value) then
            Observer.Observe('later current', Value)
        else
            Observer.ObserveError('later current');
        if not TryCloseTwo(P) then
            Observer.ObserveError('close');
    end;

    // One cell: the surface, the mode of OnFindRecord and the state OnOpenPage leaves on the first row.
    local procedure Cell(Surface: Code[10]; Mode: Code[10]; State: Code[10])
    var
        Row: Record "LT OFN Row";
    begin
        if Surface = 'FILTER' then
            Arrange(Mode, State, 5, true)
        else
            Arrange(Mode, State, 3, false);
        case Surface of
            'LIST', 'FILTER':
                ObserveList(false);
            'EDIT':
                ObserveList(true);
            'REAL':
                begin
                    Log.InsertRows(Row);
                    ObserveReal();
                end;
            'RUN':
                ObserveRun();
            'MODAL':
                ObserveRunModal();
            'PART':
                ObserveHost();
            'TWO':
                ObserveTwo();
            else
                Error('unknown surface %1', Surface);
        end;
    end;

    [Test]
    procedure RealList_OpenView_FindAnswer_OpenReads()
    // CLAIM: A List over a normal table opened with OpenView: when OnFindRecord returns Rec.Find(Which) to '=>', the page triggers the open runs and the row shown are the ones asserted here.
    begin
        Initialize();
        Cell('REAL', 'A', 'PLAIN');
        Observer.Finish();
    end;

    [Test]
    procedure List_OpenEdit_FindAnswer_OpenReads()
    // CLAIM: A List opened with OpenEdit: when OnFindRecord returns Rec.Find(Which) to '=>', the page triggers the open runs and the row shown are the ones asserted here.
    begin
        Initialize();
        Cell('EDIT', 'A', 'PLAIN');
        Observer.Finish();
    end;

    [Test]
    procedure List_Run_FindAnswer_OpenReads()
    // CLAIM: A List run with Page.Run behind Trap: when OnFindRecord returns Rec.Find(Which) to '=>', the page triggers the open runs and the row shown are the ones asserted here.
    begin
        Initialize();
        Cell('RUN', 'A', 'PLAIN');
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('ListModalHandler')]
    procedure List_RunModal_FindAnswer_OpenReads()
    // CLAIM: A List run with Page.RunModal: when OnFindRecord returns Rec.Find(Which) to '=>', the page triggers the open runs and the row shown are the ones asserted here.
    begin
        Initialize();
        Cell('MODAL', 'A', 'PLAIN');
        Observer.Finish();
    end;

    [Test]
    procedure ListPart_OpenView_FindAnswer_OpenReads()
    // CLAIM: An unlinked ListPart in a Card opened with OpenView: when OnFindRecord returns Rec.Find(Which) to '=>', the page triggers the open runs and the row shown are the ones asserted here.
    begin
        Initialize();
        Cell('PART', 'A', 'PLAIN');
        Observer.Finish();
    end;

    [Test]
    procedure List_OpenView_Filtered_FindAnswer_OpenReads()
    // CLAIM: A List opened with OpenView over a filtered view (R2 to R4): when OnFindRecord returns Rec.Find(Which) to '=>', the page triggers the open runs and the row shown are the ones asserted here.
    begin
        Initialize();
        Cell('FILTER', 'A', 'PLAIN');
        Observer.Finish();
    end;

    [Test]
    procedure RealList_OpenView_FindThenFalse_OpenReads()
    // CLAIM: A List over a normal table opened with OpenView: when OnFindRecord runs Rec.Find(Which) and returns false to '=>', the page triggers the open runs and the row shown are the ones asserted here.
    begin
        Initialize();
        Cell('REAL', 'C', 'PLAIN');
        Observer.Finish();
    end;

    [Test]
    procedure List_OpenEdit_FindThenFalse_OpenReads()
    // CLAIM: A List opened with OpenEdit: when OnFindRecord runs Rec.Find(Which) and returns false to '=>', the page triggers the open runs and the row shown are the ones asserted here.
    begin
        Initialize();
        Cell('EDIT', 'C', 'PLAIN');
        Observer.Finish();
    end;

    [Test]
    procedure List_Run_FindThenFalse_OpenReads()
    // CLAIM: A List run with Page.Run behind Trap: when OnFindRecord runs Rec.Find(Which) and returns false to '=>', the page triggers the open runs and the row shown are the ones asserted here.
    begin
        Initialize();
        Cell('RUN', 'C', 'PLAIN');
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('ListModalHandler')]
    procedure List_RunModal_FindThenFalse_OpenReads()
    // CLAIM: A List run with Page.RunModal: when OnFindRecord runs Rec.Find(Which) and returns false to '=>', the page triggers the open runs and the row shown are the ones asserted here.
    begin
        Initialize();
        Cell('MODAL', 'C', 'PLAIN');
        Observer.Finish();
    end;

    [Test]
    procedure ListPart_OpenView_FindThenFalse_OpenReads()
    // CLAIM: An unlinked ListPart in a Card opened with OpenView: when OnFindRecord runs Rec.Find(Which) and returns false to '=>', the page triggers the open runs and the row shown are the ones asserted here.
    begin
        Initialize();
        Cell('PART', 'C', 'PLAIN');
        Observer.Finish();
    end;

    [Test]
    procedure List_OpenView_Filtered_FindThenFalse_OpenReads()
    // CLAIM: A List opened with OpenView over a filtered view (R2 to R4): when OnFindRecord runs Rec.Find(Which) and returns false to '=>', the page triggers the open runs and the row shown are the ones asserted here.
    begin
        Initialize();
        Cell('FILTER', 'C', 'PLAIN');
        Observer.Finish();
    end;

    [Test]
    procedure RealList_OpenView_TrueWithoutFind_OpenReads()
    // CLAIM: A List over a normal table opened with OpenView: when OnFindRecord returns true without a find to '=>', the page triggers the open runs and the row shown are the ones asserted here.
    begin
        Initialize();
        Cell('REAL', 'D', 'PLAIN');
        Observer.Finish();
    end;

    [Test]
    procedure List_OpenEdit_TrueWithoutFind_OpenReads()
    // CLAIM: A List opened with OpenEdit: when OnFindRecord returns true without a find to '=>', the page triggers the open runs and the row shown are the ones asserted here.
    begin
        Initialize();
        Cell('EDIT', 'D', 'PLAIN');
        Observer.Finish();
    end;

    [Test]
    procedure List_Run_TrueWithoutFind_OpenReads()
    // CLAIM: A List run with Page.Run behind Trap: when OnFindRecord returns true without a find to '=>', the page triggers the open runs and the row shown are the ones asserted here.
    begin
        Initialize();
        Cell('RUN', 'D', 'PLAIN');
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('ListModalHandler')]
    procedure List_RunModal_TrueWithoutFind_OpenReads()
    // CLAIM: A List run with Page.RunModal: when OnFindRecord returns true without a find to '=>', the page triggers the open runs and the row shown are the ones asserted here.
    begin
        Initialize();
        Cell('MODAL', 'D', 'PLAIN');
        Observer.Finish();
    end;

    [Test]
    procedure ListPart_OpenView_TrueWithoutFind_OpenReads()
    // CLAIM: An unlinked ListPart in a Card opened with OpenView: when OnFindRecord returns true without a find to '=>', the page triggers the open runs and the row shown are the ones asserted here.
    begin
        Initialize();
        Cell('PART', 'D', 'PLAIN');
        Observer.Finish();
    end;

    [Test]
    procedure List_OpenView_Filtered_TrueWithoutFind_OpenReads()
    // CLAIM: A List opened with OpenView over a filtered view (R2 to R4): when OnFindRecord returns true without a find to '=>', the page triggers the open runs and the row shown are the ones asserted here.
    begin
        Initialize();
        Cell('FILTER', 'D', 'PLAIN');
        Observer.Finish();
    end;

    [Test]
    procedure RealList_OpenView_FindLastThenFalse_OpenReads()
    // CLAIM: A List over a normal table opened with OpenView: when OnFindRecord runs Rec.FindLast() and returns false to '=>', the page triggers the open runs and the row shown are the ones asserted here.
    begin
        Initialize();
        Cell('REAL', 'F', 'PLAIN');
        Observer.Finish();
    end;

    [Test]
    procedure List_OpenEdit_FindLastThenFalse_OpenReads()
    // CLAIM: A List opened with OpenEdit: when OnFindRecord runs Rec.FindLast() and returns false to '=>', the page triggers the open runs and the row shown are the ones asserted here.
    begin
        Initialize();
        Cell('EDIT', 'F', 'PLAIN');
        Observer.Finish();
    end;

    [Test]
    procedure List_Run_FindLastThenFalse_OpenReads()
    // CLAIM: A List run with Page.Run behind Trap: when OnFindRecord runs Rec.FindLast() and returns false to '=>', the page triggers the open runs and the row shown are the ones asserted here.
    begin
        Initialize();
        Cell('RUN', 'F', 'PLAIN');
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('ListModalHandler')]
    procedure List_RunModal_FindLastThenFalse_OpenReads()
    // CLAIM: A List run with Page.RunModal: when OnFindRecord runs Rec.FindLast() and returns false to '=>', the page triggers the open runs and the row shown are the ones asserted here.
    begin
        Initialize();
        Cell('MODAL', 'F', 'PLAIN');
        Observer.Finish();
    end;

    [Test]
    procedure ListPart_OpenView_FindLastThenFalse_OpenReads()
    // CLAIM: An unlinked ListPart in a Card opened with OpenView: when OnFindRecord runs Rec.FindLast() and returns false to '=>', the page triggers the open runs and the row shown are the ones asserted here.
    begin
        Initialize();
        Cell('PART', 'F', 'PLAIN');
        Observer.Finish();
    end;

    [Test]
    procedure List_OpenView_Filtered_FindLastThenFalse_OpenReads()
    // CLAIM: A List opened with OpenView over a filtered view (R2 to R4): when OnFindRecord runs Rec.FindLast() and returns false to '=>', the page triggers the open runs and the row shown are the ones asserted here.
    begin
        Initialize();
        Cell('FILTER', 'F', 'PLAIN');
        Observer.Finish();
    end;

    [Test]
    procedure RealList_OpenView_FindSetAnswer_OpenReads()
    // CLAIM: A List over a normal table opened with OpenView: when OnFindRecord returns Rec.FindSet() to '=>', the page triggers the open runs and the row shown are the ones asserted here.
    begin
        Initialize();
        Cell('REAL', 'G1', 'PLAIN');
        Observer.Finish();
    end;

    [Test]
    procedure List_OpenEdit_FindSetAnswer_OpenReads()
    // CLAIM: A List opened with OpenEdit: when OnFindRecord returns Rec.FindSet() to '=>', the page triggers the open runs and the row shown are the ones asserted here.
    begin
        Initialize();
        Cell('EDIT', 'G1', 'PLAIN');
        Observer.Finish();
    end;

    [Test]
    procedure List_Run_FindSetAnswer_OpenReads()
    // CLAIM: A List run with Page.Run behind Trap: when OnFindRecord returns Rec.FindSet() to '=>', the page triggers the open runs and the row shown are the ones asserted here.
    begin
        Initialize();
        Cell('RUN', 'G1', 'PLAIN');
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('ListModalHandler')]
    procedure List_RunModal_FindSetAnswer_OpenReads()
    // CLAIM: A List run with Page.RunModal: when OnFindRecord returns Rec.FindSet() to '=>', the page triggers the open runs and the row shown are the ones asserted here.
    begin
        Initialize();
        Cell('MODAL', 'G1', 'PLAIN');
        Observer.Finish();
    end;

    [Test]
    procedure ListPart_OpenView_FindSetAnswer_OpenReads()
    // CLAIM: An unlinked ListPart in a Card opened with OpenView: when OnFindRecord returns Rec.FindSet() to '=>', the page triggers the open runs and the row shown are the ones asserted here.
    begin
        Initialize();
        Cell('PART', 'G1', 'PLAIN');
        Observer.Finish();
    end;

    [Test]
    procedure List_OpenView_Filtered_FindSetAnswer_OpenReads()
    // CLAIM: A List opened with OpenView over a filtered view (R2 to R4): when OnFindRecord returns Rec.FindSet() to '=>', the page triggers the open runs and the row shown are the ones asserted here.
    begin
        Initialize();
        Cell('FILTER', 'G1', 'PLAIN');
        Observer.Finish();
    end;

    [Test]
    procedure RealList_OpenView_FindPlusAnswer_OpenReads()
    // CLAIM: A List over a normal table opened with OpenView: when OnFindRecord returns Rec.Find('+') to '=>', the page triggers the open runs and the row shown are the ones asserted here.
    begin
        Initialize();
        Cell('REAL', 'G2', 'PLAIN');
        Observer.Finish();
    end;

    [Test]
    procedure List_OpenEdit_FindPlusAnswer_OpenReads()
    // CLAIM: A List opened with OpenEdit: when OnFindRecord returns Rec.Find('+') to '=>', the page triggers the open runs and the row shown are the ones asserted here.
    begin
        Initialize();
        Cell('EDIT', 'G2', 'PLAIN');
        Observer.Finish();
    end;

    [Test]
    procedure List_Run_FindPlusAnswer_OpenReads()
    // CLAIM: A List run with Page.Run behind Trap: when OnFindRecord returns Rec.Find('+') to '=>', the page triggers the open runs and the row shown are the ones asserted here.
    begin
        Initialize();
        Cell('RUN', 'G2', 'PLAIN');
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('ListModalHandler')]
    procedure List_RunModal_FindPlusAnswer_OpenReads()
    // CLAIM: A List run with Page.RunModal: when OnFindRecord returns Rec.Find('+') to '=>', the page triggers the open runs and the row shown are the ones asserted here.
    begin
        Initialize();
        Cell('MODAL', 'G2', 'PLAIN');
        Observer.Finish();
    end;

    [Test]
    procedure ListPart_OpenView_FindPlusAnswer_OpenReads()
    // CLAIM: An unlinked ListPart in a Card opened with OpenView: when OnFindRecord returns Rec.Find('+') to '=>', the page triggers the open runs and the row shown are the ones asserted here.
    begin
        Initialize();
        Cell('PART', 'G2', 'PLAIN');
        Observer.Finish();
    end;

    [Test]
    procedure List_OpenView_Filtered_FindPlusAnswer_OpenReads()
    // CLAIM: A List opened with OpenView over a filtered view (R2 to R4): when OnFindRecord returns Rec.Find('+') to '=>', the page triggers the open runs and the row shown are the ones asserted here.
    begin
        Initialize();
        Cell('FILTER', 'G2', 'PLAIN');
        Observer.Finish();
    end;

    [Test]
    procedure RealList_OpenView_IsR1Answer_OpenReads()
    // CLAIM: A List over a normal table opened with OpenView: when OnFindRecord returns Rec."No." = 'R1' to '=>', the page triggers the open runs and the row shown are the ones asserted here.
    begin
        Initialize();
        Cell('REAL', 'H1', 'PLAIN');
        Observer.Finish();
    end;

    [Test]
    procedure List_OpenEdit_IsR1Answer_OpenReads()
    // CLAIM: A List opened with OpenEdit: when OnFindRecord returns Rec."No." = 'R1' to '=>', the page triggers the open runs and the row shown are the ones asserted here.
    begin
        Initialize();
        Cell('EDIT', 'H1', 'PLAIN');
        Observer.Finish();
    end;

    [Test]
    procedure List_Run_IsR1Answer_OpenReads()
    // CLAIM: A List run with Page.Run behind Trap: when OnFindRecord returns Rec."No." = 'R1' to '=>', the page triggers the open runs and the row shown are the ones asserted here.
    begin
        Initialize();
        Cell('RUN', 'H1', 'PLAIN');
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('ListModalHandler')]
    procedure List_RunModal_IsR1Answer_OpenReads()
    // CLAIM: A List run with Page.RunModal: when OnFindRecord returns Rec."No." = 'R1' to '=>', the page triggers the open runs and the row shown are the ones asserted here.
    begin
        Initialize();
        Cell('MODAL', 'H1', 'PLAIN');
        Observer.Finish();
    end;

    [Test]
    procedure ListPart_OpenView_IsR1Answer_OpenReads()
    // CLAIM: An unlinked ListPart in a Card opened with OpenView: when OnFindRecord returns Rec."No." = 'R1' to '=>', the page triggers the open runs and the row shown are the ones asserted here.
    begin
        Initialize();
        Cell('PART', 'H1', 'PLAIN');
        Observer.Finish();
    end;

    [Test]
    procedure List_OpenView_Filtered_IsR1Answer_OpenReads()
    // CLAIM: A List opened with OpenView over a filtered view (R2 to R4): when OnFindRecord returns Rec."No." = 'R1' to '=>', the page triggers the open runs and the row shown are the ones asserted here.
    begin
        Initialize();
        Cell('FILTER', 'H1', 'PLAIN');
        Observer.Finish();
    end;

    [Test]
    procedure RealList_OpenView_IsR2Answer_OpenReads()
    // CLAIM: A List over a normal table opened with OpenView: when OnFindRecord returns Rec."No." = 'R2' to '=>', the page triggers the open runs and the row shown are the ones asserted here.
    begin
        Initialize();
        Cell('REAL', 'H2', 'PLAIN');
        Observer.Finish();
    end;

    [Test]
    procedure List_OpenEdit_IsR2Answer_OpenReads()
    // CLAIM: A List opened with OpenEdit: when OnFindRecord returns Rec."No." = 'R2' to '=>', the page triggers the open runs and the row shown are the ones asserted here.
    begin
        Initialize();
        Cell('EDIT', 'H2', 'PLAIN');
        Observer.Finish();
    end;

    [Test]
    procedure List_Run_IsR2Answer_OpenReads()
    // CLAIM: A List run with Page.Run behind Trap: when OnFindRecord returns Rec."No." = 'R2' to '=>', the page triggers the open runs and the row shown are the ones asserted here.
    begin
        Initialize();
        Cell('RUN', 'H2', 'PLAIN');
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('ListModalHandler')]
    procedure List_RunModal_IsR2Answer_OpenReads()
    // CLAIM: A List run with Page.RunModal: when OnFindRecord returns Rec."No." = 'R2' to '=>', the page triggers the open runs and the row shown are the ones asserted here.
    begin
        Initialize();
        Cell('MODAL', 'H2', 'PLAIN');
        Observer.Finish();
    end;

    [Test]
    procedure ListPart_OpenView_IsR2Answer_OpenReads()
    // CLAIM: An unlinked ListPart in a Card opened with OpenView: when OnFindRecord returns Rec."No." = 'R2' to '=>', the page triggers the open runs and the row shown are the ones asserted here.
    begin
        Initialize();
        Cell('PART', 'H2', 'PLAIN');
        Observer.Finish();
    end;

    [Test]
    procedure List_OpenView_Filtered_IsR2Answer_OpenReads()
    // CLAIM: A List opened with OpenView over a filtered view (R2 to R4): when OnFindRecord returns Rec."No." = 'R2' to '=>', the page triggers the open runs and the row shown are the ones asserted here.
    begin
        Initialize();
        Cell('FILTER', 'H2', 'PLAIN');
        Observer.Finish();
    end;

    [Test]
    procedure RealList_OpenView_FalseThenTrue_OpenReads()
    // CLAIM: A List over a normal table opened with OpenView: when OnFindRecord returns false to '=>' and true without a find to '=><', the page triggers the open runs and the row shown are the ones asserted here.
    begin
        Initialize();
        Cell('REAL', 'I', 'PLAIN');
        Observer.Finish();
    end;

    [Test]
    procedure List_OpenEdit_FalseThenTrue_OpenReads()
    // CLAIM: A List opened with OpenEdit: when OnFindRecord returns false to '=>' and true without a find to '=><', the page triggers the open runs and the row shown are the ones asserted here.
    begin
        Initialize();
        Cell('EDIT', 'I', 'PLAIN');
        Observer.Finish();
    end;

    [Test]
    procedure List_Run_FalseThenTrue_OpenReads()
    // CLAIM: A List run with Page.Run behind Trap: when OnFindRecord returns false to '=>' and true without a find to '=><', the page triggers the open runs and the row shown are the ones asserted here.
    begin
        Initialize();
        Cell('RUN', 'I', 'PLAIN');
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('ListModalHandler')]
    procedure List_RunModal_FalseThenTrue_OpenReads()
    // CLAIM: A List run with Page.RunModal: when OnFindRecord returns false to '=>' and true without a find to '=><', the page triggers the open runs and the row shown are the ones asserted here.
    begin
        Initialize();
        Cell('MODAL', 'I', 'PLAIN');
        Observer.Finish();
    end;

    [Test]
    procedure ListPart_OpenView_FalseThenTrue_OpenReads()
    // CLAIM: An unlinked ListPart in a Card opened with OpenView: when OnFindRecord returns false to '=>' and true without a find to '=><', the page triggers the open runs and the row shown are the ones asserted here.
    begin
        Initialize();
        Cell('PART', 'I', 'PLAIN');
        Observer.Finish();
    end;

    [Test]
    procedure List_OpenView_Filtered_FalseThenTrue_OpenReads()
    // CLAIM: A List opened with OpenView over a filtered view (R2 to R4): when OnFindRecord returns false to '=>' and true without a find to '=><', the page triggers the open runs and the row shown are the ones asserted here.
    begin
        Initialize();
        Cell('FILTER', 'I', 'PLAIN');
        Observer.Finish();
    end;

    [Test]
    procedure RealList_OpenView_AlwaysFalse_OpenReads()
    // CLAIM: A List over a normal table opened with OpenView: when OnFindRecord returns false to every ask, the page triggers the open runs and the row shown are the ones asserted here.
    begin
        Initialize();
        Cell('REAL', 'J', 'PLAIN');
        Observer.Finish();
    end;

    [Test]
    procedure List_OpenEdit_AlwaysFalse_OpenReads()
    // CLAIM: A List opened with OpenEdit: when OnFindRecord returns false to every ask, the page triggers the open runs and the row shown are the ones asserted here.
    begin
        Initialize();
        Cell('EDIT', 'J', 'PLAIN');
        Observer.Finish();
    end;

    [Test]
    procedure List_Run_AlwaysFalse_OpenReads()
    // CLAIM: A List run with Page.Run behind Trap: when OnFindRecord returns false to every ask, the page triggers the open runs and the row shown are the ones asserted here.
    begin
        Initialize();
        Cell('RUN', 'J', 'PLAIN');
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('ListModalHandler')]
    procedure List_RunModal_AlwaysFalse_OpenReads()
    // CLAIM: A List run with Page.RunModal: when OnFindRecord returns false to every ask, the page triggers the open runs and the row shown are the ones asserted here.
    begin
        Initialize();
        Cell('MODAL', 'J', 'PLAIN');
        Observer.Finish();
    end;

    [Test]
    procedure ListPart_OpenView_AlwaysFalse_OpenReads()
    // CLAIM: An unlinked ListPart in a Card opened with OpenView: when OnFindRecord returns false to every ask, the page triggers the open runs and the row shown are the ones asserted here.
    begin
        Initialize();
        Cell('PART', 'J', 'PLAIN');
        Observer.Finish();
    end;

    [Test]
    procedure List_OpenView_Filtered_AlwaysFalse_OpenReads()
    // CLAIM: A List opened with OpenView over a filtered view (R2 to R4): when OnFindRecord returns false to every ask, the page triggers the open runs and the row shown are the ones asserted here.
    begin
        Initialize();
        Cell('FILTER', 'J', 'PLAIN');
        Observer.Finish();
    end;

    [Test]
    procedure List_OpenView_AssignedSystemId_FindAnswer_OpenReads()
    // CLAIM: A List opened with OpenView: when OnFindRecord returns Rec.Find(Which) to '=>' with an assigned SystemId on Rec, the page triggers the open runs and the row shown are the ones asserted here.
    begin
        Initialize();
        Cell('LIST', 'A', 'SYSID');
        Observer.Finish();
    end;

    [Test]
    procedure List_OpenView_AssignedSystemId_FindLastThenFalse_OpenReads()
    // CLAIM: A List opened with OpenView: when OnFindRecord runs Rec.FindLast() and returns false to '=>' with an assigned SystemId on Rec, the page triggers the open runs and the row shown are the ones asserted here.
    begin
        Initialize();
        Cell('LIST', 'F', 'SYSID');
        Observer.Finish();
    end;

    [Test]
    procedure List_OpenView_AssignedSystemId_FindSetAnswer_OpenReads()
    // CLAIM: A List opened with OpenView: when OnFindRecord returns Rec.FindSet() to '=>' with an assigned SystemId on Rec, the page triggers the open runs and the row shown are the ones asserted here.
    begin
        Initialize();
        Cell('LIST', 'G1', 'SYSID');
        Observer.Finish();
    end;

    [Test]
    procedure List_OpenView_AssignedSystemId_FindPlusAnswer_OpenReads()
    // CLAIM: A List opened with OpenView: when OnFindRecord returns Rec.Find('+') to '=>' with an assigned SystemId on Rec, the page triggers the open runs and the row shown are the ones asserted here.
    begin
        Initialize();
        Cell('LIST', 'G2', 'SYSID');
        Observer.Finish();
    end;

    [Test]
    procedure List_OpenView_AssignedSystemId_IsR1Answer_OpenReads()
    // CLAIM: A List opened with OpenView: when OnFindRecord returns Rec."No." = 'R1' to '=>' with an assigned SystemId on Rec, the page triggers the open runs and the row shown are the ones asserted here.
    begin
        Initialize();
        Cell('LIST', 'H1', 'SYSID');
        Observer.Finish();
    end;

    [Test]
    procedure List_OpenView_AssignedSystemId_IsR2Answer_OpenReads()
    // CLAIM: A List opened with OpenView: when OnFindRecord returns Rec."No." = 'R2' to '=>' with an assigned SystemId on Rec, the page triggers the open runs and the row shown are the ones asserted here.
    begin
        Initialize();
        Cell('LIST', 'H2', 'SYSID');
        Observer.Finish();
    end;

    [Test]
    procedure List_OpenView_AssignedSystemId_FalseThenTrue_OpenReads()
    // CLAIM: A List opened with OpenView: when OnFindRecord returns false to '=>' and true without a find to '=><' with an assigned SystemId on Rec, the page triggers the open runs and the row shown are the ones asserted here.
    begin
        Initialize();
        Cell('LIST', 'I', 'SYSID');
        Observer.Finish();
    end;

    [Test]
    procedure List_OpenView_AssignedSystemId_AlwaysFalse_OpenReads()
    // CLAIM: A List opened with OpenView: when OnFindRecord returns false to every ask with an assigned SystemId on Rec, the page triggers the open runs and the row shown are the ones asserted here.
    begin
        Initialize();
        Cell('LIST', 'J', 'SYSID');
        Observer.Finish();
    end;

    [Test]
    procedure List_OpenView_AssignedFlowField_FindAnswer_OpenReads()
    // CLAIM: A List opened with OpenView: when OnFindRecord returns Rec.Find(Which) to '=>' with an assigned count FlowField on Rec, the page triggers the open runs and the row shown are the ones asserted here.
    begin
        Initialize();
        Cell('LIST', 'A', 'SETALT');
        Observer.Finish();
    end;

    [Test]
    procedure List_OpenView_AssignedFlowField_FindLastThenFalse_OpenReads()
    // CLAIM: A List opened with OpenView: when OnFindRecord runs Rec.FindLast() and returns false to '=>' with an assigned count FlowField on Rec, the page triggers the open runs and the row shown are the ones asserted here.
    begin
        Initialize();
        Cell('LIST', 'F', 'SETALT');
        Observer.Finish();
    end;

    [Test]
    procedure List_OpenView_AssignedFlowField_FindSetAnswer_OpenReads()
    // CLAIM: A List opened with OpenView: when OnFindRecord returns Rec.FindSet() to '=>' with an assigned count FlowField on Rec, the page triggers the open runs and the row shown are the ones asserted here.
    begin
        Initialize();
        Cell('LIST', 'G1', 'SETALT');
        Observer.Finish();
    end;

    [Test]
    procedure List_OpenView_AssignedFlowField_FindPlusAnswer_OpenReads()
    // CLAIM: A List opened with OpenView: when OnFindRecord returns Rec.Find('+') to '=>' with an assigned count FlowField on Rec, the page triggers the open runs and the row shown are the ones asserted here.
    begin
        Initialize();
        Cell('LIST', 'G2', 'SETALT');
        Observer.Finish();
    end;

    [Test]
    procedure List_OpenView_AssignedFlowField_IsR1Answer_OpenReads()
    // CLAIM: A List opened with OpenView: when OnFindRecord returns Rec."No." = 'R1' to '=>' with an assigned count FlowField on Rec, the page triggers the open runs and the row shown are the ones asserted here.
    begin
        Initialize();
        Cell('LIST', 'H1', 'SETALT');
        Observer.Finish();
    end;

    [Test]
    procedure List_OpenView_AssignedFlowField_IsR2Answer_OpenReads()
    // CLAIM: A List opened with OpenView: when OnFindRecord returns Rec."No." = 'R2' to '=>' with an assigned count FlowField on Rec, the page triggers the open runs and the row shown are the ones asserted here.
    begin
        Initialize();
        Cell('LIST', 'H2', 'SETALT');
        Observer.Finish();
    end;

    [Test]
    procedure List_OpenView_AssignedFlowField_FalseThenTrue_OpenReads()
    // CLAIM: A List opened with OpenView: when OnFindRecord returns false to '=>' and true without a find to '=><' with an assigned count FlowField on Rec, the page triggers the open runs and the row shown are the ones asserted here.
    begin
        Initialize();
        Cell('LIST', 'I', 'SETALT');
        Observer.Finish();
    end;

    [Test]
    procedure List_OpenView_AssignedFlowField_AlwaysFalse_OpenReads()
    // CLAIM: A List opened with OpenView: when OnFindRecord returns false to every ask with an assigned count FlowField on Rec, the page triggers the open runs and the row shown are the ones asserted here.
    begin
        Initialize();
        Cell('LIST', 'J', 'SETALT');
        Observer.Finish();
    end;

    [Test]
    procedure List_OpenView_CalcFlowField_FindAnswer_OpenReads()
    // CLAIM: A List opened with OpenView: when OnFindRecord returns Rec.Find(Which) to '=>' with a calculated count FlowField on Rec, the page triggers the open runs and the row shown are the ones asserted here.
    begin
        Initialize();
        Cell('LIST', 'A', 'CALCALT');
        Observer.Finish();
    end;

    [Test]
    procedure List_OpenView_CalcFlowField_FindLastThenFalse_OpenReads()
    // CLAIM: A List opened with OpenView: when OnFindRecord runs Rec.FindLast() and returns false to '=>' with a calculated count FlowField on Rec, the page triggers the open runs and the row shown are the ones asserted here.
    begin
        Initialize();
        Cell('LIST', 'F', 'CALCALT');
        Observer.Finish();
    end;

    [Test]
    procedure List_OpenView_CalcFlowField_FindSetAnswer_OpenReads()
    // CLAIM: A List opened with OpenView: when OnFindRecord returns Rec.FindSet() to '=>' with a calculated count FlowField on Rec, the page triggers the open runs and the row shown are the ones asserted here.
    begin
        Initialize();
        Cell('LIST', 'G1', 'CALCALT');
        Observer.Finish();
    end;

    [Test]
    procedure List_OpenView_CalcFlowField_FindPlusAnswer_OpenReads()
    // CLAIM: A List opened with OpenView: when OnFindRecord returns Rec.Find('+') to '=>' with a calculated count FlowField on Rec, the page triggers the open runs and the row shown are the ones asserted here.
    begin
        Initialize();
        Cell('LIST', 'G2', 'CALCALT');
        Observer.Finish();
    end;

    [Test]
    procedure List_OpenView_CalcFlowField_IsR1Answer_OpenReads()
    // CLAIM: A List opened with OpenView: when OnFindRecord returns Rec."No." = 'R1' to '=>' with a calculated count FlowField on Rec, the page triggers the open runs and the row shown are the ones asserted here.
    begin
        Initialize();
        Cell('LIST', 'H1', 'CALCALT');
        Observer.Finish();
    end;

    [Test]
    procedure List_OpenView_CalcFlowField_IsR2Answer_OpenReads()
    // CLAIM: A List opened with OpenView: when OnFindRecord returns Rec."No." = 'R2' to '=>' with a calculated count FlowField on Rec, the page triggers the open runs and the row shown are the ones asserted here.
    begin
        Initialize();
        Cell('LIST', 'H2', 'CALCALT');
        Observer.Finish();
    end;

    [Test]
    procedure List_OpenView_CalcFlowField_FalseThenTrue_OpenReads()
    // CLAIM: A List opened with OpenView: when OnFindRecord returns false to '=>' and true without a find to '=><' with a calculated count FlowField on Rec, the page triggers the open runs and the row shown are the ones asserted here.
    begin
        Initialize();
        Cell('LIST', 'I', 'CALCALT');
        Observer.Finish();
    end;

    [Test]
    procedure List_OpenView_CalcFlowField_AlwaysFalse_OpenReads()
    // CLAIM: A List opened with OpenView: when OnFindRecord returns false to every ask with a calculated count FlowField on Rec, the page triggers the open runs and the row shown are the ones asserted here.
    begin
        Initialize();
        Cell('LIST', 'J', 'CALCALT');
        Observer.Finish();
    end;

    [Test]
    procedure List_OpenView_FlowFilter_FindLastThenFalse_OpenReads()
    // CLAIM: A List opened with OpenView: when OnFindRecord runs Rec.FindLast() and returns false to '=>' with a Date FlowFilter assigned on Rec, the page triggers the open runs and the row shown are the ones asserted here.
    begin
        Initialize();
        Cell('LIST', 'F', 'DATE');
        Observer.Finish();
    end;

    [Test]
    procedure List_OpenView_FlowFilter_FindSetAnswer_OpenReads()
    // CLAIM: A List opened with OpenView: when OnFindRecord returns Rec.FindSet() to '=>' with a Date FlowFilter assigned on Rec, the page triggers the open runs and the row shown are the ones asserted here.
    begin
        Initialize();
        Cell('LIST', 'G1', 'DATE');
        Observer.Finish();
    end;

    [Test]
    procedure List_OpenView_FlowFilter_FindPlusAnswer_OpenReads()
    // CLAIM: A List opened with OpenView: when OnFindRecord returns Rec.Find('+') to '=>' with a Date FlowFilter assigned on Rec, the page triggers the open runs and the row shown are the ones asserted here.
    begin
        Initialize();
        Cell('LIST', 'G2', 'DATE');
        Observer.Finish();
    end;

    [Test]
    procedure List_OpenView_FlowFilter_IsR1Answer_OpenReads()
    // CLAIM: A List opened with OpenView: when OnFindRecord returns Rec."No." = 'R1' to '=>' with a Date FlowFilter assigned on Rec, the page triggers the open runs and the row shown are the ones asserted here.
    begin
        Initialize();
        Cell('LIST', 'H1', 'DATE');
        Observer.Finish();
    end;

    [Test]
    procedure List_OpenView_FlowFilter_IsR2Answer_OpenReads()
    // CLAIM: A List opened with OpenView: when OnFindRecord returns Rec."No." = 'R2' to '=>' with a Date FlowFilter assigned on Rec, the page triggers the open runs and the row shown are the ones asserted here.
    begin
        Initialize();
        Cell('LIST', 'H2', 'DATE');
        Observer.Finish();
    end;

    [Test]
    procedure List_OpenView_FlowFilter_FalseThenTrue_OpenReads()
    // CLAIM: A List opened with OpenView: when OnFindRecord returns false to '=>' and true without a find to '=><' with a Date FlowFilter assigned on Rec, the page triggers the open runs and the row shown are the ones asserted here.
    begin
        Initialize();
        Cell('LIST', 'I', 'DATE');
        Observer.Finish();
    end;

    [Test]
    procedure List_OpenView_FlowFilter_AlwaysFalse_OpenReads()
    // CLAIM: A List opened with OpenView: when OnFindRecord returns false to every ask with a Date FlowFilter assigned on Rec, the page triggers the open runs and the row shown are the ones asserted here.
    begin
        Initialize();
        Cell('LIST', 'J', 'DATE');
        Observer.Finish();
    end;

    [Test]
    procedure TwoParts_OpenView_FalseAnswer_OpenReads()
    // CLAIM: The first of two unlinked ListParts in a Card opened with OpenView: when OnFindRecord returns false without a find to '=>', the page triggers the open runs and the row shown are the ones asserted here.
    begin
        Initialize();
        Cell('TWO', 'B', 'PLAIN');
        Observer.Finish();
    end;

    [Test]
    procedure TwoParts_OpenView_FindLastAnswer_OpenReads()
    // CLAIM: The first of two unlinked ListParts in a Card opened with OpenView: when OnFindRecord returns Rec.FindLast() to '=>', the page triggers the open runs and the row shown are the ones asserted here.
    begin
        Initialize();
        Cell('TWO', 'E', 'PLAIN');
        Observer.Finish();
    end;

    [Test]
    procedure TwoParts_OpenView_AlwaysFalse_OpenReads()
    // CLAIM: The first of two unlinked ListParts in a Card opened with OpenView: when OnFindRecord returns false to every ask, the page triggers the open runs and the row shown are the ones asserted here.
    begin
        Initialize();
        Cell('TWO', 'J', 'PLAIN');
        Observer.Finish();
    end;

    [Test]
    procedure List_OpenView_FalseThenFindLast_OpenReads()
    // CLAIM: A List opened with OpenView: when OnFindRecord returns false to '=>' and Rec.FindLast() to '=><', the page triggers the open runs and the row shown are the ones asserted here.
    begin
        Initialize();
        Cell('LIST', 'K', 'PLAIN');
        Observer.Finish();
    end;

    [Test]
    procedure ListPart_OpenView_FalseThenFindLast_OpenReads()
    // CLAIM: An unlinked ListPart in a Card opened with OpenView: when OnFindRecord returns false to '=>' and Rec.FindLast() to '=><', the page triggers the open runs and the row shown are the ones asserted here.
    begin
        Initialize();
        Cell('PART', 'K', 'PLAIN');
        Observer.Finish();
    end;

    [Test]
    procedure List_OpenView_FalseThenGetR2_OpenReads()
    // CLAIM: A List opened with OpenView: when OnFindRecord returns false to '=>' and runs Rec.Get('R2') and returns true to '=><', the page triggers the open runs and the row shown are the ones asserted here.
    begin
        Initialize();
        Cell('LIST', 'M', 'PLAIN');
        Observer.Finish();
    end;

    [Test]
    procedure ListPart_OpenView_FalseThenGetR2_OpenReads()
    // CLAIM: An unlinked ListPart in a Card opened with OpenView: when OnFindRecord returns false to '=>' and runs Rec.Get('R2') and returns true to '=><', the page triggers the open runs and the row shown are the ones asserted here.
    begin
        Initialize();
        Cell('PART', 'M', 'PLAIN');
        Observer.Finish();
    end;
}
