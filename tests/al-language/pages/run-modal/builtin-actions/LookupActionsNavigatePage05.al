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

table 76318 "BA T156"
{
    DataClassification = SystemMetadata;
    LookupPageId = "BA P156";
    fields
    {
        field(1; "Code"; Code[10]) { }
        field(2; Name; Text[30]) { }
        field(3; Grp; Code[10]) { }
    }
    keys { key(PK; "Code") { Clustered = true; } }
}

page 76382 "BA P156"
{
    PageType = NavigatePage;
    SourceTable = "BA T156";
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

table 76319 "BA T157"
{
    DataClassification = SystemMetadata;
    LookupPageId = "BA P157";
    fields
    {
        field(1; "Code"; Code[10]) { }
        field(2; Name; Text[30]) { }
        field(3; Grp; Code[10]) { }
    }
    keys { key(PK; "Code") { Clustered = true; } }
}

page 76384 "BA P157"
{
    PageType = NavigatePage;
    SourceTable = "BA T157";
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

page 76385 "BA P158"
{
    PageType = NavigatePage;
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

page 76386 "BA P159"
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
        CurrPage.LookupMode(false);
    end;
    trigger OnFindRecord(Which: Text): Boolean
    begin
        exit(false);
    end;
}

codeunit 76430 "BA NavigatePage Actions 5"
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
    procedure NavigatePage_TR_none_invis_Empty()
    begin
        Initialize();
        State := 'Empty';
        asserterror One156('TR', '');
        Assert.ExpectedError('Server page is already open.');
    end;

    [Test]
    [HandlerFunctions('H156')]
    procedure NavigatePage_SStmt_none_invis_Empty()
    begin
        Initialize();
        State := 'Empty';
        Out := One156('SStmt', '');
        Out += One156('SStmt', 'OK');
        Assert.AreEqual('has=OK,;|OK>|', Out, 'NavigatePage_SStmt_none_invis_Empty');
    end;

    [Test]
    [HandlerFunctions('H156')]
    procedure NavigatePage_S_none_invis_NewE()
    begin
        Initialize();
        State := 'NewE';
        Out := One156('S', '');
        Out += One156('S', 'OK');
        Assert.AreEqual('new=ok;has=OK,;ret=OK|OK>new=ok;ret=OK|', Out, 'NavigatePage_S_none_invis_NewE');
    end;

    [Test]
    [HandlerFunctions('H156')]
    procedure NavigatePage_SStmt_none_invis_NewE()
    begin
        Initialize();
        State := 'NewE';
        Out := One156('SStmt', '');
        Out += One156('SStmt', 'OK');
        Assert.AreEqual('new=ok;has=OK,;|OK>new=ok;|', Out, 'NavigatePage_SStmt_none_invis_NewE');
    end;

    [Test]
    [HandlerFunctions('H156')]
    procedure NavigatePage_SR_none_invis_NewR()
    begin
        Initialize();
        State := 'NewR';
        Out := One156('SR', '');
        Out += One156('SR', 'OK');
        Assert.AreEqual('new=ok;has=OK,;ret=OK;rec=/|OK>new=ok;ret=OK;rec=/|', Out, 'NavigatePage_SR_none_invis_NewR');
    end;

    [Test]
    [HandlerFunctions('H156')]
    procedure NavigatePage_SR_none_invis_Del()
    begin
        Initialize();
        State := 'Del';
        Out := One156('SR', '');
        Out += One156('SR', 'OK');
        Assert.AreEqual('has=OK,;ret=OK;rec=A/stored|OK>ret=OK;rec=A/stored|', Out, 'NavigatePage_SR_none_invis_Del');
    end;

    [Test]
    [HandlerFunctions('H156')]
    procedure NavigatePage_S0_none_invis_Del()
    begin
        Initialize();
        State := 'Del';
        Out := One156('S0', '');
        Out += One156('S0', 'OK');
        Assert.AreEqual('has=OK,;ret=OK;rec=A/stored|OK>ret=OK;rec=A/stored|', Out, 'NavigatePage_S0_none_invis_Del');
    end;

    [Test]
    [HandlerFunctions('H156')]
    procedure NavigatePage_VL_none_invis_Del()
    begin
        Initialize();
        State := 'Del';
        Out := One156('VL', '');
        Out += One156('VL', 'OK');
        Assert.AreEqual('has=OK,;ret=OK;get=A/stored|OK>ret=OK;get=A/stored|', Out, 'NavigatePage_VL_none_invis_Del');
    end;

    [Test]
    [HandlerFunctions('H156')]
    procedure NavigatePage_SR_none_invis_ModOut()
    begin
        Initialize();
        State := 'ModOut';
        Out := One156('SR', '');
        Out += One156('SR', 'OK');
        Assert.AreEqual('has=OK,;ret=OK;rec=A/stored|OK>ret=OK;rec=A/stored|', Out, 'NavigatePage_SR_none_invis_ModOut');
    end;

    [Test]
    [HandlerFunctions('H156')]
    procedure NavigatePage_S0_none_invis_ModOut()
    begin
        Initialize();
        State := 'ModOut';
        Out := One156('S0', '');
        Out += One156('S0', 'OK');
        Assert.AreEqual('has=OK,;ret=OK;rec=A/stored|OK>ret=OK;rec=A/stored|', Out, 'NavigatePage_S0_none_invis_ModOut');
    end;

    [Test]
    [HandlerFunctions('H156')]
    procedure NavigatePage_VL_none_invis_ModOut()
    begin
        Initialize();
        State := 'ModOut';
        Out := One156('VL', '');
        Out += One156('VL', 'OK');
        Assert.AreEqual('has=OK,;ret=OK;get=A/stored|OK>ret=OK;get=A/stored|', Out, 'NavigatePage_VL_none_invis_ModOut');
    end;

    [Test]
    [HandlerFunctions('H157')]
    procedure NavigatePage_SR_none_invis_FindF()
    begin
        Initialize();
        State := 'FindF';
        Out := One157('SR', '');
        Out += One157('SR', 'OK');
        Assert.AreEqual('has=OK,;ret=OK;rec=/|OK>ret=OK;rec=/|', Out, 'NavigatePage_SR_none_invis_FindF');
    end;

    [Test]
    [HandlerFunctions('H157')]
    procedure NavigatePage_S0_none_invis_FindF()
    begin
        Initialize();
        State := 'FindF';
        Out := One157('S0', '');
        Out += One157('S0', 'OK');
        Assert.AreEqual('has=OK,;ret=OK;rec=/|OK>ret=OK;rec=/|', Out, 'NavigatePage_S0_none_invis_FindF');
    end;

    [Test]
    [HandlerFunctions('H157')]
    procedure NavigatePage_VL_none_invis_FindF()
    begin
        Initialize();
        State := 'FindF';
        Out := One157('VL', '');
        Out += One157('VL', 'OK');
        Assert.AreEqual('has=OK,;ret=OK;get=/|OK>ret=OK;get=/|', Out, 'NavigatePage_VL_none_invis_FindF');
    end;

    [Test]
    [HandlerFunctions('H158')]
    procedure NavigatePage_V_true_invis_FindF()
    begin
        Initialize();
        State := 'FindF';
        Out := One158('V', '');
        Out += One158('V', 'OK');
        Assert.AreEqual('has=OK,;ret=OK;get=/|OK>ret=OK;get=/|', Out, 'NavigatePage_V_true_invis_FindF');
    end;

    [Test]
    [HandlerFunctions('H159')]
    procedure NavigatePage_VL_false_part_FindF()
    begin
        Initialize();
        State := 'FindF';
        Out := One159('VL', '');
        Out += One159('VL', 'OK');
        Assert.AreEqual('has=OK,;ret=OK;get=/|OK>ret=OK;get=/|', Out, 'NavigatePage_VL_false_part_FindF');
    end;

    local procedure One156(Form: Text; DoAct: Text) Result: Text
    var
        Row: Record "BA T156";
        Got2: Record "BA T156";
        Pg: Page "BA P156";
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
                    Ret := Page.RunModal(Page::"BA P156");
                    Got += 'ret=' + Format(Ret);
                end;
            'SR':
                begin
                    Ret := Page.RunModal(Page::"BA P156", Row);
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
                    HostPage.R156.Lookup();
                    Got += 'field=' + HostPage.R156.Value();
                    HostPage.Close();
                end;
            'SStmt':
                begin
                    Page.RunModal(Page::"BA P156");
                end;
        end;
        Result += Got + '|';
    end;

    [ModalPageHandler]
    procedure H156(var P: TestPage "BA P156")
    var
        I: Integer;
        E: Boolean;
        V: Boolean;
    begin
        ChangeRow(Database::"BA T156");
        if State in ['NewE', 'NewR'] then
            if TryNew156(P) then
                Got += 'new=ok;'
            else
                Got += 'new=!' + GetLastErrorCode() + ';';
        if Act = '' then begin
            Got += 'has=';
            for I := 1 to 4 do
                if TryRead156(P, I, E, V) then
                    AddFound(I, E, V)
                else
                    AddMissing(I);
            Got += ';';
        end else
            if not TryInvoke156(P, Act) then
                Got += 'invoke=!' + GetLastErrorCode() + ';';
    end;

    [TryFunction]
    local procedure TryNew156(var P: TestPage "BA P156")
    begin
        P.New();
    end;

    [TryFunction]
    local procedure TryRead156(var P: TestPage "BA P156"; I: Integer; var E: Boolean; var V: Boolean)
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
    local procedure TryInvoke156(var P: TestPage "BA P156"; Which: Text)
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

    local procedure One157(Form: Text; DoAct: Text) Result: Text
    var
        Row: Record "BA T157";
        Got2: Record "BA T157";
        Pg: Page "BA P157";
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
                    Ret := Page.RunModal(Page::"BA P157", Row);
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
    procedure H157(var P: TestPage "BA P157")
    var
        I: Integer;
        E: Boolean;
        V: Boolean;
    begin
        if Act = '' then begin
            Got += 'has=';
            for I := 1 to 4 do
                if TryRead157(P, I, E, V) then
                    AddFound(I, E, V)
                else
                    AddMissing(I);
            Got += ';';
        end else
            if not TryInvoke157(P, Act) then
                Got += 'invoke=!' + GetLastErrorCode() + ';';
    end;

    [TryFunction]
    local procedure TryRead157(var P: TestPage "BA P157"; I: Integer; var E: Boolean; var V: Boolean)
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
    local procedure TryInvoke157(var P: TestPage "BA P157"; Which: Text)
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

    local procedure One158(Form: Text; DoAct: Text) Result: Text
    var
        Row: Record "BA Row";
        Got2: Record "BA Row";
        Pg: Page "BA P158";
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
        Ret := Pg.RunModal();
        Pg.GetRecord(Got2);
        Got += 'ret=' + Format(Ret) + ';get=' + Got2."Code" + '/' + Got2.Name;
        Result += Got + '|';
    end;

    [ModalPageHandler]
    procedure H158(var P: TestPage "BA P158")
    var
        I: Integer;
        E: Boolean;
        V: Boolean;
    begin
        if Act = '' then begin
            Got += 'has=';
            for I := 1 to 4 do
                if TryRead158(P, I, E, V) then
                    AddFound(I, E, V)
                else
                    AddMissing(I);
            Got += ';';
        end else
            if not TryInvoke158(P, Act) then
                Got += 'invoke=!' + GetLastErrorCode() + ';';
    end;

    [TryFunction]
    local procedure TryRead158(var P: TestPage "BA P158"; I: Integer; var E: Boolean; var V: Boolean)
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
    local procedure TryInvoke158(var P: TestPage "BA P158"; Which: Text)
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

    local procedure One159(Form: Text; DoAct: Text) Result: Text
    var
        Row: Record "BA Row";
        Got2: Record "BA Row";
        Pg: Page "BA P159";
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
        Pg.LookupMode(true);
        Ret := Pg.RunModal();
        Pg.GetRecord(Got2);
        Got += 'ret=' + Format(Ret) + ';get=' + Got2."Code" + '/' + Got2.Name;
        Result += Got + '|';
    end;

    [ModalPageHandler]
    procedure H159(var P: TestPage "BA P159")
    var
        I: Integer;
        E: Boolean;
        V: Boolean;
    begin
        if Act = '' then begin
            Got += 'has=';
            for I := 1 to 4 do
                if TryRead159(P, I, E, V) then
                    AddFound(I, E, V)
                else
                    AddMissing(I);
            Got += ';';
        end else
            if not TryInvoke159(P, Act) then
                Got += 'invoke=!' + GetLastErrorCode() + ';';
    end;

    [TryFunction]
    local procedure TryRead159(var P: TestPage "BA P159"; I: Integer; var E: Boolean; var V: Boolean)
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
    local procedure TryInvoke159(var P: TestPage "BA P159"; Which: Text)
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
