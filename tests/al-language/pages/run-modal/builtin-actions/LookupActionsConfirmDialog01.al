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

table 76322 "BA T163"
{
    DataClassification = SystemMetadata;
    LookupPageId = "BA P163";
    fields
    {
        field(1; "Code"; Code[10]) { }
        field(2; Name; Text[30]) { }
        field(3; Grp; Code[10]) { }
    }
    keys { key(PK; "Code") { Clustered = true; } }
}

page 76390 "BA P163"
{
    PageType = ConfirmationDialog;
    SourceTable = "BA T163";
    SourceTableView = where(Grp = const('A'));
    ApplicationArea = All;
    layout
    {
        area(Content)
        {
            group(G) { field("Code"; Rec."Code") { ApplicationArea = All; } field(Name; Rec.Name) { ApplicationArea = All; } }
        }
    }
    trigger OnOpenPage()
    begin
        CurrPage.LookupMode(false);
    end;
}

table 76323 "BA T164"
{
    DataClassification = SystemMetadata;
    LookupPageId = "BA P164";
    fields
    {
        field(1; "Code"; Code[10]) { }
        field(2; Name; Text[30]) { }
        field(3; Grp; Code[10]) { }
    }
    keys { key(PK; "Code") { Clustered = true; } }
}

page 76391 "BA P164"
{
    PageType = ConfirmationDialog;
    SourceTable = "BA T164";
    SourceTableView = where(Grp = const('A'));
    ApplicationArea = All;
    layout
    {
        area(Content)
        {
            group(G) { field("Code"; Rec."Code") { ApplicationArea = All; } field(Name; Rec.Name) { ApplicationArea = All; } }
        }
    }
}

table 76324 "BA T165"
{
    DataClassification = SystemMetadata;
    LookupPageId = "BA P165";
    fields
    {
        field(1; "Code"; Code[10]) { }
        field(2; Name; Text[30]) { }
        field(3; Grp; Code[10]) { }
    }
    keys { key(PK; "Code") { Clustered = true; } }
}

page 76392 "BA P165"
{
    PageType = ConfirmationDialog;
    SourceTable = "BA T165";
    SourceTableView = where(Grp = const('A'));
    ApplicationArea = All;
    layout
    {
        area(Content)
        {
            group(G) { field("Code"; Rec."Code") { ApplicationArea = All; } field(Name; Rec.Name) { ApplicationArea = All; } }
        }
    }
    trigger OnFindRecord(Which: Text): Boolean
    begin
        exit(false);
    end;
}

page 76393 "BA P166"
{
    PageType = ConfirmationDialog;
    SourceTable = "BA Row";
    SourceTableView = where(Grp = const('A'));
    ApplicationArea = All;
    layout
    {
        area(Content)
        {
            group(G) { field("Code"; Rec."Code") { ApplicationArea = All; } field(Name; Rec.Name) { ApplicationArea = All; } }
        }
    }
    trigger OnOpenPage()
    begin
        CurrPage.LookupMode(true);
    end;
}

page 76394 "BA P167"
{
    PageType = ConfirmationDialog;
    SourceTable = "BA Row";
    SourceTableView = where(Grp = const('A'));
    ApplicationArea = All;
    layout
    {
        area(Content)
        {
            repeater(Rows) { field("Code"; Rec."Code") { ApplicationArea = All; } field(Name; Rec.Name) { ApplicationArea = All; } }
        }
    }
    trigger OnOpenPage()
    begin
        CurrPage.LookupMode(false);
    end;
}

codeunit 76441 "BA ConfirmDialog Actions 1"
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
    [HandlerFunctions('H163')]
    procedure ConfirmationDialog_S0_false_none_Empty()
    begin
        Initialize();
        State := 'Empty';
        Out := One163('S0', '');
        Out += One163('S0', 'Yes');
        Out += One163('S0', 'No');
        Assert.AreEqual('has=Yes,No,;ret=Cancel;rec=PRE/caller|Yes>ret=Yes;rec=PRE/caller|No>ret=No;rec=PRE/caller|', Out, 'ConfirmationDialog_S0_false_none_Empty');
    end;

    [Test]
    procedure ConfirmationDialog_TR_none_none_Row()
    begin
        Initialize();
        State := 'Row';
        asserterror One164('TR', '');
        Assert.ExpectedError('Server page is already open.');
    end;

    [Test]
    [HandlerFunctions('H164')]
    procedure ConfirmationDialog_VL_none_none_Empty()
    begin
        Initialize();
        State := 'Empty';
        Out := One164('VL', '');
        Out += One164('VL', 'Yes');
        Out += One164('VL', 'No');
        Assert.AreEqual('has=Yes,No,;ret=Cancel;get=/|Yes>ret=Yes;get=/|No>ret=No;get=/|', Out, 'ConfirmationDialog_VL_none_none_Empty');
    end;

    [Test]
    [HandlerFunctions('H164')]
    procedure ConfirmationDialog_SStmt_none_none_Empty()
    begin
        Initialize();
        State := 'Empty';
        Out := One164('SStmt', '');
        Out += One164('SStmt', 'Yes');
        Out += One164('SStmt', 'No');
        Assert.AreEqual('has=Yes,No,;|Yes>|No>|', Out, 'ConfirmationDialog_SStmt_none_none_Empty');
    end;

    [Test]
    procedure ConfirmationDialog_TR_none_none_NewE()
    begin
        Initialize();
        State := 'NewE';
        asserterror One164('TR', '');
        Assert.ExpectedError('Server page is already open.');
    end;

    [Test]
    [HandlerFunctions('H164')]
    procedure ConfirmationDialog_SRStmt_none_none_NewE()
    begin
        Initialize();
        State := 'NewE';
        Out := One164('SRStmt', '');
        Out += One164('SRStmt', 'Yes');
        Out += One164('SRStmt', 'No');
        Assert.AreEqual('new=ok;has=Yes,No,;rec=PRE/caller|Yes>new=ok;rec=PRE/caller|No>new=ok;rec=PRE/caller|', Out, 'ConfirmationDialog_SRStmt_none_none_NewE');
    end;

    [Test]
    [HandlerFunctions('H164')]
    procedure ConfirmationDialog_SR_none_none_Del()
    begin
        Initialize();
        State := 'Del';
        Out := One164('SR', '');
        Out += One164('SR', 'Yes');
        Out += One164('SR', 'No');
        Assert.AreEqual('has=Yes,No,;ret=Cancel;rec=A/caller|Yes>ret=Yes;rec=A/stored|No>ret=No;rec=A/stored|', Out, 'ConfirmationDialog_SR_none_none_Del');
    end;

    [Test]
    [HandlerFunctions('H164')]
    procedure ConfirmationDialog_S0_none_none_Del()
    begin
        Initialize();
        State := 'Del';
        Out := One164('S0', '');
        Out += One164('S0', 'Yes');
        Out += One164('S0', 'No');
        Assert.AreEqual('has=Yes,No,;ret=Cancel;rec=A/caller|Yes>ret=Yes;rec=A/stored|No>ret=No;rec=A/stored|', Out, 'ConfirmationDialog_S0_none_none_Del');
    end;

    [Test]
    [HandlerFunctions('H164')]
    procedure ConfirmationDialog_VL_none_none_Del()
    begin
        Initialize();
        State := 'Del';
        Out := One164('VL', '');
        Out += One164('VL', 'Yes');
        Out += One164('VL', 'No');
        Assert.AreEqual('has=Yes,No,;ret=Cancel;get=A/stored|Yes>ret=Yes;get=A/stored|No>ret=No;get=A/stored|', Out, 'ConfirmationDialog_VL_none_none_Del');
    end;

    [Test]
    [HandlerFunctions('H164')]
    procedure ConfirmationDialog_SR_none_none_ModOut()
    begin
        Initialize();
        State := 'ModOut';
        Out := One164('SR', '');
        Out += One164('SR', 'Yes');
        Out += One164('SR', 'No');
        Assert.AreEqual('has=Yes,No,;ret=Cancel;rec=A/caller|Yes>ret=Yes;rec=A/stored|No>ret=No;rec=A/stored|', Out, 'ConfirmationDialog_SR_none_none_ModOut');
    end;

    [Test]
    [HandlerFunctions('H164')]
    procedure ConfirmationDialog_S0_none_none_ModOut()
    begin
        Initialize();
        State := 'ModOut';
        Out := One164('S0', '');
        Out += One164('S0', 'Yes');
        Out += One164('S0', 'No');
        Assert.AreEqual('has=Yes,No,;ret=Cancel;rec=A/caller|Yes>ret=Yes;rec=A/stored|No>ret=No;rec=A/stored|', Out, 'ConfirmationDialog_S0_none_none_ModOut');
    end;

    [Test]
    [HandlerFunctions('H164')]
    procedure ConfirmationDialog_VL_none_none_ModOut()
    begin
        Initialize();
        State := 'ModOut';
        Out := One164('VL', '');
        Out += One164('VL', 'Yes');
        Out += One164('VL', 'No');
        Assert.AreEqual('has=Yes,No,;ret=Cancel;get=A/stored|Yes>ret=Yes;get=A/stored|No>ret=No;get=A/stored|', Out, 'ConfirmationDialog_VL_none_none_ModOut');
    end;

    [Test]
    [HandlerFunctions('H164')]
    procedure ConfirmationDialog_SRStmt_none_none_ModOut()
    begin
        Initialize();
        State := 'ModOut';
        Out := One164('SRStmt', '');
        Out += One164('SRStmt', 'Yes');
        Out += One164('SRStmt', 'No');
        Assert.AreEqual('has=Yes,No,;rec=A/caller|Yes>rec=A/caller|No>rec=A/caller|', Out, 'ConfirmationDialog_SRStmt_none_none_ModOut');
    end;

    [Test]
    [HandlerFunctions('H165')]
    procedure ConfirmationDialog_SR_none_none_FindF()
    begin
        Initialize();
        State := 'FindF';
        Out := One165('SR', '');
        Out += One165('SR', 'Yes');
        Out += One165('SR', 'No');
        Assert.AreEqual('has=Yes,No,;ret=Cancel;rec=A/caller|Yes>ret=Yes;rec=/|No>ret=No;rec=/|', Out, 'ConfirmationDialog_SR_none_none_FindF');
    end;

    [Test]
    [HandlerFunctions('H165')]
    procedure ConfirmationDialog_S0_none_none_FindF()
    begin
        Initialize();
        State := 'FindF';
        Out := One165('S0', '');
        Out += One165('S0', 'Yes');
        Out += One165('S0', 'No');
        Assert.AreEqual('has=Yes,No,;ret=Cancel;rec=A/caller|Yes>ret=Yes;rec=/|No>ret=No;rec=/|', Out, 'ConfirmationDialog_S0_none_none_FindF');
    end;

    [Test]
    [HandlerFunctions('H165')]
    procedure ConfirmationDialog_VL_none_none_FindF()
    begin
        Initialize();
        State := 'FindF';
        Out := One165('VL', '');
        Out += One165('VL', 'Yes');
        Out += One165('VL', 'No');
        Assert.AreEqual('has=Yes,No,;ret=Cancel;get=/|Yes>ret=Yes;get=/|No>ret=No;get=/|', Out, 'ConfirmationDialog_VL_none_none_FindF');
    end;

    [Test]
    [HandlerFunctions('H166')]
    procedure ConfirmationDialog_SRStmt_true_none_NewR()
    begin
        Initialize();
        State := 'NewR';
        Out := One166('SRStmt', '');
        Out += One166('SRStmt', 'Yes');
        Out += One166('SRStmt', 'No');
        Assert.AreEqual('new=ok;has=Yes,No,;rec=A/caller|Yes>new=ok;rec=A/caller|No>new=ok;rec=A/caller|', Out, 'ConfirmationDialog_SRStmt_true_none_NewR');
    end;

    [Test]
    [HandlerFunctions('H167')]
    procedure ConfirmationDialog_SR_false_plain_NewR()
    begin
        Initialize();
        State := 'NewR';
        Out := One167('SR', '');
        Out += One167('SR', 'Yes');
        Out += One167('SR', 'No');
        Assert.AreEqual('new=ok;has=Yes,No,;ret=Cancel;rec=A/caller|Yes>new=ok;ret=Yes;rec=/|No>new=ok;ret=No;rec=/|', Out, 'ConfirmationDialog_SR_false_plain_NewR');
    end;

    local procedure One163(Form: Text; DoAct: Text) Result: Text
    var
        Row: Record "BA T163";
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
    procedure H163(var P: TestPage "BA P163")
    var
        I: Integer;
        E: Boolean;
        V: Boolean;
    begin
        if Act = '' then begin
            Got += 'has=';
            for I := 1 to 4 do
                if TryRead163(P, I, E, V) then
                    AddFound(I, E, V)
                else
                    AddMissing(I);
            Got += ';';
        end else
            if not TryInvoke163(P, Act) then
                Got += 'invoke=!' + GetLastErrorCode() + ';';
    end;

    [TryFunction]
    local procedure TryRead163(var P: TestPage "BA P163"; I: Integer; var E: Boolean; var V: Boolean)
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
    local procedure TryInvoke163(var P: TestPage "BA P163"; Which: Text)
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

    local procedure One164(Form: Text; DoAct: Text) Result: Text
    var
        Row: Record "BA T164";
        Got2: Record "BA T164";
        Pg: Page "BA P164";
        Host: Record "BA Host";
        HostPage: TestPage "BA Host Page";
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
                    Ret := Page.RunModal(Page::"BA P164", Row);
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
            'TR':
                begin
                    Host.DeleteAll();
                    Host.Insert();
                    Commit();
                    HostPage.OpenEdit();
                    HostPage.R164.Lookup();
                    Got += 'field=' + HostPage.R164.Value();
                    HostPage.Close();
                end;
            'SStmt':
                begin
                    Page.RunModal(Page::"BA P164");
                end;
            'SRStmt':
                begin
                    Page.RunModal(Page::"BA P164", Row);
                    Got += 'rec=' + Row."Code" + '/' + Row.Name;
                end;
        end;
        Result += Got + '|';
    end;

    [ModalPageHandler]
    procedure H164(var P: TestPage "BA P164")
    var
        I: Integer;
        E: Boolean;
        V: Boolean;
    begin
        ChangeRow(Database::"BA T164");
        if State in ['NewE', 'NewR'] then
            if TryNew164(P) then
                Got += 'new=ok;'
            else
                Got += 'new=!' + GetLastErrorCode() + ';';
        if Act = '' then begin
            Got += 'has=';
            for I := 1 to 4 do
                if TryRead164(P, I, E, V) then
                    AddFound(I, E, V)
                else
                    AddMissing(I);
            Got += ';';
        end else
            if not TryInvoke164(P, Act) then
                Got += 'invoke=!' + GetLastErrorCode() + ';';
    end;

    [TryFunction]
    local procedure TryNew164(var P: TestPage "BA P164")
    begin
        P.New();
    end;

    [TryFunction]
    local procedure TryRead164(var P: TestPage "BA P164"; I: Integer; var E: Boolean; var V: Boolean)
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
    local procedure TryInvoke164(var P: TestPage "BA P164"; Which: Text)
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

    local procedure One165(Form: Text; DoAct: Text) Result: Text
    var
        Row: Record "BA T165";
        Got2: Record "BA T165";
        Pg: Page "BA P165";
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
                    Ret := Page.RunModal(Page::"BA P165", Row);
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
    procedure H165(var P: TestPage "BA P165")
    var
        I: Integer;
        E: Boolean;
        V: Boolean;
    begin
        if Act = '' then begin
            Got += 'has=';
            for I := 1 to 4 do
                if TryRead165(P, I, E, V) then
                    AddFound(I, E, V)
                else
                    AddMissing(I);
            Got += ';';
        end else
            if not TryInvoke165(P, Act) then
                Got += 'invoke=!' + GetLastErrorCode() + ';';
    end;

    [TryFunction]
    local procedure TryRead165(var P: TestPage "BA P165"; I: Integer; var E: Boolean; var V: Boolean)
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
    local procedure TryInvoke165(var P: TestPage "BA P165"; Which: Text)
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

    local procedure One166(Form: Text; DoAct: Text) Result: Text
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
        Page.RunModal(Page::"BA P166", Row);
        Got += 'rec=' + Row."Code" + '/' + Row.Name;
        Result += Got + '|';
    end;

    [ModalPageHandler]
    procedure H166(var P: TestPage "BA P166")
    var
        I: Integer;
        E: Boolean;
        V: Boolean;
    begin
        if State in ['NewE', 'NewR'] then
            if TryNew166(P) then
                Got += 'new=ok;'
            else
                Got += 'new=!' + GetLastErrorCode() + ';';
        if Act = '' then begin
            Got += 'has=';
            for I := 1 to 4 do
                if TryRead166(P, I, E, V) then
                    AddFound(I, E, V)
                else
                    AddMissing(I);
            Got += ';';
        end else
            if not TryInvoke166(P, Act) then
                Got += 'invoke=!' + GetLastErrorCode() + ';';
    end;

    [TryFunction]
    local procedure TryNew166(var P: TestPage "BA P166")
    begin
        P.New();
    end;

    [TryFunction]
    local procedure TryRead166(var P: TestPage "BA P166"; I: Integer; var E: Boolean; var V: Boolean)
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
    local procedure TryInvoke166(var P: TestPage "BA P166"; Which: Text)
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

    local procedure One167(Form: Text; DoAct: Text) Result: Text
    var
        Row: Record "BA Row";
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
        Ret := Page.RunModal(Page::"BA P167", Row);
        Got += 'ret=' + Format(Ret) + ';rec=' + Row."Code" + '/' + Row.Name;
        Result += Got + '|';
    end;

    [ModalPageHandler]
    procedure H167(var P: TestPage "BA P167")
    var
        I: Integer;
        E: Boolean;
        V: Boolean;
    begin
        if State in ['NewE', 'NewR'] then
            if TryNew167(P) then
                Got += 'new=ok;'
            else
                Got += 'new=!' + GetLastErrorCode() + ';';
        if Act = '' then begin
            Got += 'has=';
            for I := 1 to 4 do
                if TryRead167(P, I, E, V) then
                    AddFound(I, E, V)
                else
                    AddMissing(I);
            Got += ';';
        end else
            if not TryInvoke167(P, Act) then
                Got += 'invoke=!' + GetLastErrorCode() + ';';
    end;

    [TryFunction]
    local procedure TryNew167(var P: TestPage "BA P167")
    begin
        P.New();
    end;

    [TryFunction]
    local procedure TryRead167(var P: TestPage "BA P167"; I: Integer; var E: Boolean; var V: Boolean)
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
    local procedure TryInvoke167(var P: TestPage "BA P167"; Which: Text)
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
