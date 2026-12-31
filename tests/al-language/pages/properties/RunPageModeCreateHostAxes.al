// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-runpagemode-property
// Scope: in-scope (Cloud)
// Fixtures used: Assert
// local object: the tables, the pages and the log codeunit are the facts the cells flip.
// Probe (al-runner 12785): an action with RunPageMode = Edit or Create and RunPageLink, onto a Card with SourceTableView. Each test asserts
//   the whole log: OnOpenPage (record, filter groups, by-value copy, RecordRef), then the triggers and the shown values.
// Cells <mode>_<fact>: B = host opened with OpenEdit, V = OpenView, F = FlowFilter set on the host, H = host RefreshOnActivate,
//   T = target RefreshOnActivate, A = V, F and H together. _NoPos = the same cell with OnOpenPage not calling GetPosition.
// Measured on 28.5: OnOpenPage reads the same in all six facts, for Edit and for Create.
// Not measured: RunModal, temporary source table, two link fields, PopulateAllFields.

table 94412 "PB1 Host"
{
    fields
    {
        field(1; "No."; Code[10]) { }
        field(2; Name; Text[30]) { }
        field(3; "Date Filter"; Date) { FieldClass = FlowFilter; }
    }
    keys { key(PK; "No.") { Clustered = true; } }
}

table 94413 "PB1 Row"
{
    fields
    {
        field(1; "Doc Type"; Option) { OptionMembers = Quote,Order; }
        field(2; "No."; Code[10]) { }
        field(3; "Sell-to No."; Code[10]) { }
    }
    keys { key(PK; "Doc Type", "No.") { Clustered = true; } }
}

codeunit 94412 "PB1 Log"
{
    SingleInstance = true;

    var
        Entries: TextBuilder;
        Flow: Boolean;
        NoPosition: Boolean;

    procedure Reset(NewFlow: Boolean; NewNoPosition: Boolean)
    begin
        Entries.Clear();
        Flow := NewFlow;
        NoPosition := NewNoPosition;
    end;

    procedure HostFilter(var Rec: Record "PB1 Host")
    begin
        if Flow then
            Rec.SetRange("Date Filter", 0D, 20250101D);
    end;

    procedure Add(Entry: Text)
    begin
        Entries.Append(Entry);
        Entries.Append(' | ');
    end;

    procedure Get(): Text
    begin
        exit(Entries.ToText());
    end;

    procedure Row(Step: Text; var Rec: Record "PB1 Row")
    var
        G: Integer;
        Old: Integer;
        F: Text;
    begin
        Old := Rec.FilterGroup();
        for G := 0 to 4 do begin
            Rec.FilterGroup(G);
            if Rec.GetFilters() <> '' then
                F += StrSubstNo(' g%1{%2}', G, Rec.GetFilters());
        end;
        Rec.FilterGroup(Old);
        Add(StrSubstNo('%1 [%2,%3,%4]%5', Step, Rec."Doc Type", Rec."No.", Rec."Sell-to No.", F));
    end;

    procedure ByValue(Rec: Record "PB1 Row")
    var
        Id: Text;
    begin
        Id := Format(Rec.RecordId());
        Add(StrSubstNo('copy id=%1 filters=%2 count=%3', Id, Rec.GetFilters(), Rec.Count()));
        if Rec.Get(1, 'R1') then
            Add('copy get=Yes')
        else
            Add('copy get=No');
    end;

    procedure Opened(var Rec: Record "PB1 Row")
    var
        RecRef: RecordRef;
    begin
        Row('open', Rec);
        if NoPosition then
            Add(StrSubstNo('rec id=%1 hasfilter=%2 temporary=%3 count=%4', Rec.RecordId(), Rec.HasFilter(), Rec.IsTemporary(), Rec.Count()))
        else
            Add(StrSubstNo('rec id=%1 position=%2 hasfilter=%3 temporary=%4 count=%5', Rec.RecordId(), Rec.GetPosition(false), Rec.HasFilter(), Rec.IsTemporary(), Rec.Count()));
        ByValue(Rec);
        RecRef.GetTable(Rec);
        Add(StrSubstNo('ref id=%1 filters=%2 count=%3', RecRef.RecordId(), RecRef.GetFilters(), RecRef.Count()));
    end;
}

page 94441 "PB1 T"
{
    PageType = Card;
    SourceTable = "PB1 Row";
    SourceTableView = where("Doc Type" = filter(Order));

    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { ApplicationArea = All; }
            field(Sell; Rec."Sell-to No.") { ApplicationArea = All; }
        }
    }

    trigger OnOpenPage() begin Log.Opened(Rec); end;
    trigger OnNewRecord(BelowxRec: Boolean) begin Log.Row('new', Rec); end;
    trigger OnAfterGetRecord() begin Log.Row('get', Rec); end;
    trigger OnAfterGetCurrRecord() begin Log.Row('cur', Rec); end;

    var
        Log: Codeunit "PB1 Log";
}

page 94442 "PB1 TR"
{
    PageType = Card;
    SourceTable = "PB1 Row";
    SourceTableView = where("Doc Type" = filter(Order));
    RefreshOnActivate = true;

    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { ApplicationArea = All; }
            field(Sell; Rec."Sell-to No.") { ApplicationArea = All; }
        }
    }

    trigger OnOpenPage() begin Log.Opened(Rec); end;
    trigger OnNewRecord(BelowxRec: Boolean) begin Log.Row('new', Rec); end;
    trigger OnAfterGetRecord() begin Log.Row('get', Rec); end;
    trigger OnAfterGetCurrRecord() begin Log.Row('cur', Rec); end;

    var
        Log: Codeunit "PB1 Log";
}

page 94443 "PB1 H"
{
    PageType = Card;
    SourceTable = "PB1 Host";

    layout { area(Content) { field("No."; Rec."No.") { ApplicationArea = All; } } }

    actions
    {
        area(Processing)
        {
            action(E) { ApplicationArea = All; RunObject = page "PB1 T"; RunPageLink = "Sell-to No." = field("No."); RunPageMode = Edit; }
            action(C) { ApplicationArea = All; RunObject = page "PB1 T"; RunPageLink = "Sell-to No." = field("No."); RunPageMode = Create; }
            action(ER) { ApplicationArea = All; RunObject = page "PB1 TR"; RunPageLink = "Sell-to No." = field("No."); RunPageMode = Edit; }
            action(CR) { ApplicationArea = All; RunObject = page "PB1 TR"; RunPageLink = "Sell-to No." = field("No."); RunPageMode = Create; }
        }
    }

    trigger OnOpenPage()
    var
        Log: Codeunit "PB1 Log";
    begin
        Log.HostFilter(Rec);
    end;
}

page 94444 "PB1 HR"
{
    PageType = Card;
    SourceTable = "PB1 Host";
    RefreshOnActivate = true;

    layout { area(Content) { field("No."; Rec."No.") { ApplicationArea = All; } } }

    actions
    {
        area(Processing)
        {
            action(E) { ApplicationArea = All; RunObject = page "PB1 T"; RunPageLink = "Sell-to No." = field("No."); RunPageMode = Edit; }
            action(C) { ApplicationArea = All; RunObject = page "PB1 T"; RunPageLink = "Sell-to No." = field("No."); RunPageMode = Create; }
        }
    }

    trigger OnOpenPage()
    var
        Log: Codeunit "PB1 Log";
    begin
        Log.HostFilter(Rec);
    end;
}

codeunit 94413 "RPM Create Host Axes"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Log: Codeunit "PB1 Log";
        NoPosition: Boolean;
        InvokeL: Label 'INVOKE | ', Locked = true;
        OpenL: Label 'open [Quote,,H1] g0{Sell-to No.: H1} g2{Doc Type: Order} | ', Locked = true;
        RecPosL: Label 'rec id=PB1 Row: Quote,"" position=Field1=0(0),Field2=0() hasfilter=Yes temporary=No count=2 | ', Locked = true;
        RecNoPosL: Label 'rec id=PB1 Row: Quote,"" hasfilter=Yes temporary=No count=2 | ', Locked = true;
        CopyL: Label 'copy id=PB1 Row: Quote,"" filters= count=5 | copy get=Yes | ', Locked = true;
        RefL: Label 'ref id=PB1 Row: Quote,"" filters=Sell-to No.: H1 count=2 | ', Locked = true;
        EditRowL: Label 'get [Order,R1,H1] g0{Sell-to No.: H1} g2{Doc Type: Order} | cur [Order,R1,H1] g0{Sell-to No.: H1} g2{Doc Type: Order} | shown R1,H1 | ', Locked = true;
        CreateRowL: Label 'new [Order,,] g0{Sell-to No.: H1} g2{Doc Type: Order} | cur [Order,,] g0{Sell-to No.: H1} g2{Doc Type: Order} | shown , | ', Locked = true;
        EndL: Label 'END=PBSTOP | ', Locked = true;

    local procedure Expected(Mode: Text; WithoutPosition: Boolean): Text
    var
        RecL: Text;
        Rows: Text;
    begin
        if WithoutPosition then
            RecL := RecNoPosL
        else
            RecL := RecPosL;
        if Mode = 'E' then
            Rows := EditRowL
        else
            Rows := CreateRowL;
        exit(InvokeL + OpenL + RecL + CopyL + RefL + Rows + EndL);
    end;

    local procedure GoNoPos(Mode: Text; Cell: Text)
    begin
        NoPosition := true;
        Go(Mode, Cell);
    end;

    local procedure Seed()
    var
        H: Record "PB1 Host";
        R: Record "PB1 Row";
    begin
        H.DeleteAll();
        R.DeleteAll();
        H."No." := 'H1';
        H.Insert();
        AddRow(0, 'Q1', 'H1');
        AddRow(1, 'R0', '');
        AddRow(1, 'R1', 'H1');
        AddRow(1, 'R2', 'H1');
        AddRow(1, 'R3', 'H2');
    end;

    local procedure AddRow(T: Integer; No: Code[10]; Sell: Code[10])
    var
        R: Record "PB1 Row";
    begin
        R."Doc Type" := T;
        R."No." := No;
        R."Sell-to No." := Sell;
        R.Insert();
    end;

    // Host: B = OpenEdit, V = OpenView, F = FlowFilter set in OnOpenPage, H = host RefreshOnActivate, T = target RefreshOnActivate, A = V + F + H
    local procedure Go(Mode: Text; Cell: Text)
    var
        T: TestPage "PB1 T";
        TR: TestPage "PB1 TR";
        H: TestPage "PB1 H";
        HR: TestPage "PB1 HR";
        WithoutPosition: Boolean;
    begin
        WithoutPosition := NoPosition;
        NoPosition := false;
        Log.Reset(Cell in ['F', 'A'], WithoutPosition);
        Seed();
        asserterror begin
            if Cell in ['H', 'A'] then begin
                if Cell = 'A' then HR.OpenView() else HR.OpenEdit();
                Log.Add('INVOKE');
                T.Trap();
                if Mode = 'E' then HR.E.Invoke() else HR.C.Invoke();
                Log.Add('shown ' + T."No.".Value + ',' + T.Sell.Value);
                T.Close();
            end else begin
                if Cell = 'V' then H.OpenView() else H.OpenEdit();
                Log.Add('INVOKE');
                if Cell = 'T' then begin
                    TR.Trap();
                    if Mode = 'E' then H.ER.Invoke() else H.CR.Invoke();
                    Log.Add('shown ' + TR."No.".Value + ',' + TR.Sell.Value);
                    TR.Close();
                end else begin
                    T.Trap();
                    if Mode = 'E' then H.E.Invoke() else H.C.Invoke();
                    Log.Add('shown ' + T."No.".Value + ',' + T.Sell.Value);
                    T.Close();
                end;
            end;
            Error('PBSTOP');
        end;
        Log.Add('END=' + GetLastErrorText());
        Assert.AreEqual(Expected(Mode, WithoutPosition), Log.Get(), Mode + '_' + Cell);
    end;

    [Test]
    procedure E_B_NoPos() begin GoNoPos('E', 'B'); end;

    [Test]
    procedure E_V_NoPos() begin GoNoPos('E', 'V'); end;

    [Test]
    procedure E_F_NoPos() begin GoNoPos('E', 'F'); end;

    [Test]
    procedure E_H_NoPos() begin GoNoPos('E', 'H'); end;

    [Test]
    procedure E_T_NoPos() begin GoNoPos('E', 'T'); end;

    [Test]
    procedure E_A_NoPos() begin GoNoPos('E', 'A'); end;

    [Test]
    procedure C_B_NoPos() begin GoNoPos('C', 'B'); end;

    [Test]
    procedure C_V_NoPos() begin GoNoPos('C', 'V'); end;

    [Test]
    procedure C_F_NoPos() begin GoNoPos('C', 'F'); end;

    [Test]
    procedure C_H_NoPos() begin GoNoPos('C', 'H'); end;

    [Test]
    procedure C_T_NoPos() begin GoNoPos('C', 'T'); end;

    [Test]
    procedure C_A_NoPos() begin GoNoPos('C', 'A'); end;

    [Test]
    procedure E_B() begin Go('E', 'B'); end;

    [Test]
    procedure E_V() begin Go('E', 'V'); end;

    [Test]
    procedure E_F() begin Go('E', 'F'); end;

    [Test]
    procedure E_H() begin Go('E', 'H'); end;

    [Test]
    procedure E_T() begin Go('E', 'T'); end;

    [Test]
    procedure E_A() begin Go('E', 'A'); end;

    [Test]
    procedure C_B() begin Go('C', 'B'); end;

    [Test]
    procedure C_V() begin Go('C', 'V'); end;

    [Test]
    procedure C_F() begin Go('C', 'F'); end;

    [Test]
    procedure C_H() begin Go('C', 'H'); end;

    [Test]
    procedure C_T() begin Go('C', 'T'); end;

    [Test]
    procedure C_A() begin Go('C', 'A'); end;
}
