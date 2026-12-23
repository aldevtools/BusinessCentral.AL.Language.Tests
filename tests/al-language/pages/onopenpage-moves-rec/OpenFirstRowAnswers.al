// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/triggers-auto/page/devenv-onfindrecord-page-trigger
// Scope: in-scope
// Fixtures used: Probe Observer (69160); own objects tables 68277 and 68278, codeunit 68279 (log), pages 68280 - 68283,
//   test codeunit 68284 (writer OFZ)
// local object: the pages' own OnOpenPage, OnFindRecord, OnNextRecord and OnAfterGetRecord are under test; the log must be a
//   SingleInstance codeunit of its own; the tables carry the FlowField, FlowFilter and two-column counted key under test
// Probe: al-runner issue 10481 (follow-up to OpenFirstRowConsumers.al): the whole open read of a List or ListPart whose OnOpenPage
//   left Rec on the first row of its view, for OnFindRecord answers to '=>' other than Rec.Find(Which)'s result.
// Facts: OnFindRecord logs V:<No.>/<id> before it does anything, where <id> is 'assigned' when Rec.SystemId is the Guid the open
//   assigned, 'null' when it is the null Guid and 'other' otherwise; then L:<LinesAlt> in the setalt and calcalt states or
//   D:<Date Filter> in the date state; and F:<Which>=<answer>:<No.> after its answer. OnNextRecord logs
//   N:<steps>=<moved> and returns Rec.Next(Steps); OnAfterGetRecord logs R:<No.>/<id>. On the Which '=>' the answer is, by mode:
//   A Rec.Find(Which); B false, no find; C Rec.Find(Which) then false; D true, no find; E Rec.FindLast(); F Rec.FindLast() then
//   false; G1 Rec.FindSet(); G2 Rec.Find('+'); H1 Rec."No." = 'R1', no find; H2 Rec."No." = 'R2', no find; I false, and '=><'
//   then answers true with no find; J false, and every other ask answers false too. Any other Which gets Rec.Find(Which) (except
//   in I and J). States OnOpenPage leaves after Rec.FindFirst(): plain (nothing); sysid (Rec.SystemId := a new Guid); setalt
//   (Rec.LinesAlt := 7); calcalt (Rec.CalcFields(LinesAlt), a count whose condition column is not the counted table's first key
//   field); date (Rec."Date Filter" := 2030-01-01, a FlowFilter). Every cell opens and closes its page once
//   first, then clears the log and opens it again, and observes 'open'
//   (the log of the open) and 'current' (the row the page or its part shows).
// Control: List_OpenView_FindAnswer_OneAskShowsFirstRow is this file's control. OpenFirstRowConsumers.al,
//   List_OpenView_FirstRow, reads the same rows in the same order; this log adds the SystemId kind of every row read.
// Result (27.5, 28.5 and 29.0 gave the same values): the first OnFindRecord of the open gets '=>' in
//   every cell. An answer of true is not followed by a second ask, and the open reads on from the row OnFindRecord left Rec on:
//   on the first row (A, D, G1, H1) OnNextRecord walks down and R:R1 is logged again; on the last row (E, G2) it asks Next(1),
//   which returns 0, walks up, and the page shows the last row. An answer of false (B, C, F, H2, I) is followed by one more ask,
//   '=><', with Rec on the first row (also after F's FindLast), and then the same reads as A; I's true without a find on '=><'
//   reads the same. J (false to both) reads no row: nothing follows the second ask and the page's 'current' is empty. B to E
//   with an assigned LinesAlt (7) or a calculated one (2) read as in the plain state, and OnFindRecord sees the value on every
//   ask. With the FlowFilter, A to E read as in the plain state and OnFindRecord sees 2030-01-01 on every ask. With an assigned SystemId,
//   OnFindRecord sees it on both asks; after false (B, C) and after E every row read logs 'null', after D the reads of R1 log
//   'assigned'. B and E read the same over the normal table (id 'other'), with OpenEdit, trapped Page.Run, RunModal and in the
//   ListPart, and follow the same pattern with 1, 2, 10 and 20 rows and in the filtered view (R2 to R4). With 20 rows the B cell
//   logs no OnNextRecord between R:R20 and the last R:R01.
// Not measured: A and F to J in the states other than plain (A only with the FlowFilter); modes other than B and E
//   over the normal table, on OpenEdit, Page.Run, RunModal, in the ListPart, with other row counts and in the filtered view; the
//   states other than plain outside OpenView over the temporary table, with other row counts or in the filtered view; page
//   types other than List and ListPart.
// BC versions: 27, 28, 29

table 68277 "LT OFZ Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[10]) { }
        field(2; Name; Text[30]) { }
        field(3; LinesAlt; Integer)
        {
            FieldClass = FlowField;
            CalcFormula = count("LT OFZ Other" where("Alt No." = field("No.")));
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

table 68278 "LT OFZ Other"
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

codeunit 68279 "LT OFZ Log"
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

    procedure IdKind(var Row: Record "LT OFZ Row"): Text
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

    procedure InsertRows(var Row: Record "LT OFZ Row")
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
        Other: Record "LT OFZ Other";
    begin
        Other.Init();
        Other."Row No." := 'X';
        Other."Line No." := LineNo;
        Other."Alt No." := AltNo;
        Other.Insert();
    end;

    // The temporary page's own rows, then as Position.
    procedure FillPositioned(var Row: Record "LT OFZ Row")
    begin
        InsertRows(Row);
        Position(Row);
    end;

    // Rec on the first row of its view (R2 to R4 when filtered), then the state's change.
    procedure Position(var Row: Record "LT OFZ Row")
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

    procedure Find(var Row: Record "LT OFZ Row"; Which: Text): Boolean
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

    local procedure Answer(var Row: Record "LT OFZ Row"; Which: Text): Boolean
    begin
        if Which <> '=>' then begin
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
        end;
        Error('unknown mode %1', Mode);
    end;

    procedure Next(var Row: Record "LT OFZ Row"; Steps: Integer) Moved: Integer
    begin
        Moved := Row.Next(Steps);
        Add('N:' + Format(Steps) + '=' + Format(Moved));
    end;

    procedure AfterGet(var Row: Record "LT OFZ Row")
    begin
        Add('R:' + Row."No." + '/' + IdKind(Row));
    end;
}

page 68280 "LT OFZ List"
{
    PageType = List;
    SourceTable = "LT OFZ Row";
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
        Log: Codeunit "LT OFZ Log";
    begin
        Log.FillPositioned(Rec);
    end;

    trigger OnFindRecord(Which: Text): Boolean
    var
        Log: Codeunit "LT OFZ Log";
    begin
        exit(Log.Find(Rec, Which));
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    var
        Log: Codeunit "LT OFZ Log";
    begin
        exit(Log.Next(Rec, Steps));
    end;

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "LT OFZ Log";
    begin
        Log.AfterGet(Rec);
    end;
}

page 68281 "LT OFZ Real List"
{
    PageType = List;
    SourceTable = "LT OFZ Row";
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
        Log: Codeunit "LT OFZ Log";
    begin
        Log.Position(Rec);
    end;

    trigger OnFindRecord(Which: Text): Boolean
    var
        Log: Codeunit "LT OFZ Log";
    begin
        exit(Log.Find(Rec, Which));
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    var
        Log: Codeunit "LT OFZ Log";
    begin
        exit(Log.Next(Rec, Steps));
    end;

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "LT OFZ Log";
    begin
        Log.AfterGet(Rec);
    end;
}

page 68282 "LT OFZ Part"
{
    PageType = ListPart;
    SourceTable = "LT OFZ Row";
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
        Log: Codeunit "LT OFZ Log";
    begin
        Log.FillPositioned(Rec);
    end;

    trigger OnFindRecord(Which: Text): Boolean
    var
        Log: Codeunit "LT OFZ Log";
    begin
        exit(Log.Find(Rec, Which));
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    var
        Log: Codeunit "LT OFZ Log";
    begin
        exit(Log.Next(Rec, Steps));
    end;

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "LT OFZ Log";
    begin
        Log.AfterGet(Rec);
    end;
}

page 68283 "LT OFZ Host"
{
    PageType = Card;
    SourceTable = "LT OFZ Row";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(HostNoCtl; Rec."No.") { ApplicationArea = All; }
            part(Lines; "LT OFZ Part") { ApplicationArea = All; }
        }
    }

    trigger OnOpenPage()
    begin
        Rec.Init();
        Rec."No." := 'H';
        Rec.Insert();
    end;
}

codeunit 68284 "LT OFZ Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT OFZ Log";

    // The rows of the temporary pages are their own (each fills them in OnOpenPage); the normal tables' are deleted.
    local procedure Initialize()
    var
        Row: Record "LT OFZ Row";
        Other: Record "LT OFZ Other";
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
    local procedure TryOpenList(var P: TestPage "LT OFZ List"; Edit: Boolean)
    begin
        if Edit then
            P.OpenEdit()
        else
            P.OpenView();
    end;

    [TryFunction]
    local procedure TryCurrentList(var P: TestPage "LT OFZ List"; var Value: Text)
    begin
        Value := P.NoCtl.Value();
    end;

    [TryFunction]
    local procedure TryCloseList(var P: TestPage "LT OFZ List")
    begin
        P.Close();
    end;

    local procedure ReadAndCloseList(var P: TestPage "LT OFZ List")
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
        P: TestPage "LT OFZ List";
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
    local procedure TryOpenReal(var P: TestPage "LT OFZ Real List")
    begin
        P.OpenView();
    end;

    [TryFunction]
    local procedure TryCurrentReal(var P: TestPage "LT OFZ Real List"; var Value: Text)
    begin
        Value := P.NoCtl.Value();
    end;

    [TryFunction]
    local procedure TryCloseReal(var P: TestPage "LT OFZ Real List")
    begin
        P.Close();
    end;

    local procedure ReadAndCloseReal(var P: TestPage "LT OFZ Real List")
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
        P: TestPage "LT OFZ Real List";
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
    local procedure TryOpenHost(var P: TestPage "LT OFZ Host")
    begin
        P.OpenView();
    end;

    [TryFunction]
    local procedure TryCurrentHost(var P: TestPage "LT OFZ Host"; var Value: Text)
    begin
        Value := P.Lines.NoCtl.Value();
    end;

    [TryFunction]
    local procedure TryCloseHost(var P: TestPage "LT OFZ Host")
    begin
        P.Close();
    end;

    local procedure ReadAndCloseHost(var P: TestPage "LT OFZ Host")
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
        P: TestPage "LT OFZ Host";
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
        Page.Run(Page::"LT OFZ List");
    end;

    [TryFunction]
    local procedure TryRunModal()
    begin
        Page.RunModal(Page::"LT OFZ List");
    end;

    local procedure WarmList()
    var
        P: TestPage "LT OFZ List";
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
        P: TestPage "LT OFZ List";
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
    procedure ListModalHandler(var P: TestPage "LT OFZ List")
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

    [Test]
    procedure List_OpenView_FindAnswer_OneAskShowsFirstRow()
    // CLAIM: A List opened with OpenView: when OnFindRecord returns Rec.Find(Which) to '=>', the open does not ask again and shows the first row.
    begin
        Initialize();
        Arrange('A', 'PLAIN', 3, false);
        ObserveList(false);
        Observer.Expect('open', 'V:R1/null;F:=>=Yes:R1;R:R1/null;N:1=1;R:R2/null;N:1=1;R:R3/null;N:1=0;R:R1/null;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Verify();
    end;

    [Test]
    procedure List_OpenView_FalseAnswer_AsksAgainShowsFirstRow()
    // CLAIM: A List opened with OpenView: when OnFindRecord returns false without a find to '=>', the open asks again with '=><' and shows the first row.
    begin
        Initialize();
        Arrange('B', 'PLAIN', 3, false);
        ObserveList(false);
        Observer.Expect('open', 'V:R1/null;F:=>=No:R1;V:R1/null;F:=><=Yes:R1;R:R1/null;N:1=1;R:R2/null;N:1=1;R:R3/null;N:1=0;R:R1/null;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Verify();
    end;

    [Test]
    procedure List_OpenView_FindThenFalse_AsksAgainShowsFirstRow()
    // CLAIM: A List opened with OpenView: when OnFindRecord runs Rec.Find(Which) and returns false to '=>', the open asks again with '=><' and shows the first row.
    begin
        Initialize();
        Arrange('C', 'PLAIN', 3, false);
        ObserveList(false);
        Observer.Expect('open', 'V:R1/null;F:=>=No:R1;V:R1/null;F:=><=Yes:R1;R:R1/null;N:1=1;R:R2/null;N:1=1;R:R3/null;N:1=0;R:R1/null;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Verify();
    end;

    [Test]
    procedure List_OpenView_TrueWithoutFind_OneAskShowsFirstRow()
    // CLAIM: A List opened with OpenView: when OnFindRecord returns true without a find to '=>', the open does not ask again and shows the first row.
    begin
        Initialize();
        Arrange('D', 'PLAIN', 3, false);
        ObserveList(false);
        Observer.Expect('open', 'V:R1/null;F:=>=Yes:R1;R:R1/null;N:1=1;R:R2/null;N:1=1;R:R3/null;N:1=0;R:R1/null;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Verify();
    end;

    [Test]
    procedure List_OpenView_FindLastAnswer_OneAskShowsLastRow()
    // CLAIM: A List opened with OpenView: when OnFindRecord returns Rec.FindLast() to '=>', the open does not ask again and shows the last row.
    begin
        Initialize();
        Arrange('E', 'PLAIN', 3, false);
        ObserveList(false);
        Observer.Expect('open', 'V:R1/null;F:=>=Yes:R3;R:R3/null;N:1=0;N:-1=-1;R:R2/null;N:-1=-1;R:R1/null;N:-1=0;');
        Observer.Expect('current', 'R3');
        Observer.Verify();
    end;

    [Test]
    procedure List_OpenView_FindLastThenFalse_AsksAgainShowsFirstRow()
    // CLAIM: A List opened with OpenView: when OnFindRecord runs Rec.FindLast() and returns false to '=>', the open asks again with '=><' and shows the first row.
    begin
        Initialize();
        Arrange('F', 'PLAIN', 3, false);
        ObserveList(false);
        Observer.Expect('open', 'V:R1/null;F:=>=No:R3;V:R1/null;F:=><=Yes:R1;R:R1/null;N:1=1;R:R2/null;N:1=1;R:R3/null;N:1=0;R:R1/null;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Verify();
    end;

    [Test]
    procedure List_OpenView_FindSetAnswer_OneAskShowsFirstRow()
    // CLAIM: A List opened with OpenView: when OnFindRecord returns Rec.FindSet() to '=>', the open does not ask again and shows the first row.
    begin
        Initialize();
        Arrange('G1', 'PLAIN', 3, false);
        ObserveList(false);
        Observer.Expect('open', 'V:R1/null;F:=>=Yes:R1;R:R1/null;N:1=1;R:R2/null;N:1=1;R:R3/null;N:1=0;R:R1/null;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Verify();
    end;

    [Test]
    procedure List_OpenView_FindPlusAnswer_OneAskShowsLastRow()
    // CLAIM: A List opened with OpenView: when OnFindRecord returns Rec.Find('+') to '=>', the open does not ask again and shows the last row.
    begin
        Initialize();
        Arrange('G2', 'PLAIN', 3, false);
        ObserveList(false);
        Observer.Expect('open', 'V:R1/null;F:=>=Yes:R3;R:R3/null;N:1=0;N:-1=-1;R:R2/null;N:-1=-1;R:R1/null;N:-1=0;');
        Observer.Expect('current', 'R3');
        Observer.Verify();
    end;

    [Test]
    procedure List_OpenView_TrueComparison_OneAskShowsFirstRow()
    // CLAIM: A List opened with OpenView: when OnFindRecord returns Rec."No." = 'R1' to '=>', the open does not ask again and shows the first row.
    begin
        Initialize();
        Arrange('H1', 'PLAIN', 3, false);
        ObserveList(false);
        Observer.Expect('open', 'V:R1/null;F:=>=Yes:R1;R:R1/null;N:1=1;R:R2/null;N:1=1;R:R3/null;N:1=0;R:R1/null;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Verify();
    end;

    [Test]
    procedure List_OpenView_FalseComparison_AsksAgainShowsFirstRow()
    // CLAIM: A List opened with OpenView: when OnFindRecord returns Rec."No." = 'R2' to '=>', the open asks again with '=><' and shows the first row.
    begin
        Initialize();
        Arrange('H2', 'PLAIN', 3, false);
        ObserveList(false);
        Observer.Expect('open', 'V:R1/null;F:=>=No:R1;V:R1/null;F:=><=Yes:R1;R:R1/null;N:1=1;R:R2/null;N:1=1;R:R3/null;N:1=0;R:R1/null;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Verify();
    end;

    [Test]
    procedure List_OpenView_FalseThenTrueWithoutFind_AsksAgainShowsFirstRow()
    // CLAIM: A List opened with OpenView: when OnFindRecord returns false to '=>' and true without a find to '=><', the open asks again with '=><' and shows the first row.
    begin
        Initialize();
        Arrange('I', 'PLAIN', 3, false);
        ObserveList(false);
        Observer.Expect('open', 'V:R1/null;F:=>=No:R1;V:R1/null;F:=><=Yes:R1;R:R1/null;N:1=1;R:R2/null;N:1=1;R:R3/null;N:1=0;R:R1/null;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Verify();
    end;

    [Test]
    procedure List_OpenView_AlwaysFalse_AsksTwiceShowsNoRow()
    // CLAIM: A List opened with OpenView: when OnFindRecord returns false to '=>' and to every other ask, the open asks again with '=><' and shows no row.
    begin
        Initialize();
        Arrange('J', 'PLAIN', 3, false);
        ObserveList(false);
        Observer.Expect('open', 'V:R1/null;F:=>=No:R1;V:R1/null;F:=><=No:R1;');
        Observer.Expect('current', '');
        Observer.Verify();
    end;

    [Test]
    procedure List_OpenView_AssignedSystemIdFalseAnswer_AsksAgainShowsFirstRow()
    // CLAIM: A List opened with OpenView: when OnFindRecord returns false without a find to '=>' with an assigned SystemId on Rec, the open asks again with '=><' and shows the first row.
    begin
        Initialize();
        Arrange('B', 'SYSID', 3, false);
        ObserveList(false);
        Observer.Expect('open', 'V:R1/assigned;F:=>=No:R1;V:R1/assigned;F:=><=Yes:R1;R:R1/null;N:1=1;R:R2/null;N:1=1;R:R3/null;N:1=0;R:R1/null;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Verify();
    end;

    [Test]
    procedure List_OpenView_AssignedSystemIdFindThenFalse_AsksAgainShowsFirstRow()
    // CLAIM: A List opened with OpenView: when OnFindRecord runs Rec.Find(Which) and returns false to '=>' with an assigned SystemId on Rec, the open asks again with '=><' and shows the first row.
    begin
        Initialize();
        Arrange('C', 'SYSID', 3, false);
        ObserveList(false);
        Observer.Expect('open', 'V:R1/assigned;F:=>=No:R1;V:R1/assigned;F:=><=Yes:R1;R:R1/null;N:1=1;R:R2/null;N:1=1;R:R3/null;N:1=0;R:R1/null;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Verify();
    end;

    [Test]
    procedure List_OpenView_AssignedSystemIdTrueWithoutFind_OneAskShowsFirstRow()
    // CLAIM: A List opened with OpenView: when OnFindRecord returns true without a find to '=>' with an assigned SystemId on Rec, the open does not ask again and shows the first row.
    begin
        Initialize();
        Arrange('D', 'SYSID', 3, false);
        ObserveList(false);
        Observer.Expect('open', 'V:R1/assigned;F:=>=Yes:R1;R:R1/assigned;N:1=1;R:R2/null;N:1=1;R:R3/null;N:1=0;R:R1/assigned;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Verify();
    end;

    [Test]
    procedure List_OpenView_AssignedSystemIdFindLastAnswer_OneAskShowsLastRow()
    // CLAIM: A List opened with OpenView: when OnFindRecord returns Rec.FindLast() to '=>' with an assigned SystemId on Rec, the open does not ask again and shows the last row.
    begin
        Initialize();
        Arrange('E', 'SYSID', 3, false);
        ObserveList(false);
        Observer.Expect('open', 'V:R1/assigned;F:=>=Yes:R3;R:R3/null;N:1=0;N:-1=-1;R:R2/null;N:-1=-1;R:R1/null;N:-1=0;');
        Observer.Expect('current', 'R3');
        Observer.Verify();
    end;

    [Test]
    procedure List_OpenView_AssignedFlowFieldFalseAnswer_AsksAgainShowsFirstRow()
    // CLAIM: A List opened with OpenView: when OnFindRecord returns false without a find to '=>' with an assigned count FlowField on Rec, the open asks again with '=><' and shows the first row.
    begin
        Initialize();
        Arrange('B', 'SETALT', 3, false);
        ObserveList(false);
        Observer.Expect('open', 'V:R1/null;L:7;F:=>=No:R1;V:R1/null;L:7;F:=><=Yes:R1;R:R1/null;N:1=1;R:R2/null;N:1=1;R:R3/null;N:1=0;R:R1/null;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Verify();
    end;

    [Test]
    procedure List_OpenView_AssignedFlowFieldFindThenFalse_AsksAgainShowsFirstRow()
    // CLAIM: A List opened with OpenView: when OnFindRecord runs Rec.Find(Which) and returns false to '=>' with an assigned count FlowField on Rec, the open asks again with '=><' and shows the first row.
    begin
        Initialize();
        Arrange('C', 'SETALT', 3, false);
        ObserveList(false);
        Observer.Expect('open', 'V:R1/null;L:7;F:=>=No:R1;V:R1/null;L:7;F:=><=Yes:R1;R:R1/null;N:1=1;R:R2/null;N:1=1;R:R3/null;N:1=0;R:R1/null;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Verify();
    end;

    [Test]
    procedure List_OpenView_AssignedFlowFieldTrueWithoutFind_OneAskShowsFirstRow()
    // CLAIM: A List opened with OpenView: when OnFindRecord returns true without a find to '=>' with an assigned count FlowField on Rec, the open does not ask again and shows the first row.
    begin
        Initialize();
        Arrange('D', 'SETALT', 3, false);
        ObserveList(false);
        Observer.Expect('open', 'V:R1/null;L:7;F:=>=Yes:R1;R:R1/null;N:1=1;R:R2/null;N:1=1;R:R3/null;N:1=0;R:R1/null;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Verify();
    end;

    [Test]
    procedure List_OpenView_AssignedFlowFieldFindLastAnswer_OneAskShowsLastRow()
    // CLAIM: A List opened with OpenView: when OnFindRecord returns Rec.FindLast() to '=>' with an assigned count FlowField on Rec, the open does not ask again and shows the last row.
    begin
        Initialize();
        Arrange('E', 'SETALT', 3, false);
        ObserveList(false);
        Observer.Expect('open', 'V:R1/null;L:7;F:=>=Yes:R3;R:R3/null;N:1=0;N:-1=-1;R:R2/null;N:-1=-1;R:R1/null;N:-1=0;');
        Observer.Expect('current', 'R3');
        Observer.Verify();
    end;

    [Test]
    procedure List_OpenView_CalcFlowFieldFalseAnswer_AsksAgainShowsFirstRow()
    // CLAIM: A List opened with OpenView: when OnFindRecord returns false without a find to '=>' with a calculated count FlowField on Rec, the open asks again with '=><' and shows the first row.
    begin
        Initialize();
        Arrange('B', 'CALCALT', 3, false);
        ObserveList(false);
        Observer.Expect('open', 'V:R1/null;L:2;F:=>=No:R1;V:R1/null;L:2;F:=><=Yes:R1;R:R1/null;N:1=1;R:R2/null;N:1=1;R:R3/null;N:1=0;R:R1/null;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Verify();
    end;

    [Test]
    procedure List_OpenView_CalcFlowFieldFindThenFalse_AsksAgainShowsFirstRow()
    // CLAIM: A List opened with OpenView: when OnFindRecord runs Rec.Find(Which) and returns false to '=>' with a calculated count FlowField on Rec, the open asks again with '=><' and shows the first row.
    begin
        Initialize();
        Arrange('C', 'CALCALT', 3, false);
        ObserveList(false);
        Observer.Expect('open', 'V:R1/null;L:2;F:=>=No:R1;V:R1/null;L:2;F:=><=Yes:R1;R:R1/null;N:1=1;R:R2/null;N:1=1;R:R3/null;N:1=0;R:R1/null;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Verify();
    end;

    [Test]
    procedure List_OpenView_CalcFlowFieldTrueWithoutFind_OneAskShowsFirstRow()
    // CLAIM: A List opened with OpenView: when OnFindRecord returns true without a find to '=>' with a calculated count FlowField on Rec, the open does not ask again and shows the first row.
    begin
        Initialize();
        Arrange('D', 'CALCALT', 3, false);
        ObserveList(false);
        Observer.Expect('open', 'V:R1/null;L:2;F:=>=Yes:R1;R:R1/null;N:1=1;R:R2/null;N:1=1;R:R3/null;N:1=0;R:R1/null;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Verify();
    end;

    [Test]
    procedure List_OpenView_CalcFlowFieldFindLastAnswer_OneAskShowsLastRow()
    // CLAIM: A List opened with OpenView: when OnFindRecord returns Rec.FindLast() to '=>' with a calculated count FlowField on Rec, the open does not ask again and shows the last row.
    begin
        Initialize();
        Arrange('E', 'CALCALT', 3, false);
        ObserveList(false);
        Observer.Expect('open', 'V:R1/null;L:2;F:=>=Yes:R3;R:R3/null;N:1=0;N:-1=-1;R:R2/null;N:-1=-1;R:R1/null;N:-1=0;');
        Observer.Expect('current', 'R3');
        Observer.Verify();
    end;

    [Test]
    procedure List_OpenView_FlowFilterFindThenFalse_AsksAgainShowsFirstRow()
    // CLAIM: A List opened with OpenView: when OnFindRecord runs Rec.Find(Which) and returns false to '=>' with a Date FlowFilter assigned on Rec, the open asks again with '=><' and shows the first row.
    begin
        Initialize();
        Arrange('C', 'DATE', 3, false);
        ObserveList(false);
        Observer.Expect('open', 'V:R1/null;D:2030-01-01;F:=>=No:R1;V:R1/null;D:2030-01-01;F:=><=Yes:R1;R:R1/null;N:1=1;R:R2/null;N:1=1;R:R3/null;N:1=0;R:R1/null;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Verify();
    end;

    [Test]
    procedure List_OpenView_FlowFilterTrueWithoutFind_OneAskShowsFirstRow()
    // CLAIM: A List opened with OpenView: when OnFindRecord returns true without a find to '=>' with a Date FlowFilter assigned on Rec, the open does not ask again and shows the first row.
    begin
        Initialize();
        Arrange('D', 'DATE', 3, false);
        ObserveList(false);
        Observer.Expect('open', 'V:R1/null;D:2030-01-01;F:=>=Yes:R1;R:R1/null;N:1=1;R:R2/null;N:1=1;R:R3/null;N:1=0;R:R1/null;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Verify();
    end;

    [Test]
    procedure List_OpenView_FlowFilterFindLastAnswer_OneAskShowsLastRow()
    // CLAIM: A List opened with OpenView: when OnFindRecord returns Rec.FindLast() to '=>' with a Date FlowFilter assigned on Rec, the open does not ask again and shows the last row.
    begin
        Initialize();
        Arrange('E', 'DATE', 3, false);
        ObserveList(false);
        Observer.Expect('open', 'V:R1/null;D:2030-01-01;F:=>=Yes:R3;R:R3/null;N:1=0;N:-1=-1;R:R2/null;N:-1=-1;R:R1/null;N:-1=0;');
        Observer.Expect('current', 'R3');
        Observer.Verify();
    end;

    [Test]
    procedure List_OpenView_FlowFilterFindAnswer_OneAskShowsFirstRow()
    // CLAIM: A List opened with OpenView: when OnFindRecord returns Rec.Find(Which) to '=>' with a Date FlowFilter assigned on Rec, the open does not ask again and shows the first row.
    begin
        Initialize();
        Arrange('A', 'DATE', 3, false);
        ObserveList(false);
        Observer.Expect('open', 'V:R1/null;D:2030-01-01;F:=>=Yes:R1;R:R1/null;N:1=1;R:R2/null;N:1=1;R:R3/null;N:1=0;R:R1/null;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Verify();
    end;

    [Test]
    procedure List_OpenView_FlowFilterFalseAnswer_AsksAgainShowsFirstRow()
    // CLAIM: A List opened with OpenView: when OnFindRecord returns false without a find to '=>' with a Date FlowFilter assigned on Rec, the open asks again with '=><' and shows the first row.
    begin
        Initialize();
        Arrange('B', 'DATE', 3, false);
        ObserveList(false);
        Observer.Expect('open', 'V:R1/null;D:2030-01-01;F:=>=No:R1;V:R1/null;D:2030-01-01;F:=><=Yes:R1;R:R1/null;N:1=1;R:R2/null;N:1=1;R:R3/null;N:1=0;R:R1/null;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Verify();
    end;

    [Test]
    procedure RealList_OpenView_FalseAnswer_AsksAgainShowsFirstRow()
    // CLAIM: A List over a normal table opened with OpenView: when OnFindRecord returns false without a find to '=>', the open asks again with '=><' and shows the first row.
    var
        Row: Record "LT OFZ Row";
    begin
        Initialize();
        Arrange('B', 'PLAIN', 3, false);
        Log.InsertRows(Row);
        ObserveReal();
        Observer.Expect('open', 'V:R1/other;F:=>=No:R1;V:R1/other;F:=><=Yes:R1;R:R1/other;N:1=1;R:R2/other;N:1=1;R:R3/other;N:1=0;R:R1/other;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Verify();
    end;

    [Test]
    procedure RealList_OpenView_FindLastAnswer_OneAskShowsLastRow()
    // CLAIM: A List over a normal table opened with OpenView: when OnFindRecord returns Rec.FindLast() to '=>', the open does not ask again and shows the last row.
    var
        Row: Record "LT OFZ Row";
    begin
        Initialize();
        Arrange('E', 'PLAIN', 3, false);
        Log.InsertRows(Row);
        ObserveReal();
        Observer.Expect('open', 'V:R1/other;F:=>=Yes:R3;R:R3/other;N:1=0;N:-1=-1;R:R2/other;N:-1=-1;R:R1/other;N:-1=0;');
        Observer.Expect('current', 'R3');
        Observer.Verify();
    end;

    [Test]
    procedure List_OpenEdit_FalseAnswer_AsksAgainShowsFirstRow()
    // CLAIM: A List opened with OpenEdit: when OnFindRecord returns false without a find to '=>', the open asks again with '=><' and shows the first row.
    begin
        Initialize();
        Arrange('B', 'PLAIN', 3, false);
        ObserveList(true);
        Observer.Expect('open', 'V:R1/null;F:=>=No:R1;V:R1/null;F:=><=Yes:R1;R:R1/null;N:1=1;R:R2/null;N:1=1;R:R3/null;N:1=0;R:R1/null;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Verify();
    end;

    [Test]
    procedure List_OpenEdit_FindLastAnswer_OneAskShowsLastRow()
    // CLAIM: A List opened with OpenEdit: when OnFindRecord returns Rec.FindLast() to '=>', the open does not ask again and shows the last row.
    begin
        Initialize();
        Arrange('E', 'PLAIN', 3, false);
        ObserveList(true);
        Observer.Expect('open', 'V:R1/null;F:=>=Yes:R3;R:R3/null;N:1=0;N:-1=-1;R:R2/null;N:-1=-1;R:R1/null;N:-1=0;');
        Observer.Expect('current', 'R3');
        Observer.Verify();
    end;

    [Test]
    procedure List_Run_FalseAnswer_AsksAgainShowsFirstRow()
    // CLAIM: A List run with Page.Run behind Trap: when OnFindRecord returns false without a find to '=>', the open asks again with '=><' and shows the first row.
    begin
        Initialize();
        Arrange('B', 'PLAIN', 3, false);
        ObserveRun();
        Observer.Expect('open', 'V:R1/null;F:=>=No:R1;V:R1/null;F:=><=Yes:R1;R:R1/null;N:1=1;R:R2/null;N:1=1;R:R3/null;N:1=0;R:R1/null;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Verify();
    end;

    [Test]
    procedure List_Run_FindLastAnswer_OneAskShowsLastRow()
    // CLAIM: A List run with Page.Run behind Trap: when OnFindRecord returns Rec.FindLast() to '=>', the open does not ask again and shows the last row.
    begin
        Initialize();
        Arrange('E', 'PLAIN', 3, false);
        ObserveRun();
        Observer.Expect('open', 'V:R1/null;F:=>=Yes:R3;R:R3/null;N:1=0;N:-1=-1;R:R2/null;N:-1=-1;R:R1/null;N:-1=0;');
        Observer.Expect('current', 'R3');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ListModalHandler')]
    procedure List_RunModal_FalseAnswer_AsksAgainShowsFirstRow()
    // CLAIM: A List run with Page.RunModal: when OnFindRecord returns false without a find to '=>', the open asks again with '=><' and shows the first row.
    begin
        Initialize();
        Arrange('B', 'PLAIN', 3, false);
        ObserveRunModal();
        Observer.Expect('open', 'V:R1/null;F:=>=No:R1;V:R1/null;F:=><=Yes:R1;R:R1/null;N:1=1;R:R2/null;N:1=1;R:R3/null;N:1=0;R:R1/null;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ListModalHandler')]
    procedure List_RunModal_FindLastAnswer_OneAskShowsLastRow()
    // CLAIM: A List run with Page.RunModal: when OnFindRecord returns Rec.FindLast() to '=>', the open does not ask again and shows the last row.
    begin
        Initialize();
        Arrange('E', 'PLAIN', 3, false);
        ObserveRunModal();
        Observer.Expect('open', 'V:R1/null;F:=>=Yes:R3;R:R3/null;N:1=0;N:-1=-1;R:R2/null;N:-1=-1;R:R1/null;N:-1=0;');
        Observer.Expect('current', 'R3');
        Observer.Verify();
    end;

    [Test]
    procedure ListPart_OpenView_FalseAnswer_AsksAgainShowsFirstRow()
    // CLAIM: An unlinked ListPart in a Card opened with OpenView: when OnFindRecord returns false without a find to '=>', the open asks again with '=><' and shows the first row.
    begin
        Initialize();
        Arrange('B', 'PLAIN', 3, false);
        ObserveHost();
        Observer.Expect('open', 'V:R1/null;F:=>=No:R1;V:R1/null;F:=><=Yes:R1;R:R1/null;N:1=1;R:R2/null;N:1=1;R:R3/null;N:1=0;R:R1/null;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Verify();
    end;

    [Test]
    procedure ListPart_OpenView_FindLastAnswer_OneAskShowsLastRow()
    // CLAIM: An unlinked ListPart in a Card opened with OpenView: when OnFindRecord returns Rec.FindLast() to '=>', the open does not ask again and shows the last row.
    begin
        Initialize();
        Arrange('E', 'PLAIN', 3, false);
        ObserveHost();
        Observer.Expect('open', 'V:R1/null;F:=>=Yes:R3;R:R3/null;N:1=0;N:-1=-1;R:R2/null;N:-1=-1;R:R1/null;N:-1=0;');
        Observer.Expect('current', 'R3');
        Observer.Verify();
    end;

    [Test]
    procedure List_OpenView_1RowFalseAnswer_AsksAgainShowsOnlyRow()
    // CLAIM: A List opened with OpenView: when OnFindRecord returns false without a find to '=>' over 1 row, the open asks again with '=><' and shows the only row.
    begin
        Initialize();
        Arrange('B', 'PLAIN', 1, false);
        ObserveList(false);
        Observer.Expect('open', 'V:R1/null;F:=>=No:R1;V:R1/null;F:=><=Yes:R1;R:R1/null;N:1=0;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Verify();
    end;

    [Test]
    procedure List_OpenView_1RowFindLastAnswer_OneAskShowsOnlyRow()
    // CLAIM: A List opened with OpenView: when OnFindRecord returns Rec.FindLast() to '=>' over 1 row, the open does not ask again and shows the only row.
    begin
        Initialize();
        Arrange('E', 'PLAIN', 1, false);
        ObserveList(false);
        Observer.Expect('open', 'V:R1/null;F:=>=Yes:R1;R:R1/null;N:1=0;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Verify();
    end;

    [Test]
    procedure List_OpenView_2RowsFalseAnswer_AsksAgainShowsFirstRow()
    // CLAIM: A List opened with OpenView: when OnFindRecord returns false without a find to '=>' over 2 rows, the open asks again with '=><' and shows the first row.
    begin
        Initialize();
        Arrange('B', 'PLAIN', 2, false);
        ObserveList(false);
        Observer.Expect('open', 'V:R1/null;F:=>=No:R1;V:R1/null;F:=><=Yes:R1;R:R1/null;N:1=1;R:R2/null;N:1=0;R:R1/null;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Verify();
    end;

    [Test]
    procedure List_OpenView_2RowsFindLastAnswer_OneAskShowsLastRow()
    // CLAIM: A List opened with OpenView: when OnFindRecord returns Rec.FindLast() to '=>' over 2 rows, the open does not ask again and shows the last row.
    begin
        Initialize();
        Arrange('E', 'PLAIN', 2, false);
        ObserveList(false);
        Observer.Expect('open', 'V:R1/null;F:=>=Yes:R2;R:R2/null;N:1=0;N:-1=-1;R:R1/null;N:-1=0;');
        Observer.Expect('current', 'R2');
        Observer.Verify();
    end;

    [Test]
    procedure List_OpenView_10RowsFalseAnswer_AsksAgainShowsFirstRow()
    // CLAIM: A List opened with OpenView: when OnFindRecord returns false without a find to '=>' over 10 rows, the open asks again with '=><' and shows the first row.
    begin
        Initialize();
        Arrange('B', 'PLAIN', 10, false);
        ObserveList(false);
        Observer.Expect('open', 'V:R01/null;F:=>=No:R01;V:R01/null;F:=><=Yes:R01;R:R01/null;N:1=1;R:R02/null;N:1=1;R:R03/null;N:1=1;R:R04/null;N:1=1;R:R05/null;N:1=1;R:R06/null;N:1=1;R:R07/null;N:1=1;R:R08/null;N:1=1;R:R09/null;N:1=1;R:R10/null;N:1=0;R:R01/null;N:-1=0;');
        Observer.Expect('current', 'R01');
        Observer.Verify();
    end;

    [Test]
    procedure List_OpenView_10RowsFindLastAnswer_OneAskShowsLastRow()
    // CLAIM: A List opened with OpenView: when OnFindRecord returns Rec.FindLast() to '=>' over 10 rows, the open does not ask again and shows the last row.
    begin
        Initialize();
        Arrange('E', 'PLAIN', 10, false);
        ObserveList(false);
        Observer.Expect('open', 'V:R01/null;F:=>=Yes:R10;R:R10/null;N:1=0;N:-1=-1;R:R09/null;N:-1=-1;R:R08/null;N:-1=-1;R:R07/null;N:-1=-1;R:R06/null;N:-1=-1;R:R05/null;N:-1=-1;R:R04/null;N:-1=-1;R:R03/null;N:-1=-1;R:R02/null;N:-1=-1;R:R01/null;N:-1=0;');
        Observer.Expect('current', 'R10');
        Observer.Verify();
    end;

    [Test]
    procedure List_OpenView_20RowsFalseAnswer_AsksAgainShowsFirstRow()
    // CLAIM: A List opened with OpenView: when OnFindRecord returns false without a find to '=>' over 20 rows, the open asks again with '=><' and shows the first row.
    begin
        Initialize();
        Arrange('B', 'PLAIN', 20, false);
        ObserveList(false);
        Observer.Expect('open', 'V:R01/null;F:=>=No:R01;V:R01/null;F:=><=Yes:R01;R:R01/null;N:1=1;R:R02/null;N:1=1;R:R03/null;N:1=1;R:R04/null;N:1=1;R:R05/null;N:1=1;R:R06/null;N:1=1;R:R07/null;N:1=1;R:R08/null;N:1=1;R:R09/null;N:1=1;R:R10/null;N:1=1;R:R11/null;N:1=1;R:R12/null;N:1=1;R:R13/null;N:1=1;R:R14/null;N:1=1;R:R15/null;N:1=1;R:R16/null;N:1=1;R:R17/null;N:1=1;R:R18/null;N:1=1;R:R19/null;N:1=1;R:R20/null;R:R01/null;N:-1=0;');
        Observer.Expect('current', 'R01');
        Observer.Verify();
    end;

    [Test]
    procedure List_OpenView_20RowsFindLastAnswer_OneAskShowsLastRow()
    // CLAIM: A List opened with OpenView: when OnFindRecord returns Rec.FindLast() to '=>' over 20 rows, the open does not ask again and shows the last row.
    begin
        Initialize();
        Arrange('E', 'PLAIN', 20, false);
        ObserveList(false);
        Observer.Expect('open', 'V:R01/null;F:=>=Yes:R20;R:R20/null;N:1=0;N:-1=-1;R:R19/null;N:-1=-1;R:R18/null;N:-1=-1;R:R17/null;N:-1=-1;R:R16/null;N:-1=-1;R:R15/null;N:-1=-1;R:R14/null;N:-1=-1;R:R13/null;N:-1=-1;R:R12/null;N:-1=-1;R:R11/null;N:-1=-1;R:R10/null;N:-1=-1;R:R09/null;N:-1=-1;R:R08/null;N:-1=-1;R:R07/null;N:-1=-1;R:R06/null;N:-1=-1;R:R05/null;N:-1=-1;R:R04/null;N:-1=-1;R:R03/null;N:-1=-1;R:R02/null;N:-1=-1;R:R01/null;N:-1=0;');
        Observer.Expect('current', 'R20');
        Observer.Verify();
    end;

    [Test]
    procedure List_OpenView_FilteredViewFalseAnswer_AsksAgainShowsFirstFilteredRow()
    // CLAIM: A List opened with OpenView: when OnFindRecord returns false without a find to '=>' over a filtered view, the open asks again with '=><' and shows the first row of the view.
    begin
        Initialize();
        Arrange('B', 'PLAIN', 5, true);
        ObserveList(false);
        Observer.Expect('open', 'V:R2/null;F:=>=No:R2;V:R2/null;F:=><=Yes:R2;R:R2/null;N:1=1;R:R3/null;N:1=1;R:R4/null;N:1=0;R:R2/null;N:-1=0;');
        Observer.Expect('current', 'R2');
        Observer.Verify();
    end;

    [Test]
    procedure List_OpenView_FilteredViewFindLastAnswer_OneAskShowsLastFilteredRow()
    // CLAIM: A List opened with OpenView: when OnFindRecord returns Rec.FindLast() to '=>' over a filtered view, the open does not ask again and shows the last row of the view.
    begin
        Initialize();
        Arrange('E', 'PLAIN', 5, true);
        ObserveList(false);
        Observer.Expect('open', 'V:R2/null;F:=>=Yes:R4;R:R4/null;N:1=0;N:-1=-1;R:R3/null;N:-1=-1;R:R2/null;N:-1=0;');
        Observer.Expect('current', 'R4');
        Observer.Verify();
    end;
}
