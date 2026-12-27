// Area: a page with SourceTableView as it opens while another variable holds a filter in filter group 1. The value: the row
//   in OnOpenPage ("open:"), for LF the first OnFindRecord call, and the row the page handler sees ("shows:").
//   Table "REC FG1 G1 Row" (declared in RECFG1SetChanges.Codeunit.al), rows 1 to 5: Flag = even, Tag = 6 - Id, Dec = Id,
//   Name = 'N' + Id.
// Test names: page (L: List, C: Card, LF: List with OnFindRecord) _ view (Sort: sorting only; Oth: Tag 2..4; FlagT, FlagF:
//   Flag = true, false; DecS, DecO: Dec 3..5, 1..2).
//   Cell names: page _ view _ set (B: Flag = true, D: Dec 3..5 in group 1) _ route _ moment.
//   Route: None (Page variable, RunModal); View (SetTableView); View3 (SetTableView of Id 1..5 and SetRecord of row 3); Set3,
//   Set4 (SetRecord); Run0, Run3, Run4 (Page.RunModal with no row, row 3, 4); Prun0, Prun3 (Page.Run).
//   Moment: Live (set); Back (set, removed before the open); Repl (set, replaced before the open: B by Flag = false, D by
//   Dec 1..3); Never (no set).
// BC versions: 28.5 (two equal runs with a standalone app); checked in this form on 27.5, 28.5 and 29.0

codeunit 63334 "REC FG1 R7 PV Set"
{
    SingleInstance = true;

    var
        Seen: Text;
        Calls: Integer;
        Skips: Integer;

    procedure Reset()
    begin
        ResetRows(5);
    end;

    procedure ResetRows(RowCount: Integer)
    var
        R: Record "REC FG1 G1 Row";
        P: Record "REC FG1 R7 Par";
        I: Integer;
    begin
        Act('clear');
        R.Reset();
        R.DeleteAll();
        for I := 1 to RowCount do begin
            R.Init();
            R.Id := I;
            R.Flag := I mod 2 = 0;
            R.Tag := 6 - I;
            R.Dec := I;
            R.Name := 'N' + Format(I);
            R.Insert();
        end;
        P.DeleteAll();
        for I := 1 to 2 do begin
            P.Init();
            P.Id := I;
            P.Insert();
        end;
        Seen := '';
        Calls := 0;
        Skips := 0;
        Commit();
    end;

    procedure Add(T: Text)
    begin
        Seen += T + ' ';
    end;

    procedure First(): Boolean
    begin
        Calls += 1;
        exit(Calls = 1);
    end;

    procedure FirstRow(): Boolean
    begin
        Skips += 1;
        exit(Skips = 1);
    end;

    procedure Result(): Text
    begin
        exit(Seen);
    end;

    procedure Act(What: Text)
    var
        R: Record "REC FG1 G1 Row";
    begin
        R.FilterGroup(1);
        case What of
            'clear':
                begin
                    R.SetRange(Flag);
                    R.SetRange(Tag);
                    R.SetRange(Dec);
                    R.SetRange(Name);
                end;
            'flag':
                R.SetRange(Flag, true);
            'unflag':
                R.SetRange(Flag);
            'dec3':
                R.SetRange(Dec, 3);
            'dec13':
                R.SetRange(Dec, 1, 3);
            'dec35':
                R.SetRange(Dec, 3, 5);
            'undec':
                R.SetRange(Dec);
            'name3':
                R.SetRange(Name, 'N3');
            'noflag':
                R.SetRange(Flag, false);
            'tag1':
                R.SetRange(Tag, 1);
            'tag3':
                R.SetRange(Tag, 3);
            'tag5':
                R.SetRange(Tag, 5);
        end;
        R.FilterGroup(0);
    end;

    procedure Acts(List: Text)
    var
        Part: Text;
    begin
        foreach Part in List.Split(',') do
            if Part <> '' then
                Act(Part);
    end;
}

page 63332 "REC FG1 R7 L Oth"
{
    PageType = List;
    SourceTable = "REC FG1 G1 Row";
    SourceTableView = sorting(Id) where(Tag = filter(2 .. 4));
    layout { area(Content) { repeater(Rows) { field(Id; Rec.Id) { ApplicationArea = All; } } } }

    trigger OnOpenPage()
    var
        S: Codeunit "REC FG1 R7 PV Set";
    begin
        S.Add('open:' + Format(Rec.Id));
    end;
}

page 63336 "REC FG1 R7 L FlagF"
{
    PageType = List;
    SourceTable = "REC FG1 G1 Row";
    SourceTableView = sorting(Id) where(Flag = const(false));
    layout { area(Content) { repeater(Rows) { field(Id; Rec.Id) { ApplicationArea = All; } } } }

    trigger OnOpenPage()
    var
        S: Codeunit "REC FG1 R7 PV Set";
    begin
        S.Add('open:' + Format(Rec.Id));
    end;
}

page 63340 "REC FG1 R7 C Oth"
{
    PageType = Card;
    SourceTable = "REC FG1 G1 Row";
    SourceTableView = sorting(Id) where(Tag = filter(2 .. 4));
    layout { area(Content) { field(Id; Rec.Id) { ApplicationArea = All; } } }

    trigger OnOpenPage()
    var
        S: Codeunit "REC FG1 R7 PV Set";
    begin
        S.Add('open:' + Format(Rec.Id));
    end;
}

page 63342 "REC FG1 R7 C FlagF"
{
    PageType = Card;
    SourceTable = "REC FG1 G1 Row";
    SourceTableView = sorting(Id) where(Flag = const(false));
    layout { area(Content) { field(Id; Rec.Id) { ApplicationArea = All; } } }

    trigger OnOpenPage()
    var
        S: Codeunit "REC FG1 R7 PV Set";
    begin
        S.Add('open:' + Format(Rec.Id));
    end;
}

codeunit 63335 "REC FG1 R7 Page View Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    [HandlerFunctions('HLOth,NLOth')]
    procedure PageView_L_Oth()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Check(Observer, 'L_Oth_B_None_Live', LOth('flag', 'None', ''), 'open:0 shows:2 ');
        Check(Observer, 'L_Oth_B_Set3_Live', LOth('flag', 'Set3', ''), 'open:3 shows:4 ');
        Check(Observer, 'L_Oth_B_Set3_Back', LOth('flag', 'Set3', 'unflag'), 'open:3 shows:3 ');
        Check(Observer, 'L_Oth_B_Set4_Live', LOth('flag', 'Set4', ''), 'open:4 shows:4 ');
        Check(Observer, 'L_Oth_B_Run3_Live', LOth('flag', 'Run3', ''), 'open:3 shows:4 ');
        Check(Observer, 'L_Oth_B_Prun3_Live', LOth('flag', 'Prun3', ''), 'open:3 shows:4 ');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HLFlagF')]
    procedure PageView_L_FlagF()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Check(Observer, 'L_FlagF_B_None_Live', LFlagF('flag', 'None', ''), 'open:0 shows:0 ');
        Check(Observer, 'L_FlagF_B_Set4_Back', LFlagF('flag', 'Set4', 'unflag'), 'open:4 shows:5 ');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HCOth')]
    procedure PageView_C_Oth()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Check(Observer, 'C_Oth_B_Set3_Live', COth('flag', 'Set3', ''), 'open:3 shows:4 ');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HCFlagF')]
    procedure PageView_C_FlagF()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Check(Observer, 'C_FlagF_B_View_Back', CFlagF('flag', 'View', 'unflag'), 'open:0 shows:1 ');
        Check(Observer, 'C_FlagF_B_Set3_Back', CFlagF('flag', 'Set3', 'unflag'), 'open:3 shows:3 ');
        Observer.Verify();
    end;

    local procedure LOth(Before: Text; Route: Text; After: Text): Text
    var
        S: Codeunit "REC FG1 R7 PV Set";
        Row: Record "REC FG1 G1 Row";
        V: Page "REC FG1 R7 L Oth";
    begin
        S.Reset();
        case Route of
            'Run3', 'Set3', 'View3', 'Prun3':
                Row.Get(3);
            'Run4', 'Set4':
                Row.Get(4);
        end;
        if Before <> '' then
            S.Act(Before);
        case Route of
            'View':
                V.SetTableView(Row);
            'View3':
                begin
                    Row.SetRange(Id, 1, 5);
                    V.SetTableView(Row);
                    V.SetRecord(Row);
                end;
            'Set3', 'Set4':
                V.SetRecord(Row);
        end;
        if After <> '' then
            S.Act(After);
        case Route of
            'Run0', 'Run3', 'Run4':
                Page.RunModal(Page::"REC FG1 R7 L Oth", Row);
            'Prun0', 'Prun3':
                Page.Run(Page::"REC FG1 R7 L Oth", Row);
            else
                V.RunModal();
        end;
        exit(S.Result());
    end;

    local procedure LFlagF(Before: Text; Route: Text; After: Text): Text
    var
        S: Codeunit "REC FG1 R7 PV Set";
        Row: Record "REC FG1 G1 Row";
        V: Page "REC FG1 R7 L FlagF";
    begin
        S.Reset();
        case Route of
            'Run3', 'Set3', 'View3', 'Prun3':
                Row.Get(3);
            'Run4', 'Set4':
                Row.Get(4);
        end;
        if Before <> '' then
            S.Act(Before);
        case Route of
            'View':
                V.SetTableView(Row);
            'View3':
                begin
                    Row.SetRange(Id, 1, 5);
                    V.SetTableView(Row);
                    V.SetRecord(Row);
                end;
            'Set3', 'Set4':
                V.SetRecord(Row);
        end;
        if After <> '' then
            S.Act(After);
        case Route of
            'Run0', 'Run3', 'Run4':
                Page.RunModal(Page::"REC FG1 R7 L FlagF", Row);
            'Prun0', 'Prun3':
                Page.Run(Page::"REC FG1 R7 L FlagF", Row);
            else
                V.RunModal();
        end;
        exit(S.Result());
    end;

    local procedure COth(Before: Text; Route: Text; After: Text): Text
    var
        S: Codeunit "REC FG1 R7 PV Set";
        Row: Record "REC FG1 G1 Row";
        V: Page "REC FG1 R7 C Oth";
    begin
        S.Reset();
        case Route of
            'Run3', 'Set3', 'View3', 'Prun3':
                Row.Get(3);
            'Run4', 'Set4':
                Row.Get(4);
        end;
        if Before <> '' then
            S.Act(Before);
        case Route of
            'View':
                V.SetTableView(Row);
            'View3':
                begin
                    Row.SetRange(Id, 1, 5);
                    V.SetTableView(Row);
                    V.SetRecord(Row);
                end;
            'Set3', 'Set4':
                V.SetRecord(Row);
        end;
        if After <> '' then
            S.Act(After);
        case Route of
            'Run0', 'Run3', 'Run4':
                Page.RunModal(Page::"REC FG1 R7 C Oth", Row);
            'Prun0', 'Prun3':
                Page.Run(Page::"REC FG1 R7 C Oth", Row);
            else
                V.RunModal();
        end;
        exit(S.Result());
    end;

    local procedure CFlagF(Before: Text; Route: Text; After: Text): Text
    var
        S: Codeunit "REC FG1 R7 PV Set";
        Row: Record "REC FG1 G1 Row";
        V: Page "REC FG1 R7 C FlagF";
    begin
        S.Reset();
        case Route of
            'Run3', 'Set3', 'View3', 'Prun3':
                Row.Get(3);
            'Run4', 'Set4':
                Row.Get(4);
        end;
        if Before <> '' then
            S.Act(Before);
        case Route of
            'View':
                V.SetTableView(Row);
            'View3':
                begin
                    Row.SetRange(Id, 1, 5);
                    V.SetTableView(Row);
                    V.SetRecord(Row);
                end;
            'Set3', 'Set4':
                V.SetRecord(Row);
        end;
        if After <> '' then
            S.Act(After);
        case Route of
            'Run0', 'Run3', 'Run4':
                Page.RunModal(Page::"REC FG1 R7 C FlagF", Row);
            'Prun0', 'Prun3':
                Page.Run(Page::"REC FG1 R7 C FlagF", Row);
            else
                V.RunModal();
        end;
        exit(S.Result());
    end;

    local procedure Check(var Observer: Codeunit "Probe Observer"; CellName: Text; Got: Text; Want: Text)
    begin
        Observer.Observe(CellName, Got);
        Observer.Expect(CellName, Want);
    end;

    [ModalPageHandler]
    procedure HLOth(var P: TestPage "REC FG1 R7 L Oth")
    var
        S: Codeunit "REC FG1 R7 PV Set";
    begin
        S.Add('shows:' + P.Id.Value);
    end;

    [PageHandler]
    procedure NLOth(var P: TestPage "REC FG1 R7 L Oth")
    var
        S: Codeunit "REC FG1 R7 PV Set";
    begin
        S.Add('shows:' + P.Id.Value);
    end;

    [ModalPageHandler]
    procedure HLFlagF(var P: TestPage "REC FG1 R7 L FlagF")
    var
        S: Codeunit "REC FG1 R7 PV Set";
    begin
        S.Add('shows:' + P.Id.Value);
    end;

    [ModalPageHandler]
    procedure HCOth(var P: TestPage "REC FG1 R7 C Oth")
    var
        S: Codeunit "REC FG1 R7 PV Set";
    begin
        S.Add('shows:' + P.Id.Value);
    end;

    [ModalPageHandler]
    procedure HCFlagF(var P: TestPage "REC FG1 R7 C FlagF")
    var
        S: Codeunit "REC FG1 R7 PV Set";
    begin
        S.Add('shows:' + P.Id.Value);
    end;
}
