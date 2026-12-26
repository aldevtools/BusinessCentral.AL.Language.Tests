// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testaction/testaction-enabled-method
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/page/page-runmodal--method
// Scope: in-scope (Cloud). TestPage in a ModalPageHandler.
// Fixtures used: own tables, pages and test codeunit of this file, the shared row table and host page of
//   LookupActionsCommon.al, Library Assert.
// Probe (values observed on BC 28.5; not observed on BC 27 or 29). Area: which of the built-in OK, Cancel, Yes and No
//   actions a modal page with PageType ConfirmationDialog has, what Invoke() of each returns, and what the caller's record holds.
// Test name = cell: <page type>_<run form>_<CurrPage.LookupMode in OnOpenPage>_<repeater>_<row state>.
//   Run form: S Page.RunModal(Page::X), SR with a record, S0 Page.RunModal(0, Rec), VL page variable with LookupMode(true),
//   V page variable without it, TR TableRelation lookup, SStmt and SRStmt the statement forms of S and SR.
//   Repeater: none, plain, group (in a group), nocap (ShowCaption = false), noedit (Editable = false),
//   invis (Visible = false), part (only in a part page).
//   Row state: Row one row, Empty no row, NewE and NewR New() on an empty and a filled table, Del and ModOut the handler
//   deletes the row or moves it out of the page's view, FindF OnFindRecord returns false.
// Expected string: has= lists the actions whose Enabled() and Visible() are true. Every other one of the four
//   raises TestActionNotFound. Then one segment per listed action after Invoke(): returned Action, record or field value.
// local object: the page shapes are what the tests check
// BC versions: 27, 28, 29

table 76341 "BA T184"
{
    DataClassification = SystemMetadata;
    LookupPageId = "BA P184";
    fields
    {
        field(1; "Code"; Code[10]) { }
        field(2; Name; Text[30]) { }
        field(3; Grp; Code[10]) { }
    }
    keys { key(PK; "Code") { Clustered = true; } }
}

page 76431 "BA P184"
{
    PageType = ConfirmationDialog;
    SourceTable = "BA T184";
    SourceTableView = where(Grp = const('A'));
    ApplicationArea = All;
    layout
    {
        area(Content)
        {
            repeater(Rows) { Visible = false; field("Code"; Rec."Code") { ApplicationArea = All; } field(Name; Rec.Name) { ApplicationArea = All; } }
        }
    }
}

table 76345 "BA T185"
{
    DataClassification = SystemMetadata;
    LookupPageId = "BA P185";
    fields
    {
        field(1; "Code"; Code[10]) { }
        field(2; Name; Text[30]) { }
        field(3; Grp; Code[10]) { }
    }
    keys { key(PK; "Code") { Clustered = true; } }
}

page 76432 "BA P185"
{
    PageType = ConfirmationDialog;
    SourceTable = "BA T185";
    SourceTableView = where(Grp = const('A'));
    ApplicationArea = All;
    layout
    {
        area(Content)
        {
            repeater(Rows) { Visible = false; field("Code"; Rec."Code") { ApplicationArea = All; } field(Name; Rec.Name) { ApplicationArea = All; } }
        }
    }
    trigger OnFindRecord(Which: Text): Boolean
    begin
        exit(false);
    end;
}

page 76433 "BA P186"
{
    PageType = ConfirmationDialog;
    SourceTable = "BA Row";
    SourceTableView = where(Grp = const('A'));
    ApplicationArea = All;
    layout
    {
        area(Content)
        {
            repeater(Rows) { Visible = false; field("Code"; Rec."Code") { ApplicationArea = All; } field(Name; Rec.Name) { ApplicationArea = All; } }
        }
    }
    trigger OnOpenPage()
    begin
        CurrPage.LookupMode(true);
    end;
    trigger OnFindRecord(Which: Text): Boolean
    begin
        exit(false);
    end;
}

page 76524 "BA Part187"
{
    PageType = ListPart;
    SourceTable = "BA T187";
    ApplicationArea = All;
    layout { area(Content) { repeater(Rows) { field("Code"; Rec."Code") { ApplicationArea = All; } field(Name; Rec.Name) { ApplicationArea = All; } } } }
}

table 76346 "BA T187"
{
    DataClassification = SystemMetadata;
    LookupPageId = "BA P187";
    fields
    {
        field(1; "Code"; Code[10]) { }
        field(2; Name; Text[30]) { }
        field(3; Grp; Code[10]) { }
    }
    keys { key(PK; "Code") { Clustered = true; } }
}

page 76434 "BA P187"
{
    PageType = ConfirmationDialog;
    SourceTable = "BA T187";
    SourceTableView = where(Grp = const('A'));
    ApplicationArea = All;
    layout
    {
        area(Content)
        {
            group(G) { field("Code"; Rec."Code") { ApplicationArea = All; } field(Name; Rec.Name) { ApplicationArea = All; } } part(Lines; "BA Part187") { ApplicationArea = All; }
        }
    }
    trigger OnOpenPage()
    begin
        CurrPage.LookupMode(false);
    end;
    trigger OnFindRecord(Which: Text): Boolean
    begin
        exit(false);
    end;
}

codeunit 76502 "BA ConfirmDialog Actions 6"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        State: Text;
        Act: Text;
        Got: Text;
        Out: Text;

    local procedure Initialize()
    begin
        State := '';
        Act := '';
        Got := '';
        Out := '';
    end;

    [Test]
    [HandlerFunctions('H184')]
    procedure ConfirmationDialog_SR_none_invis_Empty()
    begin
        Initialize();
        State := 'Empty';
        Out := One184('SR', '');
        Out += One184('SR', 'Yes');
        Out += One184('SR', 'No');
        Assert.AreEqual('has=Yes,No,;ret=Cancel;rec=PRE/caller|Yes>ret=Yes;rec=PRE/caller|No>ret=No;rec=PRE/caller|', Out, 'ConfirmationDialog_SR_none_invis_Empty');
    end;

    [Test]
    [HandlerFunctions('H184')]
    procedure ConfirmationDialog_V_none_invis_Empty()
    begin
        Initialize();
        State := 'Empty';
        Out := One184('V', '');
        Out += One184('V', 'Yes');
        Out += One184('V', 'No');
        Assert.AreEqual('has=Yes,No,;ret=Cancel;get=/|Yes>ret=Yes;get=/|No>ret=No;get=/|', Out, 'ConfirmationDialog_V_none_invis_Empty');
    end;

    [Test]
    [HandlerFunctions('H184')]
    procedure ConfirmationDialog_S0_none_invis_NewE()
    begin
        Initialize();
        State := 'NewE';
        Out := One184('S0', '');
        Out += One184('S0', 'Yes');
        Out += One184('S0', 'No');
        Assert.AreEqual('new=ok;has=Yes,No,;ret=Cancel;rec=PRE/caller|Yes>new=ok;ret=Yes;rec=/|No>new=ok;ret=No;rec=/|', Out, 'ConfirmationDialog_S0_none_invis_NewE');
    end;

    [Test]
    [HandlerFunctions('H184')]
    procedure ConfirmationDialog_SStmt_none_invis_NewE()
    begin
        Initialize();
        State := 'NewE';
        Out := One184('SStmt', '');
        Out += One184('SStmt', 'Yes');
        Out += One184('SStmt', 'No');
        Assert.AreEqual('new=ok;has=Yes,No,;|Yes>new=ok;|No>new=ok;|', Out, 'ConfirmationDialog_SStmt_none_invis_NewE');
    end;

    [Test]
    [HandlerFunctions('H184')]
    procedure ConfirmationDialog_S_none_invis_NewR()
    begin
        Initialize();
        State := 'NewR';
        Out := One184('S', '');
        Out += One184('S', 'Yes');
        Out += One184('S', 'No');
        Assert.AreEqual('new=ok;has=Yes,No,;ret=Cancel|Yes>new=ok;ret=Yes|No>new=ok;ret=No|', Out, 'ConfirmationDialog_S_none_invis_NewR');
    end;

    [Test]
    [HandlerFunctions('H184')]
    procedure ConfirmationDialog_SR_none_invis_Del()
    begin
        Initialize();
        State := 'Del';
        Out := One184('SR', '');
        Out += One184('SR', 'Yes');
        Out += One184('SR', 'No');
        Assert.AreEqual('has=Yes,No,;ret=Cancel;rec=A/caller|Yes>ret=Yes;rec=A/stored|No>ret=No;rec=A/stored|', Out, 'ConfirmationDialog_SR_none_invis_Del');
    end;

    [Test]
    [HandlerFunctions('H184')]
    procedure ConfirmationDialog_S0_none_invis_Del()
    begin
        Initialize();
        State := 'Del';
        Out := One184('S0', '');
        Out += One184('S0', 'Yes');
        Out += One184('S0', 'No');
        Assert.AreEqual('has=Yes,No,;ret=Cancel;rec=A/caller|Yes>ret=Yes;rec=A/stored|No>ret=No;rec=A/stored|', Out, 'ConfirmationDialog_S0_none_invis_Del');
    end;

    [Test]
    [HandlerFunctions('H184')]
    procedure ConfirmationDialog_VL_none_invis_Del()
    begin
        Initialize();
        State := 'Del';
        Out := One184('VL', '');
        Out += One184('VL', 'Yes');
        Out += One184('VL', 'No');
        Assert.AreEqual('has=Yes,No,;ret=Cancel;get=A/stored|Yes>ret=Yes;get=A/stored|No>ret=No;get=A/stored|', Out, 'ConfirmationDialog_VL_none_invis_Del');
    end;

    [Test]
    [HandlerFunctions('H184')]
    procedure ConfirmationDialog_SR_none_invis_ModOut()
    begin
        Initialize();
        State := 'ModOut';
        Out := One184('SR', '');
        Out += One184('SR', 'Yes');
        Out += One184('SR', 'No');
        Assert.AreEqual('has=Yes,No,;ret=Cancel;rec=A/caller|Yes>ret=Yes;rec=A/stored|No>ret=No;rec=A/stored|', Out, 'ConfirmationDialog_SR_none_invis_ModOut');
    end;

    [Test]
    [HandlerFunctions('H184')]
    procedure ConfirmationDialog_S0_none_invis_ModOut()
    begin
        Initialize();
        State := 'ModOut';
        Out := One184('S0', '');
        Out += One184('S0', 'Yes');
        Out += One184('S0', 'No');
        Assert.AreEqual('has=Yes,No,;ret=Cancel;rec=A/caller|Yes>ret=Yes;rec=A/stored|No>ret=No;rec=A/stored|', Out, 'ConfirmationDialog_S0_none_invis_ModOut');
    end;

    [Test]
    [HandlerFunctions('H184')]
    procedure ConfirmationDialog_VL_none_invis_ModOut()
    begin
        Initialize();
        State := 'ModOut';
        Out := One184('VL', '');
        Out += One184('VL', 'Yes');
        Out += One184('VL', 'No');
        Assert.AreEqual('has=Yes,No,;ret=Cancel;get=A/stored|Yes>ret=Yes;get=A/stored|No>ret=No;get=A/stored|', Out, 'ConfirmationDialog_VL_none_invis_ModOut');
    end;

    [Test]
    [HandlerFunctions('H185')]
    procedure ConfirmationDialog_SR_none_invis_FindF()
    begin
        Initialize();
        State := 'FindF';
        Out := One185('SR', '');
        Out += One185('SR', 'Yes');
        Out += One185('SR', 'No');
        Assert.AreEqual('has=Yes,No,;ret=Cancel;rec=A/caller|Yes>ret=Yes;rec=/|No>ret=No;rec=/|', Out, 'ConfirmationDialog_SR_none_invis_FindF');
    end;

    [Test]
    [HandlerFunctions('H185')]
    procedure ConfirmationDialog_S0_none_invis_FindF()
    begin
        Initialize();
        State := 'FindF';
        Out := One185('S0', '');
        Out += One185('S0', 'Yes');
        Out += One185('S0', 'No');
        Assert.AreEqual('has=Yes,No,;ret=Cancel;rec=A/caller|Yes>ret=Yes;rec=/|No>ret=No;rec=/|', Out, 'ConfirmationDialog_S0_none_invis_FindF');
    end;

    [Test]
    [HandlerFunctions('H185')]
    procedure ConfirmationDialog_VL_none_invis_FindF()
    begin
        Initialize();
        State := 'FindF';
        Out := One185('VL', '');
        Out += One185('VL', 'Yes');
        Out += One185('VL', 'No');
        Assert.AreEqual('has=Yes,No,;ret=Cancel;get=/|Yes>ret=Yes;get=/|No>ret=No;get=/|', Out, 'ConfirmationDialog_VL_none_invis_FindF');
    end;

    [Test]
    [HandlerFunctions('H186')]
    procedure ConfirmationDialog_SRStmt_true_invis_FindF()
    begin
        Initialize();
        State := 'FindF';
        Out := One186('SRStmt', '');
        Out += One186('SRStmt', 'Yes');
        Out += One186('SRStmt', 'No');
        Assert.AreEqual('has=Yes,No,;rec=A/caller|Yes>rec=A/caller|No>rec=A/caller|', Out, 'ConfirmationDialog_SRStmt_true_invis_FindF');
    end;

    [Test]
    [HandlerFunctions('H187')]
    procedure ConfirmationDialog_S0_false_part_FindF()
    begin
        Initialize();
        State := 'FindF';
        Out := One187('S0', '');
        Out += One187('S0', 'Yes');
        Out += One187('S0', 'No');
        Assert.AreEqual('has=Yes,No,;ret=Cancel;rec=A/caller|Yes>ret=Yes;rec=/|No>ret=No;rec=/|', Out, 'ConfirmationDialog_S0_false_part_FindF');
    end;

    local procedure One184(Form: Text; DoAct: Text) Result: Text
    var
        Row: Record "BA T184";
        Got2: Record "BA T184";
        Pg: Page "BA P184";
        Ret: Action;
    begin
        Row.DeleteAll();
        if not (State in ['Empty', 'NewE']) then begin
            Row."Code" := 'A';
            Row.Name := 'stored';
            Row.Grp := 'A';
            Row.Insert();
        end;
        Commit();
        Clear(Row);
        if Row.FindFirst() then;
        if Row."Code" = '' then
            Row."Code" := 'PRE';
        Row.Name := 'caller';
        Got2."Code" := 'PRE';
        Got2.Name := 'caller';
        Act := DoAct;
        Got := '';
        if Act <> '' then
            Result := Act + '>';
        case Form of
            'S':
                begin
                    Ret := Page.RunModal(Page::"BA P184");
                    Got += 'ret=' + Format(Ret);
                end;
            'SR':
                begin
                    Ret := Page.RunModal(Page::"BA P184", Row);
                    Got += 'ret=' + Format(Ret) + ';rec=' + Row."Code" + '/' + Row.Name;
                end;
            'S0':
                begin
                    Ret := Page.RunModal(0, Row);
                    Got += 'ret=' + Format(Ret) + ';rec=' + Row."Code" + '/' + Row.Name;
                end;
            'VL':
                begin
                    Pg.LookupMode(true);
                    Ret := Pg.RunModal();
                    Pg.GetRecord(Got2);
                    Got += 'ret=' + Format(Ret) + ';get=' + Got2."Code" + '/' + Got2.Name;
                end;
            'SStmt':
                begin
                    Page.RunModal(Page::"BA P184");
                end;
            'V':
                begin
                    Ret := Pg.RunModal();
                    Pg.GetRecord(Got2);
                    Got += 'ret=' + Format(Ret) + ';get=' + Got2."Code" + '/' + Got2.Name;
                end;
        end;
        Result += Got + '|';
    end;

    [ModalPageHandler]
    procedure H184(var P: TestPage "BA P184")
    var
        I: Integer;
        E: Boolean;
        V: Boolean;
    begin
        ChangeRow(Database::"BA T184");
        if State in ['NewE', 'NewR'] then
            if TryNew184(P) then
                Got += 'new=ok;'
            else
                Got += 'new=!' + GetLastErrorCode() + ';';
        if Act = '' then begin
            Got += 'has=';
            for I := 1 to 4 do
                if TryRead184(P, I, E, V) then
                    AddFound(I, E, V)
                else
                    AddMissing(I);
            Got += ';';
        end else
            if not TryInvoke184(P, Act) then
                Got += 'invoke=!' + GetLastErrorCode() + ';';
    end;

    [TryFunction]
    local procedure TryNew184(var P: TestPage "BA P184")
    begin
        P.New();
    end;

    [TryFunction]
    local procedure TryRead184(var P: TestPage "BA P184"; I: Integer; var E: Boolean; var V: Boolean)
    begin
        case I of
            1:
                begin
                    E := P.OK().Enabled();
                    V := P.OK().Visible();
                end;
            2:
                begin
                    E := P.Cancel().Enabled();
                    V := P.Cancel().Visible();
                end;
            3:
                begin
                    E := P.Yes().Enabled();
                    V := P.Yes().Visible();
                end;
            4:
                begin
                    E := P.No().Enabled();
                    V := P.No().Visible();
                end;
        end;
    end;

    [TryFunction]
    local procedure TryInvoke184(var P: TestPage "BA P184"; Which: Text)
    begin
        case Which of
            'OK':
                P.OK().Invoke();
            'Cancel':
                P.Cancel().Invoke();
            'Yes':
                P.Yes().Invoke();
            'No':
                P.No().Invoke();
        end;
    end;

    local procedure One185(Form: Text; DoAct: Text) Result: Text
    var
        Row: Record "BA T185";
        Got2: Record "BA T185";
        Pg: Page "BA P185";
        Ret: Action;
    begin
        Row.DeleteAll();
        if not (State in ['Empty', 'NewE']) then begin
            Row."Code" := 'A';
            Row.Name := 'stored';
            Row.Grp := 'A';
            Row.Insert();
        end;
        Commit();
        Clear(Row);
        if Row.FindFirst() then;
        if Row."Code" = '' then
            Row."Code" := 'PRE';
        Row.Name := 'caller';
        Got2."Code" := 'PRE';
        Got2.Name := 'caller';
        Act := DoAct;
        Got := '';
        if Act <> '' then
            Result := Act + '>';
        case Form of
            'SR':
                begin
                    Ret := Page.RunModal(Page::"BA P185", Row);
                    Got += 'ret=' + Format(Ret) + ';rec=' + Row."Code" + '/' + Row.Name;
                end;
            'S0':
                begin
                    Ret := Page.RunModal(0, Row);
                    Got += 'ret=' + Format(Ret) + ';rec=' + Row."Code" + '/' + Row.Name;
                end;
            'VL':
                begin
                    Pg.LookupMode(true);
                    Ret := Pg.RunModal();
                    Pg.GetRecord(Got2);
                    Got += 'ret=' + Format(Ret) + ';get=' + Got2."Code" + '/' + Got2.Name;
                end;
        end;
        Result += Got + '|';
    end;

    [ModalPageHandler]
    procedure H185(var P: TestPage "BA P185")
    var
        I: Integer;
        E: Boolean;
        V: Boolean;
    begin
        if Act = '' then begin
            Got += 'has=';
            for I := 1 to 4 do
                if TryRead185(P, I, E, V) then
                    AddFound(I, E, V)
                else
                    AddMissing(I);
            Got += ';';
        end else
            if not TryInvoke185(P, Act) then
                Got += 'invoke=!' + GetLastErrorCode() + ';';
    end;

    [TryFunction]
    local procedure TryRead185(var P: TestPage "BA P185"; I: Integer; var E: Boolean; var V: Boolean)
    begin
        case I of
            1:
                begin
                    E := P.OK().Enabled();
                    V := P.OK().Visible();
                end;
            2:
                begin
                    E := P.Cancel().Enabled();
                    V := P.Cancel().Visible();
                end;
            3:
                begin
                    E := P.Yes().Enabled();
                    V := P.Yes().Visible();
                end;
            4:
                begin
                    E := P.No().Enabled();
                    V := P.No().Visible();
                end;
        end;
    end;

    [TryFunction]
    local procedure TryInvoke185(var P: TestPage "BA P185"; Which: Text)
    begin
        case Which of
            'OK':
                P.OK().Invoke();
            'Cancel':
                P.Cancel().Invoke();
            'Yes':
                P.Yes().Invoke();
            'No':
                P.No().Invoke();
        end;
    end;

    local procedure One186(Form: Text; DoAct: Text) Result: Text
    var
        Row: Record "BA Row";
    begin
        Row.DeleteAll();
        if not (State in ['Empty', 'NewE']) then begin
            Row."Code" := 'A';
            Row.Name := 'stored';
            Row.Grp := 'A';
            Row.Insert();
        end;
        Commit();
        Clear(Row);
        if Row.FindFirst() then;
        if Row."Code" = '' then
            Row."Code" := 'PRE';
        Row.Name := 'caller';
        Act := DoAct;
        Got := '';
        if Act <> '' then
            Result := Act + '>';
        Page.RunModal(Page::"BA P186", Row);
        Got += 'rec=' + Row."Code" + '/' + Row.Name;
        Result += Got + '|';
    end;

    [ModalPageHandler]
    procedure H186(var P: TestPage "BA P186")
    var
        I: Integer;
        E: Boolean;
        V: Boolean;
    begin
        if Act = '' then begin
            Got += 'has=';
            for I := 1 to 4 do
                if TryRead186(P, I, E, V) then
                    AddFound(I, E, V)
                else
                    AddMissing(I);
            Got += ';';
        end else
            if not TryInvoke186(P, Act) then
                Got += 'invoke=!' + GetLastErrorCode() + ';';
    end;

    [TryFunction]
    local procedure TryRead186(var P: TestPage "BA P186"; I: Integer; var E: Boolean; var V: Boolean)
    begin
        case I of
            1:
                begin
                    E := P.OK().Enabled();
                    V := P.OK().Visible();
                end;
            2:
                begin
                    E := P.Cancel().Enabled();
                    V := P.Cancel().Visible();
                end;
            3:
                begin
                    E := P.Yes().Enabled();
                    V := P.Yes().Visible();
                end;
            4:
                begin
                    E := P.No().Enabled();
                    V := P.No().Visible();
                end;
        end;
    end;

    [TryFunction]
    local procedure TryInvoke186(var P: TestPage "BA P186"; Which: Text)
    begin
        case Which of
            'OK':
                P.OK().Invoke();
            'Cancel':
                P.Cancel().Invoke();
            'Yes':
                P.Yes().Invoke();
            'No':
                P.No().Invoke();
        end;
    end;

    local procedure One187(Form: Text; DoAct: Text) Result: Text
    var
        Row: Record "BA T187";
        Ret: Action;
    begin
        Row.DeleteAll();
        if not (State in ['Empty', 'NewE']) then begin
            Row."Code" := 'A';
            Row.Name := 'stored';
            Row.Grp := 'A';
            Row.Insert();
        end;
        Commit();
        Clear(Row);
        if Row.FindFirst() then;
        if Row."Code" = '' then
            Row."Code" := 'PRE';
        Row.Name := 'caller';
        Act := DoAct;
        Got := '';
        if Act <> '' then
            Result := Act + '>';
        Ret := Page.RunModal(0, Row);
        Got += 'ret=' + Format(Ret) + ';rec=' + Row."Code" + '/' + Row.Name;
        Result += Got + '|';
    end;

    [ModalPageHandler]
    procedure H187(var P: TestPage "BA P187")
    var
        I: Integer;
        E: Boolean;
        V: Boolean;
    begin
        if Act = '' then begin
            Got += 'has=';
            for I := 1 to 4 do
                if TryRead187(P, I, E, V) then
                    AddFound(I, E, V)
                else
                    AddMissing(I);
            Got += ';';
        end else
            if not TryInvoke187(P, Act) then
                Got += 'invoke=!' + GetLastErrorCode() + ';';
    end;

    [TryFunction]
    local procedure TryRead187(var P: TestPage "BA P187"; I: Integer; var E: Boolean; var V: Boolean)
    begin
        case I of
            1:
                begin
                    E := P.OK().Enabled();
                    V := P.OK().Visible();
                end;
            2:
                begin
                    E := P.Cancel().Enabled();
                    V := P.Cancel().Visible();
                end;
            3:
                begin
                    E := P.Yes().Enabled();
                    V := P.Yes().Visible();
                end;
            4:
                begin
                    E := P.No().Enabled();
                    V := P.No().Visible();
                end;
        end;
    end;

    [TryFunction]
    local procedure TryInvoke187(var P: TestPage "BA P187"; Which: Text)
    begin
        case Which of
            'OK':
                P.OK().Invoke();
            'Cancel':
                P.Cancel().Invoke();
            'Yes':
                P.Yes().Invoke();
            'No':
                P.No().Invoke();
        end;
    end;

    local procedure AddFound(I: Integer; E: Boolean; V: Boolean)
    begin
        if E and V then
            Got += ActionName(I)
        else
            Got += ActionName(I) + '=' + Format(E, 0, 9) + Format(V, 0, 9);
        Got += ',';
    end;

    local procedure AddMissing(I: Integer)
    begin
        if GetLastErrorCode() <> 'TestActionNotFound' then
            Got += ActionName(I) + '=!' + GetLastErrorCode() + ',';
    end;

    local procedure ActionName(I: Integer): Text
    begin
        exit(SelectStr(I, 'OK,Cancel,Yes,No'));
    end;

    local procedure ChangeRow(TableNo: Integer)
    var
        Ref: RecordRef;
    begin
        if not (State in ['Del', 'ModOut']) then
            exit;
        Ref.Open(TableNo);
        Ref.FindFirst();
        if State = 'Del' then
            Ref.Delete()
        else begin
            Ref.Field(3).Value('B');
            Ref.Modify();
        end;
    end;
}
