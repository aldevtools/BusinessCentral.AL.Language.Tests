// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testaction/testaction-enabled-method
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/page/page-runmodal--method
// Scope: in-scope (Cloud). TestPage in a ModalPageHandler.
// Fixtures used: own tables, pages and test codeunit of this file, the shared row table and host page of
//   LookupActionsCommon.al, Library Assert.
// Probe (values observed on BC 28.5; not observed on BC 27 or 29). Area: which of the built-in OK, Cancel, Yes and No
//   actions a modal page with PageType NavigatePage has, what Invoke() of each returns, and what the caller's record holds.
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

table 76296 "BA T140"
{
    DataClassification = SystemMetadata;
    LookupPageId = "BA P140";
    fields
    {
        field(1; "Code"; Code[10]) { }
        field(2; Name; Text[30]) { }
        field(3; Grp; Code[10]) { }
    }
    keys { key(PK; "Code") { Clustered = true; } }
}

page 76366 "BA P140"
{
    PageType = NavigatePage;
    SourceTable = "BA T140";
    SourceTableView = where(Grp = const('A'));
    ApplicationArea = All;
    layout
    {
        area(Content)
        {
            repeater(Rows) { field("Code"; Rec."Code") { ApplicationArea = All; } field(Name; Rec.Name) { ApplicationArea = All; } }
        }
    }
}

table 76297 "BA T141"
{
    DataClassification = SystemMetadata;
    LookupPageId = "BA P141";
    fields
    {
        field(1; "Code"; Code[10]) { }
        field(2; Name; Text[30]) { }
        field(3; Grp; Code[10]) { }
    }
    keys { key(PK; "Code") { Clustered = true; } }
}

page 76367 "BA P141"
{
    PageType = NavigatePage;
    SourceTable = "BA T141";
    SourceTableView = where(Grp = const('A'));
    ApplicationArea = All;
    layout
    {
        area(Content)
        {
            repeater(Rows) { field("Code"; Rec."Code") { ApplicationArea = All; } field(Name; Rec.Name) { ApplicationArea = All; } }
        }
    }
    trigger OnFindRecord(Which: Text): Boolean
    begin
        exit(false);
    end;
}

page 76368 "BA P142"
{
    PageType = NavigatePage;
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
        CurrPage.LookupMode(true);
    end;
}

page 76369 "BA P143"
{
    PageType = NavigatePage;
    SourceTable = "BA Row";
    SourceTableView = where(Grp = const('A'));
    ApplicationArea = All;
    layout
    {
        area(Content)
        {
            group(G) { repeater(Rows) { field("Code"; Rec."Code") { ApplicationArea = All; } field(Name; Rec.Name) { ApplicationArea = All; } } }
        }
    }
    trigger OnOpenPage()
    begin
        CurrPage.LookupMode(false);
    end;
}

table 76298 "BA T144"
{
    DataClassification = SystemMetadata;
    LookupPageId = "BA P144";
    fields
    {
        field(1; "Code"; Code[10]) { }
        field(2; Name; Text[30]) { }
        field(3; Grp; Code[10]) { }
    }
    keys { key(PK; "Code") { Clustered = true; } }
}

page 76370 "BA P144"
{
    PageType = NavigatePage;
    SourceTable = "BA T144";
    SourceTableView = where(Grp = const('A'));
    ApplicationArea = All;
    layout
    {
        area(Content)
        {
            group(G) { repeater(Rows) { field("Code"; Rec."Code") { ApplicationArea = All; } field(Name; Rec.Name) { ApplicationArea = All; } } }
        }
    }
}

codeunit 76412 "BA NavigatePage Actions 2"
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
    [HandlerFunctions('H140')]
    procedure NavigatePage_SRStmt_none_plain_Row()
    begin
        Initialize();
        State := 'Row';
        Out := One140('SRStmt', '');
        Out += One140('SRStmt', 'OK');
        Assert.AreEqual('has=OK,;rec=A/caller|OK>rec=A/caller|', Out, 'NavigatePage_SRStmt_none_plain_Row');
    end;

    [Test]
    [HandlerFunctions('H140')]
    procedure NavigatePage_VL_none_plain_Empty()
    begin
        Initialize();
        State := 'Empty';
        Out := One140('VL', '');
        Out += One140('VL', 'OK');
        Assert.AreEqual('has=OK,;ret=OK;get=/|OK>ret=OK;get=/|', Out, 'NavigatePage_VL_none_plain_Empty');
    end;

    [Test]
    [HandlerFunctions('H140')]
    procedure NavigatePage_V_none_plain_Empty()
    begin
        Initialize();
        State := 'Empty';
        Out := One140('V', '');
        Out += One140('V', 'OK');
        Assert.AreEqual('has=OK,;ret=OK;get=/|OK>ret=OK;get=/|', Out, 'NavigatePage_V_none_plain_Empty');
    end;

    [Test]
    procedure NavigatePage_TR_none_plain_NewE()
    begin
        Initialize();
        State := 'NewE';
        asserterror One140('TR', '');
        Assert.ExpectedError('Server page is already open.');
    end;

    [Test]
    [HandlerFunctions('H140')]
    procedure NavigatePage_SStmt_none_plain_NewE()
    begin
        Initialize();
        State := 'NewE';
        Out := One140('SStmt', '');
        Out += One140('SStmt', 'OK');
        Assert.AreEqual('new=ok;has=OK,;|OK>new=ok;|', Out, 'NavigatePage_SStmt_none_plain_NewE');
    end;

    [Test]
    [HandlerFunctions('H140')]
    procedure NavigatePage_SR_none_plain_Del()
    begin
        Initialize();
        State := 'Del';
        Out := One140('SR', '');
        Out += One140('SR', 'OK');
        Assert.AreEqual('has=OK,;ret=OK;rec=A/stored|OK>ret=OK;rec=A/stored|', Out, 'NavigatePage_SR_none_plain_Del');
    end;

    [Test]
    [HandlerFunctions('H140')]
    procedure NavigatePage_S0_none_plain_Del()
    begin
        Initialize();
        State := 'Del';
        Out := One140('S0', '');
        Out += One140('S0', 'OK');
        Assert.AreEqual('has=OK,;ret=OK;rec=A/stored|OK>ret=OK;rec=A/stored|', Out, 'NavigatePage_S0_none_plain_Del');
    end;

    [Test]
    [HandlerFunctions('H140')]
    procedure NavigatePage_VL_none_plain_Del()
    begin
        Initialize();
        State := 'Del';
        Out := One140('VL', '');
        Out += One140('VL', 'OK');
        Assert.AreEqual('has=OK,;ret=OK;get=A/stored|OK>ret=OK;get=A/stored|', Out, 'NavigatePage_VL_none_plain_Del');
    end;

    [Test]
    [HandlerFunctions('H140')]
    procedure NavigatePage_SR_none_plain_ModOut()
    begin
        Initialize();
        State := 'ModOut';
        Out := One140('SR', '');
        Out += One140('SR', 'OK');
        Assert.AreEqual('has=OK,;ret=OK;rec=A/stored|OK>ret=OK;rec=A/stored|', Out, 'NavigatePage_SR_none_plain_ModOut');
    end;

    [Test]
    [HandlerFunctions('H140')]
    procedure NavigatePage_S0_none_plain_ModOut()
    begin
        Initialize();
        State := 'ModOut';
        Out := One140('S0', '');
        Out += One140('S0', 'OK');
        Assert.AreEqual('has=OK,;ret=OK;rec=A/stored|OK>ret=OK;rec=A/stored|', Out, 'NavigatePage_S0_none_plain_ModOut');
    end;

    [Test]
    [HandlerFunctions('H140')]
    procedure NavigatePage_VL_none_plain_ModOut()
    begin
        Initialize();
        State := 'ModOut';
        Out := One140('VL', '');
        Out += One140('VL', 'OK');
        Assert.AreEqual('has=OK,;ret=OK;get=A/stored|OK>ret=OK;get=A/stored|', Out, 'NavigatePage_VL_none_plain_ModOut');
    end;

    [Test]
    [HandlerFunctions('H141')]
    procedure NavigatePage_SR_none_plain_FindF()
    begin
        Initialize();
        State := 'FindF';
        Out := One141('SR', '');
        Out += One141('SR', 'OK');
        Assert.AreEqual('has=OK,;ret=OK;rec=/|OK>ret=OK;rec=/|', Out, 'NavigatePage_SR_none_plain_FindF');
    end;

    [Test]
    [HandlerFunctions('H141')]
    procedure NavigatePage_S0_none_plain_FindF()
    begin
        Initialize();
        State := 'FindF';
        Out := One141('S0', '');
        Out += One141('S0', 'OK');
        Assert.AreEqual('has=OK,;ret=OK;rec=/|OK>ret=OK;rec=/|', Out, 'NavigatePage_S0_none_plain_FindF');
    end;

    [Test]
    [HandlerFunctions('H141')]
    procedure NavigatePage_VL_none_plain_FindF()
    begin
        Initialize();
        State := 'FindF';
        Out := One141('VL', '');
        Out += One141('VL', 'OK');
        Assert.AreEqual('has=OK,;ret=OK;get=/|OK>ret=OK;get=/|', Out, 'NavigatePage_VL_none_plain_FindF');
    end;

    [Test]
    [HandlerFunctions('H142')]
    procedure NavigatePage_SStmt_true_plain_ModOut()
    begin
        Initialize();
        State := 'ModOut';
        Out := One142('SStmt', '');
        Out += One142('SStmt', 'OK');
        Assert.AreEqual('has=OK,;|OK>|', Out, 'NavigatePage_SStmt_true_plain_ModOut');
    end;

    [Test]
    [HandlerFunctions('H143')]
    procedure NavigatePage_SR_false_group_ModOut()
    begin
        Initialize();
        State := 'ModOut';
        Out := One143('SR', '');
        Out += One143('SR', 'OK');
        Assert.AreEqual('has=OK,;ret=OK;rec=A/stored|OK>ret=OK;rec=A/stored|', Out, 'NavigatePage_SR_false_group_ModOut');
    end;

    [Test]
    procedure NavigatePage_TR_none_group_Empty()
    begin
        Initialize();
        State := 'Empty';
        asserterror One144('TR', '');
        Assert.ExpectedError('Server page is already open.');
    end;

    [Test]
    [HandlerFunctions('H144')]
    procedure NavigatePage_SRStmt_none_group_Empty()
    begin
        Initialize();
        State := 'Empty';
        Out := One144('SRStmt', '');
        Out += One144('SRStmt', 'OK');
        Assert.AreEqual('has=OK,;rec=PRE/caller|OK>rec=PRE/caller|', Out, 'NavigatePage_SRStmt_none_group_Empty');
    end;

    [Test]
    [HandlerFunctions('H144')]
    procedure NavigatePage_S_none_group_NewE()
    begin
        Initialize();
        State := 'NewE';
        Out := One144('S', '');
        Out += One144('S', 'OK');
        Assert.AreEqual('new=ok;has=OK,;ret=OK|OK>new=ok;ret=OK|', Out, 'NavigatePage_S_none_group_NewE');
    end;

    [Test]
    [HandlerFunctions('H144')]
    procedure NavigatePage_V_none_group_NewE()
    begin
        Initialize();
        State := 'NewE';
        Out := One144('V', '');
        Out += One144('V', 'OK');
        Assert.AreEqual('new=ok;has=OK,;ret=OK;get=/|OK>new=ok;ret=OK;get=/|', Out, 'NavigatePage_V_none_group_NewE');
    end;

    [Test]
    [HandlerFunctions('H144')]
    procedure NavigatePage_SR_none_group_Del()
    begin
        Initialize();
        State := 'Del';
        Out := One144('SR', '');
        Out += One144('SR', 'OK');
        Assert.AreEqual('has=OK,;ret=OK;rec=A/stored|OK>ret=OK;rec=A/stored|', Out, 'NavigatePage_SR_none_group_Del');
    end;

    [Test]
    [HandlerFunctions('H144')]
    procedure NavigatePage_S0_none_group_Del()
    begin
        Initialize();
        State := 'Del';
        Out := One144('S0', '');
        Out += One144('S0', 'OK');
        Assert.AreEqual('has=OK,;ret=OK;rec=A/stored|OK>ret=OK;rec=A/stored|', Out, 'NavigatePage_S0_none_group_Del');
    end;

    [Test]
    [HandlerFunctions('H144')]
    procedure NavigatePage_VL_none_group_Del()
    begin
        Initialize();
        State := 'Del';
        Out := One144('VL', '');
        Out += One144('VL', 'OK');
        Assert.AreEqual('has=OK,;ret=OK;get=A/stored|OK>ret=OK;get=A/stored|', Out, 'NavigatePage_VL_none_group_Del');
    end;

    [Test]
    [HandlerFunctions('H144')]
    procedure NavigatePage_SR_none_group_ModOut()
    begin
        Initialize();
        State := 'ModOut';
        Out := One144('SR', '');
        Out += One144('SR', 'OK');
        Assert.AreEqual('has=OK,;ret=OK;rec=A/stored|OK>ret=OK;rec=A/stored|', Out, 'NavigatePage_SR_none_group_ModOut');
    end;

    [Test]
    [HandlerFunctions('H144')]
    procedure NavigatePage_S0_none_group_ModOut()
    begin
        Initialize();
        State := 'ModOut';
        Out := One144('S0', '');
        Out += One144('S0', 'OK');
        Assert.AreEqual('has=OK,;ret=OK;rec=A/stored|OK>ret=OK;rec=A/stored|', Out, 'NavigatePage_S0_none_group_ModOut');
    end;

    [Test]
    [HandlerFunctions('H144')]
    procedure NavigatePage_VL_none_group_ModOut()
    begin
        Initialize();
        State := 'ModOut';
        Out := One144('VL', '');
        Out += One144('VL', 'OK');
        Assert.AreEqual('has=OK,;ret=OK;get=A/stored|OK>ret=OK;get=A/stored|', Out, 'NavigatePage_VL_none_group_ModOut');
    end;

    local procedure One140(Form: Text; DoAct: Text) Result: Text
    var
        Row: Record "BA T140";
        Got2: Record "BA T140";
        Pg: Page "BA P140";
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
                    Ret := Page.RunModal(Page::"BA P140", Row);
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
                    HostPage.R140.Lookup();
                    Got += 'field=' + HostPage.R140.Value();
                    HostPage.Close();
                end;
            'SStmt':
                begin
                    Page.RunModal(Page::"BA P140");
                end;
            'SRStmt':
                begin
                    Page.RunModal(Page::"BA P140", Row);
                    Got += 'rec=' + Row."Code" + '/' + Row.Name;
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
    procedure H140(var P: TestPage "BA P140")
    var
        I: Integer;
        E: Boolean;
        V: Boolean;
    begin
        ChangeRow(Database::"BA T140");
        if State in ['NewE', 'NewR'] then
            if TryNew140(P) then
                Got += 'new=ok;'
            else
                Got += 'new=!' + GetLastErrorCode() + ';';
        if Act = '' then begin
            Got += 'has=';
            for I := 1 to 4 do
                if TryRead140(P, I, E, V) then
                    AddFound(I, E, V)
                else
                    AddMissing(I);
            Got += ';';
        end else
            if not TryInvoke140(P, Act) then
                Got += 'invoke=!' + GetLastErrorCode() + ';';
    end;

    [TryFunction]
    local procedure TryNew140(var P: TestPage "BA P140")
    begin
        P.New();
    end;

    [TryFunction]
    local procedure TryRead140(var P: TestPage "BA P140"; I: Integer; var E: Boolean; var V: Boolean)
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
    local procedure TryInvoke140(var P: TestPage "BA P140"; Which: Text)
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

    local procedure One141(Form: Text; DoAct: Text) Result: Text
    var
        Row: Record "BA T141";
        Got2: Record "BA T141";
        Pg: Page "BA P141";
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
                    Ret := Page.RunModal(Page::"BA P141", Row);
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
    procedure H141(var P: TestPage "BA P141")
    var
        I: Integer;
        E: Boolean;
        V: Boolean;
    begin
        if Act = '' then begin
            Got += 'has=';
            for I := 1 to 4 do
                if TryRead141(P, I, E, V) then
                    AddFound(I, E, V)
                else
                    AddMissing(I);
            Got += ';';
        end else
            if not TryInvoke141(P, Act) then
                Got += 'invoke=!' + GetLastErrorCode() + ';';
    end;

    [TryFunction]
    local procedure TryRead141(var P: TestPage "BA P141"; I: Integer; var E: Boolean; var V: Boolean)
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
    local procedure TryInvoke141(var P: TestPage "BA P141"; Which: Text)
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

    local procedure One142(Form: Text; DoAct: Text) Result: Text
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
        Page.RunModal(Page::"BA P142");
        Result += Got + '|';
    end;

    [ModalPageHandler]
    procedure H142(var P: TestPage "BA P142")
    var
        I: Integer;
        E: Boolean;
        V: Boolean;
    begin
        ChangeRow(Database::"BA Row");
        if Act = '' then begin
            Got += 'has=';
            for I := 1 to 4 do
                if TryRead142(P, I, E, V) then
                    AddFound(I, E, V)
                else
                    AddMissing(I);
            Got += ';';
        end else
            if not TryInvoke142(P, Act) then
                Got += 'invoke=!' + GetLastErrorCode() + ';';
    end;

    [TryFunction]
    local procedure TryRead142(var P: TestPage "BA P142"; I: Integer; var E: Boolean; var V: Boolean)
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
    local procedure TryInvoke142(var P: TestPage "BA P142"; Which: Text)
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

    local procedure One143(Form: Text; DoAct: Text) Result: Text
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
        Ret := Page.RunModal(Page::"BA P143", Row);
        Got += 'ret=' + Format(Ret) + ';rec=' + Row."Code" + '/' + Row.Name;
        Result += Got + '|';
    end;

    [ModalPageHandler]
    procedure H143(var P: TestPage "BA P143")
    var
        I: Integer;
        E: Boolean;
        V: Boolean;
    begin
        ChangeRow(Database::"BA Row");
        if Act = '' then begin
            Got += 'has=';
            for I := 1 to 4 do
                if TryRead143(P, I, E, V) then
                    AddFound(I, E, V)
                else
                    AddMissing(I);
            Got += ';';
        end else
            if not TryInvoke143(P, Act) then
                Got += 'invoke=!' + GetLastErrorCode() + ';';
    end;

    [TryFunction]
    local procedure TryRead143(var P: TestPage "BA P143"; I: Integer; var E: Boolean; var V: Boolean)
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
    local procedure TryInvoke143(var P: TestPage "BA P143"; Which: Text)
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

    local procedure One144(Form: Text; DoAct: Text) Result: Text
    var
        Row: Record "BA T144";
        Got2: Record "BA T144";
        Pg: Page "BA P144";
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
            'S':
                begin
                    Ret := Page.RunModal(Page::"BA P144");
                    Got += 'ret=' + Format(Ret);
                end;
            'SR':
                begin
                    Ret := Page.RunModal(Page::"BA P144", Row);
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
                    HostPage.R144.Lookup();
                    Got += 'field=' + HostPage.R144.Value();
                    HostPage.Close();
                end;
            'SRStmt':
                begin
                    Page.RunModal(Page::"BA P144", Row);
                    Got += 'rec=' + Row."Code" + '/' + Row.Name;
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
    procedure H144(var P: TestPage "BA P144")
    var
        I: Integer;
        E: Boolean;
        V: Boolean;
    begin
        ChangeRow(Database::"BA T144");
        if State in ['NewE', 'NewR'] then
            if TryNew144(P) then
                Got += 'new=ok;'
            else
                Got += 'new=!' + GetLastErrorCode() + ';';
        if Act = '' then begin
            Got += 'has=';
            for I := 1 to 4 do
                if TryRead144(P, I, E, V) then
                    AddFound(I, E, V)
                else
                    AddMissing(I);
            Got += ';';
        end else
            if not TryInvoke144(P, Act) then
                Got += 'invoke=!' + GetLastErrorCode() + ';';
    end;

    [TryFunction]
    local procedure TryNew144(var P: TestPage "BA P144")
    begin
        P.New();
    end;

    [TryFunction]
    local procedure TryRead144(var P: TestPage "BA P144"; I: Integer; var E: Boolean; var V: Boolean)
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
    local procedure TryInvoke144(var P: TestPage "BA P144"; Which: Text)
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
