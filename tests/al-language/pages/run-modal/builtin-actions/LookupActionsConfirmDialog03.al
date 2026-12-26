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

table 76327 "BA T172"
{
    DataClassification = SystemMetadata;
    LookupPageId = "BA P172";
    fields
    {
        field(1; "Code"; Code[10]) { }
        field(2; Name; Text[30]) { }
        field(3; Grp; Code[10]) { }
    }
    keys { key(PK; "Code") { Clustered = true; } }
}

page 76399 "BA P172"
{
    PageType = ConfirmationDialog;
    SourceTable = "BA T172";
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

table 76328 "BA T173"
{
    DataClassification = SystemMetadata;
    LookupPageId = "BA P173";
    fields
    {
        field(1; "Code"; Code[10]) { }
        field(2; Name; Text[30]) { }
        field(3; Grp; Code[10]) { }
    }
    keys { key(PK; "Code") { Clustered = true; } }
}

page 76417 "BA P173"
{
    PageType = ConfirmationDialog;
    SourceTable = "BA T173";
    SourceTableView = where(Grp = const('A'));
    ApplicationArea = All;
    layout
    {
        area(Content)
        {
            group(G) { repeater(Rows) { field("Code"; Rec."Code") { ApplicationArea = All; } field(Name; Rec.Name) { ApplicationArea = All; } } }
        }
    }
    trigger OnFindRecord(Which: Text): Boolean
    begin
        exit(false);
    end;
}

page 76418 "BA P174"
{
    PageType = ConfirmationDialog;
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
        CurrPage.LookupMode(true);
    end;
}

page 76419 "BA P175"
{
    PageType = ConfirmationDialog;
    SourceTable = "BA Row";
    SourceTableView = where(Grp = const('A'));
    ApplicationArea = All;
    layout
    {
        area(Content)
        {
            repeater(Rows) { ShowCaption = false; field("Code"; Rec."Code") { ApplicationArea = All; } field(Name; Rec.Name) { ApplicationArea = All; } }
        }
    }
    trigger OnOpenPage()
    begin
        CurrPage.LookupMode(false);
    end;
}

codeunit 76443 "BA ConfirmDialog Actions 3"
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
    [HandlerFunctions('H172')]
    procedure ConfirmationDialog_SR_none_group_Empty()
    begin
        Initialize();
        State := 'Empty';
        Out := One172('SR', '');
        Out += One172('SR', 'Yes');
        Out += One172('SR', 'No');
        Assert.AreEqual('has=Yes,No,;ret=Cancel;rec=PRE/caller|Yes>ret=Yes;rec=PRE/caller|No>ret=No;rec=PRE/caller|', Out, 'ConfirmationDialog_SR_none_group_Empty');
    end;

    [Test]
    [HandlerFunctions('H172')]
    procedure ConfirmationDialog_SRStmt_none_group_Empty()
    begin
        Initialize();
        State := 'Empty';
        Out := One172('SRStmt', '');
        Out += One172('SRStmt', 'Yes');
        Out += One172('SRStmt', 'No');
        Assert.AreEqual('has=Yes,No,;rec=PRE/caller|Yes>rec=PRE/caller|No>rec=PRE/caller|', Out, 'ConfirmationDialog_SRStmt_none_group_Empty');
    end;

    [Test]
    [HandlerFunctions('H172')]
    procedure ConfirmationDialog_S0_none_group_NewE()
    begin
        Initialize();
        State := 'NewE';
        Out := One172('S0', '');
        Out += One172('S0', 'Yes');
        Out += One172('S0', 'No');
        Assert.AreEqual('new=ok;has=Yes,No,;ret=Cancel;rec=PRE/caller|Yes>new=ok;ret=Yes;rec=/|No>new=ok;ret=No;rec=/|', Out, 'ConfirmationDialog_S0_none_group_NewE');
    end;

    [Test]
    [HandlerFunctions('H172')]
    procedure ConfirmationDialog_SRStmt_none_group_NewE()
    begin
        Initialize();
        State := 'NewE';
        Out := One172('SRStmt', '');
        Out += One172('SRStmt', 'Yes');
        Out += One172('SRStmt', 'No');
        Assert.AreEqual('new=ok;has=Yes,No,;rec=PRE/caller|Yes>new=ok;rec=PRE/caller|No>new=ok;rec=PRE/caller|', Out, 'ConfirmationDialog_SRStmt_none_group_NewE');
    end;

    [Test]
    [HandlerFunctions('H172')]
    procedure ConfirmationDialog_SR_none_group_Del()
    begin
        Initialize();
        State := 'Del';
        Out := One172('SR', '');
        Out += One172('SR', 'Yes');
        Out += One172('SR', 'No');
        Assert.AreEqual('has=Yes,No,;ret=Cancel;rec=A/caller|Yes>ret=Yes;rec=A/stored|No>ret=No;rec=A/stored|', Out, 'ConfirmationDialog_SR_none_group_Del');
    end;

    [Test]
    [HandlerFunctions('H172')]
    procedure ConfirmationDialog_S0_none_group_Del()
    begin
        Initialize();
        State := 'Del';
        Out := One172('S0', '');
        Out += One172('S0', 'Yes');
        Out += One172('S0', 'No');
        Assert.AreEqual('has=Yes,No,;ret=Cancel;rec=A/caller|Yes>ret=Yes;rec=A/stored|No>ret=No;rec=A/stored|', Out, 'ConfirmationDialog_S0_none_group_Del');
    end;

    [Test]
    [HandlerFunctions('H172')]
    procedure ConfirmationDialog_VL_none_group_Del()
    begin
        Initialize();
        State := 'Del';
        Out := One172('VL', '');
        Out += One172('VL', 'Yes');
        Out += One172('VL', 'No');
        Assert.AreEqual('has=Yes,No,;ret=Cancel;get=A/stored|Yes>ret=Yes;get=A/stored|No>ret=No;get=A/stored|', Out, 'ConfirmationDialog_VL_none_group_Del');
    end;

    [Test]
    [HandlerFunctions('H172')]
    procedure ConfirmationDialog_SR_none_group_ModOut()
    begin
        Initialize();
        State := 'ModOut';
        Out := One172('SR', '');
        Out += One172('SR', 'Yes');
        Out += One172('SR', 'No');
        Assert.AreEqual('has=Yes,No,;ret=Cancel;rec=A/caller|Yes>ret=Yes;rec=A/stored|No>ret=No;rec=A/stored|', Out, 'ConfirmationDialog_SR_none_group_ModOut');
    end;

    [Test]
    [HandlerFunctions('H172')]
    procedure ConfirmationDialog_S0_none_group_ModOut()
    begin
        Initialize();
        State := 'ModOut';
        Out := One172('S0', '');
        Out += One172('S0', 'Yes');
        Out += One172('S0', 'No');
        Assert.AreEqual('has=Yes,No,;ret=Cancel;rec=A/caller|Yes>ret=Yes;rec=A/stored|No>ret=No;rec=A/stored|', Out, 'ConfirmationDialog_S0_none_group_ModOut');
    end;

    [Test]
    [HandlerFunctions('H172')]
    procedure ConfirmationDialog_VL_none_group_ModOut()
    begin
        Initialize();
        State := 'ModOut';
        Out := One172('VL', '');
        Out += One172('VL', 'Yes');
        Out += One172('VL', 'No');
        Assert.AreEqual('has=Yes,No,;ret=Cancel;get=A/stored|Yes>ret=Yes;get=A/stored|No>ret=No;get=A/stored|', Out, 'ConfirmationDialog_VL_none_group_ModOut');
    end;

    [Test]
    [HandlerFunctions('H173')]
    procedure ConfirmationDialog_SR_none_group_FindF()
    begin
        Initialize();
        State := 'FindF';
        Out := One173('SR', '');
        Out += One173('SR', 'Yes');
        Out += One173('SR', 'No');
        Assert.AreEqual('has=Yes,No,;ret=Cancel;rec=A/caller|Yes>ret=Yes;rec=/|No>ret=No;rec=/|', Out, 'ConfirmationDialog_SR_none_group_FindF');
    end;

    [Test]
    [HandlerFunctions('H173')]
    procedure ConfirmationDialog_S0_none_group_FindF()
    begin
        Initialize();
        State := 'FindF';
        Out := One173('S0', '');
        Out += One173('S0', 'Yes');
        Out += One173('S0', 'No');
        Assert.AreEqual('has=Yes,No,;ret=Cancel;rec=A/caller|Yes>ret=Yes;rec=/|No>ret=No;rec=/|', Out, 'ConfirmationDialog_S0_none_group_FindF');
    end;

    [Test]
    [HandlerFunctions('H173')]
    procedure ConfirmationDialog_VL_none_group_FindF()
    begin
        Initialize();
        State := 'FindF';
        Out := One173('VL', '');
        Out += One173('VL', 'Yes');
        Out += One173('VL', 'No');
        Assert.AreEqual('has=Yes,No,;ret=Cancel;get=/|Yes>ret=Yes;get=/|No>ret=No;get=/|', Out, 'ConfirmationDialog_VL_none_group_FindF');
    end;

    [Test]
    [HandlerFunctions('H174')]
    procedure ConfirmationDialog_SRStmt_true_group_Row()
    begin
        Initialize();
        State := 'Row';
        Out := One174('SRStmt', '');
        Out += One174('SRStmt', 'Yes');
        Out += One174('SRStmt', 'No');
        Assert.AreEqual('has=Yes,No,;rec=A/caller|Yes>rec=A/caller|No>rec=A/caller|', Out, 'ConfirmationDialog_SRStmt_true_group_Row');
    end;

    [Test]
    [HandlerFunctions('H175')]
    procedure ConfirmationDialog_S_false_nocap_Row()
    begin
        Initialize();
        State := 'Row';
        Out := One175('S', '');
        Out += One175('S', 'Yes');
        Out += One175('S', 'No');
        Assert.AreEqual('has=Yes,No,;ret=Cancel|Yes>ret=Yes|No>ret=No|', Out, 'ConfirmationDialog_S_false_nocap_Row');
    end;

    local procedure One172(Form: Text; DoAct: Text) Result: Text
    var
        Row: Record "BA T172";
        Got2: Record "BA T172";
        Pg: Page "BA P172";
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
                    Ret := Page.RunModal(Page::"BA P172", Row);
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
                    Page.RunModal(Page::"BA P172", Row);
                    Got += 'rec=' + Row."Code" + '/' + Row.Name;
                end;
        end;
        Result += Got + '|';
    end;

    [ModalPageHandler]
    procedure H172(var P: TestPage "BA P172")
    var
        I: Integer;
        E: Boolean;
        V: Boolean;
    begin
        ChangeRow(Database::"BA T172");
        if State in ['NewE', 'NewR'] then
            if TryNew172(P) then
                Got += 'new=ok;'
            else
                Got += 'new=!' + GetLastErrorCode() + ';';
        if Act = '' then begin
            Got += 'has=';
            for I := 1 to 4 do
                if TryRead172(P, I, E, V) then
                    AddFound(I, E, V)
                else
                    AddMissing(I);
            Got += ';';
        end else
            if not TryInvoke172(P, Act) then
                Got += 'invoke=!' + GetLastErrorCode() + ';';
    end;

    [TryFunction]
    local procedure TryNew172(var P: TestPage "BA P172")
    begin
        P.New();
    end;

    [TryFunction]
    local procedure TryRead172(var P: TestPage "BA P172"; I: Integer; var E: Boolean; var V: Boolean)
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
    local procedure TryInvoke172(var P: TestPage "BA P172"; Which: Text)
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

    local procedure One173(Form: Text; DoAct: Text) Result: Text
    var
        Row: Record "BA T173";
        Got2: Record "BA T173";
        Pg: Page "BA P173";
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
                    Ret := Page.RunModal(Page::"BA P173", Row);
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
    procedure H173(var P: TestPage "BA P173")
    var
        I: Integer;
        E: Boolean;
        V: Boolean;
    begin
        if Act = '' then begin
            Got += 'has=';
            for I := 1 to 4 do
                if TryRead173(P, I, E, V) then
                    AddFound(I, E, V)
                else
                    AddMissing(I);
            Got += ';';
        end else
            if not TryInvoke173(P, Act) then
                Got += 'invoke=!' + GetLastErrorCode() + ';';
    end;

    [TryFunction]
    local procedure TryRead173(var P: TestPage "BA P173"; I: Integer; var E: Boolean; var V: Boolean)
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
    local procedure TryInvoke173(var P: TestPage "BA P173"; Which: Text)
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

    local procedure One174(Form: Text; DoAct: Text) Result: Text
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
        Page.RunModal(Page::"BA P174", Row);
        Got += 'rec=' + Row."Code" + '/' + Row.Name;
        Result += Got + '|';
    end;

    [ModalPageHandler]
    procedure H174(var P: TestPage "BA P174")
    var
        I: Integer;
        E: Boolean;
        V: Boolean;
    begin
        if Act = '' then begin
            Got += 'has=';
            for I := 1 to 4 do
                if TryRead174(P, I, E, V) then
                    AddFound(I, E, V)
                else
                    AddMissing(I);
            Got += ';';
        end else
            if not TryInvoke174(P, Act) then
                Got += 'invoke=!' + GetLastErrorCode() + ';';
    end;

    [TryFunction]
    local procedure TryRead174(var P: TestPage "BA P174"; I: Integer; var E: Boolean; var V: Boolean)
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
    local procedure TryInvoke174(var P: TestPage "BA P174"; Which: Text)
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

    local procedure One175(Form: Text; DoAct: Text) Result: Text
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
        Ret := Page.RunModal(Page::"BA P175");
        Got += 'ret=' + Format(Ret);
        Result += Got + '|';
    end;

    [ModalPageHandler]
    procedure H175(var P: TestPage "BA P175")
    var
        I: Integer;
        E: Boolean;
        V: Boolean;
    begin
        if Act = '' then begin
            Got += 'has=';
            for I := 1 to 4 do
                if TryRead175(P, I, E, V) then
                    AddFound(I, E, V)
                else
                    AddMissing(I);
            Got += ';';
        end else
            if not TryInvoke175(P, Act) then
                Got += 'invoke=!' + GetLastErrorCode() + ';';
    end;

    [TryFunction]
    local procedure TryRead175(var P: TestPage "BA P175"; I: Integer; var E: Boolean; var V: Boolean)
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
    local procedure TryInvoke175(var P: TestPage "BA P175"; Which: Text)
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
