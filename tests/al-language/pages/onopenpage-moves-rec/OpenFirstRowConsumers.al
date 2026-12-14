// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/triggers-auto/page/devenv-onfindrecord-page-trigger
// Scope: in-scope
// Fixtures used: Probe Observer (69160); own objects tables 67452 and 67453, codeunit 67454 (log), pages 67455 - 67458, test
//   codeunit 67459 (writer OFY)
// local object: the pages' own OnOpenPage, OnFindRecord, OnNextRecord and OnAfterGetRecord are under test; the log must be a
//   SingleInstance codeunit of its own
// Probe: al-runner issue 10481 (PR 10506, review round 15, HIGH 3): what the first OnFindRecord of a List opened on its first row
//   reads of Rec before its Find, when OnOpenPage left a calculated or assigned FlowField or an assigned SystemId on Rec, and what
//   it gets when it branches on that value and on the Which. Variations of OpenFirstRowLaterParts.al
//   RealList_OpenView_FirstRowAssignedFlowField and List_OpenView_FirstRowAssignedFlowField.
// Facts: OnFindRecord logs V:<Lines>/<LinesAlt>/<id> before any find, where <id> is 'assigned' when Rec.SystemId is the Guid the
//   open assigned, 'null' when it is the null Guid and 'other' otherwise. Then, when the Which is '=>': a nonzero Lines or LinesAlt
//   reads the last row (Rec.FindLast()); an assigned SystemId returns false without a find; else Rec.Find(Which). Any other Which
//   gets Rec.Find(Which). It then logs F:<Which>=<found>:<No.>. OnNextRecord logs N:<steps>=<moved> and returns Rec.Next(Steps);
//   OnAfterGetRecord logs R:<No.>. Every cell opens and closes its page once first, then clears the log and opens it again with
//   OpenView, and observes 'open' (the log of the open) and 'current' (the row the page shows).
//   Rows R1, R2, R3. `Lines` counts the other table's rows whose "Row No." is the row's No.; `LinesAlt` counts those whose
//   "Alt No." is the row's No., the same formula with only the target column changed. The other table holds one row with
//   "Row No." R1 and two with "Alt No." R1, so CalcFields gives Lines 1 and LinesAlt 2 on R1.
//   The pages: a List over the normal table (the test inserts the rows) and a List over a temporary table (OnOpenPage inserts the
//   rows into Rec first), each with OnOpenPage moving Rec by Rec.FindFirst() and then changing it by the mode, through a helper of
//   the log (67455, 67457) or in the page's own OnOpenPage (67456, 67458): nothing (FirstRow), Rec.CalcFields(Lines) (CalcLines),
//   Rec.CalcFields(LinesAlt) (CalcAlt), Rec.Lines := 7 (SetLines), Rec.LinesAlt := 7 (SetAlt), Rec.SystemId := a new Guid
//   (SetSystemId).
// Result: not measured yet (observe round).
// BC versions: 27, 28, 29

table 67452 "LT OFY Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[10]) { }
        field(2; Name; Text[30]) { }
        field(3; Lines; Integer)
        {
            FieldClass = FlowField;
            CalcFormula = count("LT OFY Other" where("Row No." = field("No.")));
        }
        field(4; LinesAlt; Integer)
        {
            FieldClass = FlowField;
            CalcFormula = count("LT OFY Other" where("Alt No." = field("No.")));
        }
    }
    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

table 67453 "LT OFY Other"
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

codeunit 67454 "LT OFY Log"
{
    SingleInstance = true;

    var
        Entries: Text;
        AssignedId: Guid;
        Mode: Option FirstRow,CalcLines,CalcAlt,SetLines,SetAlt,SetSystemId;

    procedure SetMode(NewMode: Option FirstRow,CalcLines,CalcAlt,SetLines,SetAlt,SetSystemId)
    begin
        Mode := NewMode;
    end;

    procedure GetMode(): Option FirstRow,CalcLines,CalcAlt,SetLines,SetAlt,SetSystemId
    begin
        exit(Mode);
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

    procedure NewId(): Guid
    begin
        AssignedId := CreateGuid();
        exit(AssignedId);
    end;

    procedure IdKind(var Row: Record "LT OFY Row"): Text
    begin
        if IsNullGuid(Row.SystemId) then
            exit('null');
        if Row.SystemId = AssignedId then
            exit('assigned');
        exit('other');
    end;

    procedure InsertRows(var Row: Record "LT OFY Row")
    begin
        Insert(Row, 'R1', 'alpha');
        Insert(Row, 'R2', 'bravo');
        Insert(Row, 'R3', 'charlie');
    end;

    procedure Insert(var Row: Record "LT OFY Row"; No: Code[10]; RowName: Text[30])
    begin
        Row.Init();
        Row."No." := No;
        Row.Name := RowName;
        Row.Insert();
    end;

    // One row of R1 by "Row No.", two by "Alt No.".
    procedure InsertOthers()
    begin
        InsertOther('R1', 10, '');
        InsertOther('X', 10, 'R1');
        InsertOther('X', 20, 'R1');
    end;

    procedure InsertOther(RowNo: Code[10]; LineNo: Integer; AltNo: Code[10])
    var
        Other: Record "LT OFY Other";
    begin
        Other.Init();
        Other."Row No." := RowNo;
        Other."Line No." := LineNo;
        Other."Alt No." := AltNo;
        Other.Insert();
    end;

    // The List over a temporary table: its own rows, then as Position.
    procedure FillPositioned(var Row: Record "LT OFY Row")
    begin
        InsertRows(Row);
        Position(Row);
    end;

    // Rec on R1, then the mode's change.
    procedure Position(var Row: Record "LT OFY Row")
    begin
        Row.FindFirst();
        case Mode of
            Mode::CalcLines:
                Row.CalcFields(Lines);
            Mode::CalcAlt:
                Row.CalcFields(LinesAlt);
            Mode::SetLines:
                Row.Lines := 7;
            Mode::SetAlt:
                Row.LinesAlt := 7;
            Mode::SetSystemId:
                Row.SystemId := NewId();
        end;
    end;

    procedure Next(var Row: Record "LT OFY Row"; Steps: Integer) Moved: Integer
    begin
        Moved := Row.Next(Steps);
        Add('N:' + Format(Steps) + '=' + Format(Moved));
    end;
}

// The List over the normal table: the test inserts the rows; OnOpenPage changes Rec through the log's helper.
page 67455 "LT OFY Real List"
{
    PageType = List;
    SourceTable = "LT OFY Row";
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
        Log: Codeunit "LT OFY Log";
    begin
        Log.Position(Rec);
    end;

    trigger OnFindRecord(Which: Text): Boolean
    var
        Log: Codeunit "LT OFY Log";
        Found: Boolean;
    begin
        Log.Add('V:' + Format(Rec.Lines) + '/' + Format(Rec.LinesAlt) + '/' + Log.IdKind(Rec));
        if Which = '=>' then begin
            if (Rec.Lines <> 0) or (Rec.LinesAlt <> 0) then
                Found := Rec.FindLast()
            else
                if Log.IdKind(Rec) = 'assigned' then
                    Found := false
                else
                    Found := Rec.Find(Which);
        end else
            Found := Rec.Find(Which);
        Log.Add('F:' + Which + '=' + Format(Found) + ':' + Rec."No.");
        exit(Found);
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    var
        Log: Codeunit "LT OFY Log";
    begin
        exit(Log.Next(Rec, Steps));
    end;

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "LT OFY Log";
    begin
        Log.Add('R:' + Rec."No.");
    end;
}

// The List over the normal table: the test inserts the rows; OnOpenPage changes Rec itself.
page 67456 "LT OFY Real Direct List"
{
    PageType = List;
    SourceTable = "LT OFY Row";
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
        Log: Codeunit "LT OFY Log";
        Mode: Option FirstRow,CalcLines,CalcAlt,SetLines,SetAlt,SetSystemId;
    begin
        Rec.FindFirst();
        Mode := Log.GetMode();
        case Mode of
            Mode::CalcLines:
                Rec.CalcFields(Lines);
            Mode::CalcAlt:
                Rec.CalcFields(LinesAlt);
            Mode::SetLines:
                Rec.Lines := 7;
            Mode::SetAlt:
                Rec.LinesAlt := 7;
            Mode::SetSystemId:
                Rec.SystemId := Log.NewId();
        end;
    end;

    trigger OnFindRecord(Which: Text): Boolean
    var
        Log: Codeunit "LT OFY Log";
        Found: Boolean;
    begin
        Log.Add('V:' + Format(Rec.Lines) + '/' + Format(Rec.LinesAlt) + '/' + Log.IdKind(Rec));
        if Which = '=>' then begin
            if (Rec.Lines <> 0) or (Rec.LinesAlt <> 0) then
                Found := Rec.FindLast()
            else
                if Log.IdKind(Rec) = 'assigned' then
                    Found := false
                else
                    Found := Rec.Find(Which);
        end else
            Found := Rec.Find(Which);
        Log.Add('F:' + Which + '=' + Format(Found) + ':' + Rec."No.");
        exit(Found);
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    var
        Log: Codeunit "LT OFY Log";
    begin
        exit(Log.Next(Rec, Steps));
    end;

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "LT OFY Log";
    begin
        Log.Add('R:' + Rec."No.");
    end;
}

// The List over a temporary table: OnOpenPage inserts the rows into Rec, then changes Rec through the log's helper.
page 67457 "LT OFY List"
{
    PageType = List;
    SourceTable = "LT OFY Row";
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
        Log: Codeunit "LT OFY Log";
    begin
        Log.FillPositioned(Rec);
    end;

    trigger OnFindRecord(Which: Text): Boolean
    var
        Log: Codeunit "LT OFY Log";
        Found: Boolean;
    begin
        Log.Add('V:' + Format(Rec.Lines) + '/' + Format(Rec.LinesAlt) + '/' + Log.IdKind(Rec));
        if Which = '=>' then begin
            if (Rec.Lines <> 0) or (Rec.LinesAlt <> 0) then
                Found := Rec.FindLast()
            else
                if Log.IdKind(Rec) = 'assigned' then
                    Found := false
                else
                    Found := Rec.Find(Which);
        end else
            Found := Rec.Find(Which);
        Log.Add('F:' + Which + '=' + Format(Found) + ':' + Rec."No.");
        exit(Found);
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    var
        Log: Codeunit "LT OFY Log";
    begin
        exit(Log.Next(Rec, Steps));
    end;

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "LT OFY Log";
    begin
        Log.Add('R:' + Rec."No.");
    end;
}

// The List over a temporary table: OnOpenPage inserts the rows into Rec, then changes Rec itself.
page 67458 "LT OFY Direct List"
{
    PageType = List;
    SourceTable = "LT OFY Row";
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
        Log: Codeunit "LT OFY Log";
        Mode: Option FirstRow,CalcLines,CalcAlt,SetLines,SetAlt,SetSystemId;
    begin
        Log.InsertRows(Rec);
        Rec.FindFirst();
        Mode := Log.GetMode();
        case Mode of
            Mode::CalcLines:
                Rec.CalcFields(Lines);
            Mode::CalcAlt:
                Rec.CalcFields(LinesAlt);
            Mode::SetLines:
                Rec.Lines := 7;
            Mode::SetAlt:
                Rec.LinesAlt := 7;
            Mode::SetSystemId:
                Rec.SystemId := Log.NewId();
        end;
    end;

    trigger OnFindRecord(Which: Text): Boolean
    var
        Log: Codeunit "LT OFY Log";
        Found: Boolean;
    begin
        Log.Add('V:' + Format(Rec.Lines) + '/' + Format(Rec.LinesAlt) + '/' + Log.IdKind(Rec));
        if Which = '=>' then begin
            if (Rec.Lines <> 0) or (Rec.LinesAlt <> 0) then
                Found := Rec.FindLast()
            else
                if Log.IdKind(Rec) = 'assigned' then
                    Found := false
                else
                    Found := Rec.Find(Which);
        end else
            Found := Rec.Find(Which);
        Log.Add('F:' + Which + '=' + Format(Found) + ':' + Rec."No.");
        exit(Found);
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    var
        Log: Codeunit "LT OFY Log";
    begin
        exit(Log.Next(Rec, Steps));
    end;

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "LT OFY Log";
    begin
        Log.Add('R:' + Rec."No.");
    end;
}

codeunit 67459 "LT OFY Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT OFY Log";
        Mode: Option FirstRow,CalcLines,CalcAlt,SetLines,SetAlt,SetSystemId;

    // The rows of the temporary pages are their own (each fills them in OnOpenPage); the normal tables' are deleted.
    local procedure Initialize()
    var
        Row: Record "LT OFY Row";
        Other: Record "LT OFY Other";
    begin
        Row.DeleteAll();
        Other.DeleteAll();
        Log.Clear();
        Log.SetMode(Mode::FirstRow);
        Clear(Observer);
    end;

    [TryFunction]
    local procedure TryOpenRealList(var P: TestPage "LT OFY Real List")
    begin
        P.OpenView();
    end;

    [TryFunction]
    local procedure TryCurrentRealList(var P: TestPage "LT OFY Real List"; var Value: Text)
    begin
        Value := P.NoCtl.Value();
    end;

    local procedure ObserveRealList(NewMode: Option FirstRow,CalcLines,CalcAlt,SetLines,SetAlt,SetSystemId)
    var
        P: TestPage "LT OFY Real List";
        Row: Record "LT OFY Row";
        Value: Text;
    begin
        Log.InsertRows(Row);
        Log.InsertOthers();
        Log.SetMode(NewMode);
        P.OpenView();
        P.Close();
        Log.Clear();
        ClearLastError();
        if not TryOpenRealList(P) then begin
            Observer.ObserveError('open');
            exit;
        end;
        Observer.Observe('open', Log.Dump());
        ClearLastError();
        if TryCurrentRealList(P, Value) then
            Observer.Observe('current', Value)
        else
            Observer.ObserveError('current');
        P.Close();
    end;

    [TryFunction]
    local procedure TryOpenRealDirectList(var P: TestPage "LT OFY Real Direct List")
    begin
        P.OpenView();
    end;

    [TryFunction]
    local procedure TryCurrentRealDirectList(var P: TestPage "LT OFY Real Direct List"; var Value: Text)
    begin
        Value := P.NoCtl.Value();
    end;

    local procedure ObserveRealDirectList(NewMode: Option FirstRow,CalcLines,CalcAlt,SetLines,SetAlt,SetSystemId)
    var
        P: TestPage "LT OFY Real Direct List";
        Row: Record "LT OFY Row";
        Value: Text;
    begin
        Log.InsertRows(Row);
        Log.InsertOthers();
        Log.SetMode(NewMode);
        P.OpenView();
        P.Close();
        Log.Clear();
        ClearLastError();
        if not TryOpenRealDirectList(P) then begin
            Observer.ObserveError('open');
            exit;
        end;
        Observer.Observe('open', Log.Dump());
        ClearLastError();
        if TryCurrentRealDirectList(P, Value) then
            Observer.Observe('current', Value)
        else
            Observer.ObserveError('current');
        P.Close();
    end;

    [TryFunction]
    local procedure TryOpenList(var P: TestPage "LT OFY List")
    begin
        P.OpenView();
    end;

    [TryFunction]
    local procedure TryCurrentList(var P: TestPage "LT OFY List"; var Value: Text)
    begin
        Value := P.NoCtl.Value();
    end;

    local procedure ObserveList(NewMode: Option FirstRow,CalcLines,CalcAlt,SetLines,SetAlt,SetSystemId)
    var
        P: TestPage "LT OFY List";
        Row: Record "LT OFY Row";
        Value: Text;
    begin
        Log.InsertOthers();
        Log.SetMode(NewMode);
        P.OpenView();
        P.Close();
        Log.Clear();
        ClearLastError();
        if not TryOpenList(P) then begin
            Observer.ObserveError('open');
            exit;
        end;
        Observer.Observe('open', Log.Dump());
        ClearLastError();
        if TryCurrentList(P, Value) then
            Observer.Observe('current', Value)
        else
            Observer.ObserveError('current');
        P.Close();
    end;

    [TryFunction]
    local procedure TryOpenDirectList(var P: TestPage "LT OFY Direct List")
    begin
        P.OpenView();
    end;

    [TryFunction]
    local procedure TryCurrentDirectList(var P: TestPage "LT OFY Direct List"; var Value: Text)
    begin
        Value := P.NoCtl.Value();
    end;

    local procedure ObserveDirectList(NewMode: Option FirstRow,CalcLines,CalcAlt,SetLines,SetAlt,SetSystemId)
    var
        P: TestPage "LT OFY Direct List";
        Row: Record "LT OFY Row";
        Value: Text;
    begin
        Log.InsertOthers();
        Log.SetMode(NewMode);
        P.OpenView();
        P.Close();
        Log.Clear();
        ClearLastError();
        if not TryOpenDirectList(P) then begin
            Observer.ObserveError('open');
            exit;
        end;
        Observer.Observe('open', Log.Dump());
        ClearLastError();
        if TryCurrentDirectList(P, Value) then
            Observer.Observe('current', Value)
        else
            Observer.ObserveError('current');
        P.Close();
    end;

    [Test]
    procedure RealList_OpenView_FirstRow()
    begin
        Initialize();
        ObserveRealList(Mode::FirstRow);
        Observer.Finish();
    end;

    [Test]
    procedure RealList_OpenView_CalcLines()
    begin
        Initialize();
        ObserveRealList(Mode::CalcLines);
        Observer.Finish();
    end;

    [Test]
    procedure RealList_OpenView_CalcAlt()
    begin
        Initialize();
        ObserveRealList(Mode::CalcAlt);
        Observer.Finish();
    end;

    [Test]
    procedure RealList_OpenView_SetLines()
    begin
        Initialize();
        ObserveRealList(Mode::SetLines);
        Observer.Finish();
    end;

    [Test]
    procedure RealList_OpenView_SetAlt()
    begin
        Initialize();
        ObserveRealList(Mode::SetAlt);
        Observer.Finish();
    end;

    [Test]
    procedure RealList_OpenView_SetSystemId()
    begin
        Initialize();
        ObserveRealList(Mode::SetSystemId);
        Observer.Finish();
    end;

    [Test]
    procedure RealDirectList_OpenView_FirstRow()
    begin
        Initialize();
        ObserveRealDirectList(Mode::FirstRow);
        Observer.Finish();
    end;

    [Test]
    procedure RealDirectList_OpenView_CalcLines()
    begin
        Initialize();
        ObserveRealDirectList(Mode::CalcLines);
        Observer.Finish();
    end;

    [Test]
    procedure RealDirectList_OpenView_CalcAlt()
    begin
        Initialize();
        ObserveRealDirectList(Mode::CalcAlt);
        Observer.Finish();
    end;

    [Test]
    procedure RealDirectList_OpenView_SetLines()
    begin
        Initialize();
        ObserveRealDirectList(Mode::SetLines);
        Observer.Finish();
    end;

    [Test]
    procedure RealDirectList_OpenView_SetAlt()
    begin
        Initialize();
        ObserveRealDirectList(Mode::SetAlt);
        Observer.Finish();
    end;

    [Test]
    procedure RealDirectList_OpenView_SetSystemId()
    begin
        Initialize();
        ObserveRealDirectList(Mode::SetSystemId);
        Observer.Finish();
    end;

    [Test]
    procedure List_OpenView_FirstRow()
    begin
        Initialize();
        ObserveList(Mode::FirstRow);
        Observer.Finish();
    end;

    [Test]
    procedure List_OpenView_CalcLines()
    begin
        Initialize();
        ObserveList(Mode::CalcLines);
        Observer.Finish();
    end;

    [Test]
    procedure List_OpenView_CalcAlt()
    begin
        Initialize();
        ObserveList(Mode::CalcAlt);
        Observer.Finish();
    end;

    [Test]
    procedure List_OpenView_SetLines()
    begin
        Initialize();
        ObserveList(Mode::SetLines);
        Observer.Finish();
    end;

    [Test]
    procedure List_OpenView_SetAlt()
    begin
        Initialize();
        ObserveList(Mode::SetAlt);
        Observer.Finish();
    end;

    [Test]
    procedure List_OpenView_SetSystemId()
    begin
        Initialize();
        ObserveList(Mode::SetSystemId);
        Observer.Finish();
    end;

    [Test]
    procedure DirectList_OpenView_FirstRow()
    begin
        Initialize();
        ObserveDirectList(Mode::FirstRow);
        Observer.Finish();
    end;

    [Test]
    procedure DirectList_OpenView_CalcLines()
    begin
        Initialize();
        ObserveDirectList(Mode::CalcLines);
        Observer.Finish();
    end;

    [Test]
    procedure DirectList_OpenView_CalcAlt()
    begin
        Initialize();
        ObserveDirectList(Mode::CalcAlt);
        Observer.Finish();
    end;

    [Test]
    procedure DirectList_OpenView_SetLines()
    begin
        Initialize();
        ObserveDirectList(Mode::SetLines);
        Observer.Finish();
    end;

    [Test]
    procedure DirectList_OpenView_SetAlt()
    begin
        Initialize();
        ObserveDirectList(Mode::SetAlt);
        Observer.Finish();
    end;

    [Test]
    procedure DirectList_OpenView_SetSystemId()
    begin
        Initialize();
        ObserveDirectList(Mode::SetSystemId);
        Observer.Finish();
    end;
}
