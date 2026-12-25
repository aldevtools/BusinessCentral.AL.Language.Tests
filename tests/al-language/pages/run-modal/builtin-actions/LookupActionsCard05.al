// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testaction/testaction-enabled-method
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/page/page-runmodal--method
// Scope: in-scope (Cloud). TestPage in a ModalPageHandler.
// Fixtures used: own tables, pages and test codeunit of this file, the shared row table and host page of
//   LookupActionsCommon.al, Library Assert.
// Probe (values observed on BC 28.5; not observed on BC 27 or 29). Area: which of the built-in OK, Cancel, Yes and No
//   actions a modal page with PageType Card has, what Invoke() of each returns, and what the caller's record holds.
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

page 76260 "BA P47"
{
    PageType = Card;
    SourceTable = "BA Row";
    SourceTableView = where(Grp = const('A'));
    ApplicationArea = All;
    layout
    {
        area(Content)
        {
            repeater(Rows) { Editable = false; field("Code"; Rec."Code") { ApplicationArea = All; } field(Name; Rec.Name) { ApplicationArea = All; } }
        }
    }
    trigger OnOpenPage()
    begin
        CurrPage.LookupMode(true);
    end;
}

table 76228 "BA T48"
{
    DataClassification = SystemMetadata;
    LookupPageId = "BA P48";
    fields
    {
        field(1; "Code"; Code[10]) { }
        field(2; Name; Text[30]) { }
        field(3; Grp; Code[10]) { }
    }
    keys { key(PK; "Code") { Clustered = true; } }
}

page 76261 "BA P48"
{
    PageType = Card;
    SourceTable = "BA T48";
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
        CurrPage.LookupMode(false);
    end;
}

table 76229 "BA T49"
{
    DataClassification = SystemMetadata;
    LookupPageId = "BA P49";
    fields
    {
        field(1; "Code"; Code[10]) { }
        field(2; Name; Text[30]) { }
        field(3; Grp; Code[10]) { }
    }
    keys { key(PK; "Code") { Clustered = true; } }
}

page 76262 "BA P49"
{
    PageType = Card;
    SourceTable = "BA T49";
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

table 76230 "BA T50"
{
    DataClassification = SystemMetadata;
    LookupPageId = "BA P50";
    fields
    {
        field(1; "Code"; Code[10]) { }
        field(2; Name; Text[30]) { }
        field(3; Grp; Code[10]) { }
    }
    keys { key(PK; "Code") { Clustered = true; } }
}

page 76263 "BA P50"
{
    PageType = Card;
    SourceTable = "BA T50";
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

page 76264 "BA P51"
{
    PageType = Card;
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
}

codeunit 76211 "BA Card Actions 5"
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
    [HandlerFunctions('H47')]
    procedure Card_SRStmt_true_noedit_NewR()
    begin
        Initialize();
        State := 'NewR';
        Out := One47('SRStmt', '');
        Out += One47('SRStmt', 'OK');
        Assert.AreEqual('new=ok;has=OK,;rec=A/caller|OK>new=ok;rec=A/caller|', Out, 'Card_SRStmt_true_noedit_NewR');
    end;

    [Test]
    [HandlerFunctions('H48')]
    procedure Card_S0_false_invis_Row()
    begin
        Initialize();
        State := 'Row';
        Out := One48('S0', '');
        Out += One48('S0', 'OK');
        Out += One48('S0', 'Cancel');
        Assert.AreEqual('has=OK,Cancel,;ret=LookupCancel;rec=A/stored|OK>ret=LookupOK;rec=A/stored|Cancel>ret=LookupCancel;rec=A/stored|', Out, 'Card_S0_false_invis_Row');
    end;

    [Test]
    [HandlerFunctions('H48')]
    procedure Card_S_false_invis_Del()
    begin
        Initialize();
        State := 'Del';
        Out := One48('S', '');
        Out += One48('S', 'OK');
        Out += One48('S', 'Cancel');
        Assert.AreEqual('has=OK,Cancel,;ret=LookupCancel|OK>ret=LookupOK|Cancel>ret=LookupCancel|', Out, 'Card_S_false_invis_Del');
    end;

    [Test]
    [HandlerFunctions('H49')]
    procedure Card_S0_none_invis_Empty()
    begin
        Initialize();
        State := 'Empty';
        Out := One49('S0', '');
        Out += One49('S0', 'OK');
        Out += One49('S0', 'Cancel');
        Assert.AreEqual('has=OK,Cancel,;ret=LookupCancel;rec=/|OK>ret=LookupOK;rec=/|Cancel>ret=LookupCancel;rec=/|', Out, 'Card_S0_none_invis_Empty');
    end;

    [Test]
    [HandlerFunctions('H49')]
    procedure Card_V_none_invis_Empty()
    begin
        Initialize();
        State := 'Empty';
        Out := One49('V', '');
        Out += One49('V', 'OK');
        Assert.AreEqual('has=OK,;ret=OK;get=/|OK>ret=OK;get=/|', Out, 'Card_V_none_invis_Empty');
    end;

    [Test]
    [HandlerFunctions('H49')]
    procedure Card_VL_none_invis_NewE()
    begin
        Initialize();
        State := 'NewE';
        Out := One49('VL', '');
        Out += One49('VL', 'OK');
        Out += One49('VL', 'Cancel');
        Assert.AreEqual('new=ok;has=OK,Cancel,;ret=LookupCancel;get=/|OK>new=ok;ret=LookupOK;get=/|Cancel>new=ok;ret=LookupCancel;get=/|', Out, 'Card_VL_none_invis_NewE');
    end;

    [Test]
    [HandlerFunctions('H49')]
    procedure Card_SStmt_none_invis_NewE()
    begin
        Initialize();
        State := 'NewE';
        Out := One49('SStmt', '');
        Out += One49('SStmt', 'OK');
        Assert.AreEqual('new=ok;has=OK,;|OK>new=ok;|', Out, 'Card_SStmt_none_invis_NewE');
    end;

    [Test]
    [HandlerFunctions('H49')]
    procedure Card_SR_none_invis_Del()
    begin
        Initialize();
        State := 'Del';
        Out := One49('SR', '');
        Out += One49('SR', 'OK');
        Out += One49('SR', 'Cancel');
        Assert.AreEqual('has=OK,Cancel,;ret=LookupCancel;rec=A/stored|OK>ret=LookupOK;rec=A/stored|Cancel>ret=LookupCancel;rec=/|', Out, 'Card_SR_none_invis_Del');
    end;

    [Test]
    [HandlerFunctions('H49')]
    procedure Card_S0_none_invis_Del()
    begin
        Initialize();
        State := 'Del';
        Out := One49('S0', '');
        Out += One49('S0', 'OK');
        Out += One49('S0', 'Cancel');
        Assert.AreEqual('has=OK,Cancel,;ret=LookupCancel;rec=A/stored|OK>ret=LookupOK;rec=A/stored|Cancel>ret=LookupCancel;rec=/|', Out, 'Card_S0_none_invis_Del');
    end;

    [Test]
    [HandlerFunctions('H49')]
    procedure Card_VL_none_invis_Del()
    begin
        Initialize();
        State := 'Del';
        Out := One49('VL', '');
        Out += One49('VL', 'OK');
        Out += One49('VL', 'Cancel');
        Assert.AreEqual('has=OK,Cancel,;ret=LookupCancel;get=A/stored|OK>ret=LookupOK;get=A/stored|Cancel>ret=LookupCancel;get=/|', Out, 'Card_VL_none_invis_Del');
    end;

    [Test]
    [HandlerFunctions('H49')]
    procedure Card_SR_none_invis_ModOut()
    begin
        Initialize();
        State := 'ModOut';
        Out := One49('SR', '');
        Out += One49('SR', 'OK');
        Out += One49('SR', 'Cancel');
        Assert.AreEqual('has=OK,Cancel,;ret=LookupCancel;rec=A/stored|OK>ret=LookupOK;rec=A/stored|Cancel>ret=LookupCancel;rec=/|', Out, 'Card_SR_none_invis_ModOut');
    end;

    [Test]
    [HandlerFunctions('H49')]
    procedure Card_S0_none_invis_ModOut()
    begin
        Initialize();
        State := 'ModOut';
        Out := One49('S0', '');
        Out += One49('S0', 'OK');
        Out += One49('S0', 'Cancel');
        Assert.AreEqual('has=OK,Cancel,;ret=LookupCancel;rec=A/stored|OK>ret=LookupOK;rec=A/stored|Cancel>ret=LookupCancel;rec=/|', Out, 'Card_S0_none_invis_ModOut');
    end;

    [Test]
    [HandlerFunctions('H49')]
    procedure Card_VL_none_invis_ModOut()
    begin
        Initialize();
        State := 'ModOut';
        Out := One49('VL', '');
        Out += One49('VL', 'OK');
        Out += One49('VL', 'Cancel');
        Assert.AreEqual('has=OK,Cancel,;ret=LookupCancel;get=A/stored|OK>ret=LookupOK;get=A/stored|Cancel>ret=LookupCancel;get=/|', Out, 'Card_VL_none_invis_ModOut');
    end;

    [Test]
    [HandlerFunctions('H50')]
    procedure Card_SR_none_invis_FindF()
    begin
        Initialize();
        State := 'FindF';
        Out := One50('SR', '');
        Out += One50('SR', 'OK');
        Out += One50('SR', 'Cancel');
        Assert.AreEqual('has=OK,Cancel,;ret=LookupCancel;rec=/|OK>ret=LookupOK;rec=/|Cancel>ret=LookupCancel;rec=/|', Out, 'Card_SR_none_invis_FindF');
    end;

    [Test]
    [HandlerFunctions('H50')]
    procedure Card_S0_none_invis_FindF()
    begin
        Initialize();
        State := 'FindF';
        Out := One50('S0', '');
        Out += One50('S0', 'OK');
        Out += One50('S0', 'Cancel');
        Assert.AreEqual('has=OK,Cancel,;ret=LookupCancel;rec=/|OK>ret=LookupOK;rec=/|Cancel>ret=LookupCancel;rec=/|', Out, 'Card_S0_none_invis_FindF');
    end;

    [Test]
    [HandlerFunctions('H50')]
    procedure Card_VL_none_invis_FindF()
    begin
        Initialize();
        State := 'FindF';
        Out := One50('VL', '');
        Out += One50('VL', 'OK');
        Out += One50('VL', 'Cancel');
        Assert.AreEqual('has=OK,Cancel,;ret=LookupCancel;get=/|OK>ret=LookupOK;get=/|Cancel>ret=LookupCancel;get=/|', Out, 'Card_VL_none_invis_FindF');
    end;

    [Test]
    [HandlerFunctions('H51')]
    procedure Card_S_true_invis_NewR()
    begin
        Initialize();
        State := 'NewR';
        Out := One51('S', '');
        Out += One51('S', 'OK');
        Out += One51('S', 'Cancel');
        Assert.AreEqual('new=ok;has=OK,Cancel,;ret=LookupCancel|OK>new=ok;ret=LookupOK|Cancel>new=ok;ret=LookupCancel|', Out, 'Card_S_true_invis_NewR');
    end;

    [Test]
    [HandlerFunctions('H51')]
    procedure Card_SStmt_true_invis_ModOut()
    begin
        Initialize();
        State := 'ModOut';
        Out := One51('SStmt', '');
        Out += One51('SStmt', 'OK');
        Assert.AreEqual('has=OK,;|OK>|', Out, 'Card_SStmt_true_invis_ModOut');
    end;

    local procedure One47(Form: Text; DoAct: Text) Result: Text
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
        Page.RunModal(Page::"BA P47", Row);
        Got += 'rec=' + Row."Code" + '/' + Row.Name;
        Result += Got + '|';
    end;

    [ModalPageHandler]
    procedure H47(var P: TestPage "BA P47")
    var
        I: Integer;
        E: Boolean;
        V: Boolean;
    begin
        if State in ['NewE', 'NewR'] then
            if TryNew47(P) then
                Got += 'new=ok;'
            else
                Got += 'new=!' + GetLastErrorCode() + ';';
        if Act = '' then begin
            Got += 'has=';
            for I := 1 to 4 do
                if TryRead47(P, I, E, V) then
                    AddFound(I, E, V)
                else
                    AddMissing(I);
            Got += ';';
        end else
            if not TryInvoke47(P, Act) then
                Got += 'invoke=!' + GetLastErrorCode() + ';';
    end;

    [TryFunction]
    local procedure TryNew47(var P: TestPage "BA P47")
    begin
        P.New();
    end;

    [TryFunction]
    local procedure TryRead47(var P: TestPage "BA P47"; I: Integer; var E: Boolean; var V: Boolean)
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
    local procedure TryInvoke47(var P: TestPage "BA P47"; Which: Text)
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

    local procedure One48(Form: Text; DoAct: Text) Result: Text
    var
        Row: Record "BA T48";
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
        case Form of
            'S':
                begin
                    Ret := Page.RunModal(Page::"BA P48");
                    Got += 'ret=' + Format(Ret);
                end;
            'S0':
                begin
                    Ret := Page.RunModal(0, Row);
                    Got += 'ret=' + Format(Ret) + ';rec=' + Row."Code" + '/' + Row.Name;
                end;
        end;
        Result += Got + '|';
    end;

    [ModalPageHandler]
    procedure H48(var P: TestPage "BA P48")
    var
        I: Integer;
        E: Boolean;
        V: Boolean;
    begin
        ChangeRow(Database::"BA T48");
        if Act = '' then begin
            Got += 'has=';
            for I := 1 to 4 do
                if TryRead48(P, I, E, V) then
                    AddFound(I, E, V)
                else
                    AddMissing(I);
            Got += ';';
        end else
            if not TryInvoke48(P, Act) then
                Got += 'invoke=!' + GetLastErrorCode() + ';';
    end;

    [TryFunction]
    local procedure TryRead48(var P: TestPage "BA P48"; I: Integer; var E: Boolean; var V: Boolean)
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
    local procedure TryInvoke48(var P: TestPage "BA P48"; Which: Text)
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

    local procedure One49(Form: Text; DoAct: Text) Result: Text
    var
        Row: Record "BA T49";
        Got2: Record "BA T49";
        Pg: Page "BA P49";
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
                    Ret := Page.RunModal(Page::"BA P49", Row);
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
                    Page.RunModal(Page::"BA P49");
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
    procedure H49(var P: TestPage "BA P49")
    var
        I: Integer;
        E: Boolean;
        V: Boolean;
    begin
        ChangeRow(Database::"BA T49");
        if State in ['NewE', 'NewR'] then
            if TryNew49(P) then
                Got += 'new=ok;'
            else
                Got += 'new=!' + GetLastErrorCode() + ';';
        if Act = '' then begin
            Got += 'has=';
            for I := 1 to 4 do
                if TryRead49(P, I, E, V) then
                    AddFound(I, E, V)
                else
                    AddMissing(I);
            Got += ';';
        end else
            if not TryInvoke49(P, Act) then
                Got += 'invoke=!' + GetLastErrorCode() + ';';
    end;

    [TryFunction]
    local procedure TryNew49(var P: TestPage "BA P49")
    begin
        P.New();
    end;

    [TryFunction]
    local procedure TryRead49(var P: TestPage "BA P49"; I: Integer; var E: Boolean; var V: Boolean)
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
    local procedure TryInvoke49(var P: TestPage "BA P49"; Which: Text)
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

    local procedure One50(Form: Text; DoAct: Text) Result: Text
    var
        Row: Record "BA T50";
        Got2: Record "BA T50";
        Pg: Page "BA P50";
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
                    Ret := Page.RunModal(Page::"BA P50", Row);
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
    procedure H50(var P: TestPage "BA P50")
    var
        I: Integer;
        E: Boolean;
        V: Boolean;
    begin
        if Act = '' then begin
            Got += 'has=';
            for I := 1 to 4 do
                if TryRead50(P, I, E, V) then
                    AddFound(I, E, V)
                else
                    AddMissing(I);
            Got += ';';
        end else
            if not TryInvoke50(P, Act) then
                Got += 'invoke=!' + GetLastErrorCode() + ';';
    end;

    [TryFunction]
    local procedure TryRead50(var P: TestPage "BA P50"; I: Integer; var E: Boolean; var V: Boolean)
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
    local procedure TryInvoke50(var P: TestPage "BA P50"; Which: Text)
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

    local procedure One51(Form: Text; DoAct: Text) Result: Text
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
        case Form of
            'S':
                begin
                    Ret := Page.RunModal(Page::"BA P51");
                    Got += 'ret=' + Format(Ret);
                end;
            'SStmt':
                begin
                    Page.RunModal(Page::"BA P51");
                end;
        end;
        Result += Got + '|';
    end;

    [ModalPageHandler]
    procedure H51(var P: TestPage "BA P51")
    var
        I: Integer;
        E: Boolean;
        V: Boolean;
    begin
        ChangeRow(Database::"BA Row");
        if State in ['NewE', 'NewR'] then
            if TryNew51(P) then
                Got += 'new=ok;'
            else
                Got += 'new=!' + GetLastErrorCode() + ';';
        if Act = '' then begin
            Got += 'has=';
            for I := 1 to 4 do
                if TryRead51(P, I, E, V) then
                    AddFound(I, E, V)
                else
                    AddMissing(I);
            Got += ';';
        end else
            if not TryInvoke51(P, Act) then
                Got += 'invoke=!' + GetLastErrorCode() + ';';
    end;

    [TryFunction]
    local procedure TryNew51(var P: TestPage "BA P51")
    begin
        P.New();
    end;

    [TryFunction]
    local procedure TryRead51(var P: TestPage "BA P51"; I: Integer; var E: Boolean; var V: Boolean)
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
    local procedure TryInvoke51(var P: TestPage "BA P51"; Which: Text)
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
