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

page 76522 "BA Part160"
{
    PageType = ListPart;
    SourceTable = "BA T160";
    ApplicationArea = All;
    layout { area(Content) { repeater(Rows) { field("Code"; Rec."Code") { ApplicationArea = All; } field(Name; Rec.Name) { ApplicationArea = All; } } } }
}

table 76320 "BA T160"
{
    DataClassification = SystemMetadata;
    LookupPageId = "BA P160";
    fields
    {
        field(1; "Code"; Code[10]) { }
        field(2; Name; Text[30]) { }
        field(3; Grp; Code[10]) { }
    }
    keys { key(PK; "Code") { Clustered = true; } }
}

page 76387 "BA P160"
{
    PageType = NavigatePage;
    SourceTable = "BA T160";
    SourceTableView = where(Grp = const('A'));
    ApplicationArea = All;
    layout
    {
        area(Content)
        {
            group(G) { field("Code"; Rec."Code") { ApplicationArea = All; } field(Name; Rec.Name) { ApplicationArea = All; } } part(Lines; "BA Part160") { ApplicationArea = All; }
        }
    }
}

page 76523 "BA Part161"
{
    PageType = ListPart;
    SourceTable = "BA T161";
    ApplicationArea = All;
    layout { area(Content) { repeater(Rows) { field("Code"; Rec."Code") { ApplicationArea = All; } field(Name; Rec.Name) { ApplicationArea = All; } } } }
}

table 76321 "BA T161"
{
    DataClassification = SystemMetadata;
    LookupPageId = "BA P161";
    fields
    {
        field(1; "Code"; Code[10]) { }
        field(2; Name; Text[30]) { }
        field(3; Grp; Code[10]) { }
    }
    keys { key(PK; "Code") { Clustered = true; } }
}

page 76388 "BA P161"
{
    PageType = NavigatePage;
    SourceTable = "BA T161";
    SourceTableView = where(Grp = const('A'));
    ApplicationArea = All;
    layout
    {
        area(Content)
        {
            group(G) { field("Code"; Rec."Code") { ApplicationArea = All; } field(Name; Rec.Name) { ApplicationArea = All; } } part(Lines; "BA Part161") { ApplicationArea = All; }
        }
    }
    trigger OnFindRecord(Which: Text): Boolean
    begin
        exit(false);
    end;
}

page 76389 "BA P162"
{
    PageType = NavigatePage;
    SourceTable = "BA Row";
    SourceTableView = where(Grp = const('A'));
    ApplicationArea = All;
    layout
    {
        area(Content)
        {
            group(G) { field("Code"; Rec."Code") { ApplicationArea = All; } field(Name; Rec.Name) { ApplicationArea = All; } } part(Lines; "BA Part0") { ApplicationArea = All; }
        }
    }
    trigger OnOpenPage()
    begin
        CurrPage.LookupMode(true);
    end;
}

codeunit 76440 "BA NavigatePage Actions 6"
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
    [HandlerFunctions('H160')]
    procedure NavigatePage_SR_none_part_Empty()
    begin
        Initialize();
        State := 'Empty';
        Out := One160('SR', '');
        Out += One160('SR', 'OK');
        Assert.AreEqual('has=OK,;ret=OK;rec=/|OK>ret=OK;rec=/|', Out, 'NavigatePage_SR_none_part_Empty');
    end;

    [Test]
    [HandlerFunctions('H160')]
    procedure NavigatePage_SRStmt_none_part_Empty()
    begin
        Initialize();
        State := 'Empty';
        Out := One160('SRStmt', '');
        Out += One160('SRStmt', 'OK');
        Assert.AreEqual('has=OK,;rec=PRE/caller|OK>rec=PRE/caller|', Out, 'NavigatePage_SRStmt_none_part_Empty');
    end;

    [Test]
    [HandlerFunctions('H160')]
    procedure NavigatePage_S0_none_part_NewE()
    begin
        Initialize();
        State := 'NewE';
        Out := One160('S0', '');
        Out += One160('S0', 'OK');
        Assert.AreEqual('new=ok;has=OK,;ret=OK;rec=/|OK>new=ok;ret=OK;rec=/|', Out, 'NavigatePage_S0_none_part_NewE');
    end;

    [Test]
    [HandlerFunctions('H160')]
    procedure NavigatePage_V_none_part_NewE()
    begin
        Initialize();
        State := 'NewE';
        Out := One160('V', '');
        Out += One160('V', 'OK');
        Assert.AreEqual('new=ok;has=OK,;ret=OK;get=/|OK>new=ok;ret=OK;get=/|', Out, 'NavigatePage_V_none_part_NewE');
    end;

    [Test]
    [HandlerFunctions('H160')]
    procedure NavigatePage_SRStmt_none_part_NewR()
    begin
        Initialize();
        State := 'NewR';
        Out := One160('SRStmt', '');
        Out += One160('SRStmt', 'OK');
        Assert.AreEqual('new=ok;has=OK,;rec=A/caller|OK>new=ok;rec=A/caller|', Out, 'NavigatePage_SRStmt_none_part_NewR');
    end;

    [Test]
    [HandlerFunctions('H160')]
    procedure NavigatePage_SR_none_part_Del()
    begin
        Initialize();
        State := 'Del';
        Out := One160('SR', '');
        Out += One160('SR', 'OK');
        Assert.AreEqual('has=OK,;ret=OK;rec=A/stored|OK>ret=OK;rec=A/stored|', Out, 'NavigatePage_SR_none_part_Del');
    end;

    [Test]
    [HandlerFunctions('H160')]
    procedure NavigatePage_S0_none_part_Del()
    begin
        Initialize();
        State := 'Del';
        Out := One160('S0', '');
        Out += One160('S0', 'OK');
        Assert.AreEqual('has=OK,;ret=OK;rec=A/stored|OK>ret=OK;rec=A/stored|', Out, 'NavigatePage_S0_none_part_Del');
    end;

    [Test]
    [HandlerFunctions('H160')]
    procedure NavigatePage_VL_none_part_Del()
    begin
        Initialize();
        State := 'Del';
        Out := One160('VL', '');
        Out += One160('VL', 'OK');
        Assert.AreEqual('has=OK,;ret=OK;get=A/stored|OK>ret=OK;get=A/stored|', Out, 'NavigatePage_VL_none_part_Del');
    end;

    [Test]
    [HandlerFunctions('H160')]
    procedure NavigatePage_S_none_part_ModOut()
    begin
        Initialize();
        State := 'ModOut';
        Out := One160('S', '');
        Out += One160('S', 'OK');
        Assert.AreEqual('has=OK,;ret=OK|OK>ret=OK|', Out, 'NavigatePage_S_none_part_ModOut');
    end;

    [Test]
    [HandlerFunctions('H160')]
    procedure NavigatePage_SR_none_part_ModOut()
    begin
        Initialize();
        State := 'ModOut';
        Out := One160('SR', '');
        Out += One160('SR', 'OK');
        Assert.AreEqual('has=OK,;ret=OK;rec=A/stored|OK>ret=OK;rec=A/stored|', Out, 'NavigatePage_SR_none_part_ModOut');
    end;

    [Test]
    [HandlerFunctions('H160')]
    procedure NavigatePage_S0_none_part_ModOut()
    begin
        Initialize();
        State := 'ModOut';
        Out := One160('S0', '');
        Out += One160('S0', 'OK');
        Assert.AreEqual('has=OK,;ret=OK;rec=A/stored|OK>ret=OK;rec=A/stored|', Out, 'NavigatePage_S0_none_part_ModOut');
    end;

    [Test]
    [HandlerFunctions('H160')]
    procedure NavigatePage_VL_none_part_ModOut()
    begin
        Initialize();
        State := 'ModOut';
        Out := One160('VL', '');
        Out += One160('VL', 'OK');
        Assert.AreEqual('has=OK,;ret=OK;get=A/stored|OK>ret=OK;get=A/stored|', Out, 'NavigatePage_VL_none_part_ModOut');
    end;

    [Test]
    [HandlerFunctions('H161')]
    procedure NavigatePage_SR_none_part_FindF()
    begin
        Initialize();
        State := 'FindF';
        Out := One161('SR', '');
        Out += One161('SR', 'OK');
        Assert.AreEqual('has=OK,;ret=OK;rec=/|OK>ret=OK;rec=/|', Out, 'NavigatePage_SR_none_part_FindF');
    end;

    [Test]
    [HandlerFunctions('H161')]
    procedure NavigatePage_S0_none_part_FindF()
    begin
        Initialize();
        State := 'FindF';
        Out := One161('S0', '');
        Out += One161('S0', 'OK');
        Assert.AreEqual('has=OK,;ret=OK;rec=/|OK>ret=OK;rec=/|', Out, 'NavigatePage_S0_none_part_FindF');
    end;

    [Test]
    [HandlerFunctions('H161')]
    procedure NavigatePage_VL_none_part_FindF()
    begin
        Initialize();
        State := 'FindF';
        Out := One161('VL', '');
        Out += One161('VL', 'OK');
        Assert.AreEqual('has=OK,;ret=OK;get=/|OK>ret=OK;get=/|', Out, 'NavigatePage_VL_none_part_FindF');
    end;

    [Test]
    [HandlerFunctions('H162')]
    procedure NavigatePage_SRStmt_true_part_Empty()
    begin
        Initialize();
        State := 'Empty';
        Out := One162('SRStmt', '');
        Out += One162('SRStmt', 'OK');
        Assert.AreEqual('has=OK,;rec=PRE/caller|OK>rec=PRE/caller|', Out, 'NavigatePage_SRStmt_true_part_Empty');
    end;

    local procedure One160(Form: Text; DoAct: Text) Result: Text
    var
        Row: Record "BA T160";
        Got2: Record "BA T160";
        Pg: Page "BA P160";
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
                    Ret := Page.RunModal(Page::"BA P160");
                    Got += 'ret=' + Format(Ret);
                end;
            'SR':
                begin
                    Ret := Page.RunModal(Page::"BA P160", Row);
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
            'SRStmt':
                begin
                    Page.RunModal(Page::"BA P160", Row);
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
    procedure H160(var P: TestPage "BA P160")
    var
        I: Integer;
        E: Boolean;
        V: Boolean;
    begin
        ChangeRow(Database::"BA T160");
        if State in ['NewE', 'NewR'] then
            if TryNew160(P) then
                Got += 'new=ok;'
            else
                Got += 'new=!' + GetLastErrorCode() + ';';
        if Act = '' then begin
            Got += 'has=';
            for I := 1 to 4 do
                if TryRead160(P, I, E, V) then
                    AddFound(I, E, V)
                else
                    AddMissing(I);
            Got += ';';
        end else
            if not TryInvoke160(P, Act) then
                Got += 'invoke=!' + GetLastErrorCode() + ';';
    end;

    [TryFunction]
    local procedure TryNew160(var P: TestPage "BA P160")
    begin
        P.New();
    end;

    [TryFunction]
    local procedure TryRead160(var P: TestPage "BA P160"; I: Integer; var E: Boolean; var V: Boolean)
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
    local procedure TryInvoke160(var P: TestPage "BA P160"; Which: Text)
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

    local procedure One161(Form: Text; DoAct: Text) Result: Text
    var
        Row: Record "BA T161";
        Got2: Record "BA T161";
        Pg: Page "BA P161";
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
                    Ret := Page.RunModal(Page::"BA P161", Row);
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
    procedure H161(var P: TestPage "BA P161")
    var
        I: Integer;
        E: Boolean;
        V: Boolean;
    begin
        if Act = '' then begin
            Got += 'has=';
            for I := 1 to 4 do
                if TryRead161(P, I, E, V) then
                    AddFound(I, E, V)
                else
                    AddMissing(I);
            Got += ';';
        end else
            if not TryInvoke161(P, Act) then
                Got += 'invoke=!' + GetLastErrorCode() + ';';
    end;

    [TryFunction]
    local procedure TryRead161(var P: TestPage "BA P161"; I: Integer; var E: Boolean; var V: Boolean)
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
    local procedure TryInvoke161(var P: TestPage "BA P161"; Which: Text)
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

    local procedure One162(Form: Text; DoAct: Text) Result: Text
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
        Page.RunModal(Page::"BA P162", Row);
        Got += 'rec=' + Row."Code" + '/' + Row.Name;
        Result += Got + '|';
    end;

    [ModalPageHandler]
    procedure H162(var P: TestPage "BA P162")
    var
        I: Integer;
        E: Boolean;
        V: Boolean;
    begin
        if Act = '' then begin
            Got += 'has=';
            for I := 1 to 4 do
                if TryRead162(P, I, E, V) then
                    AddFound(I, E, V)
                else
                    AddMissing(I);
            Got += ';';
        end else
            if not TryInvoke162(P, Act) then
                Got += 'invoke=!' + GetLastErrorCode() + ';';
    end;

    [TryFunction]
    local procedure TryRead162(var P: TestPage "BA P162"; I: Integer; var E: Boolean; var V: Boolean)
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
    local procedure TryInvoke162(var P: TestPage "BA P162"; Which: Text)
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
