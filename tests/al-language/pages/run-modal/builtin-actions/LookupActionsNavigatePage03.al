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

table 76299 "BA T145"
{
    DataClassification = SystemMetadata;
    LookupPageId = "BA P145";
    fields
    {
        field(1; "Code"; Code[10]) { }
        field(2; Name; Text[30]) { }
        field(3; Grp; Code[10]) { }
    }
    keys { key(PK; "Code") { Clustered = true; } }
}

page 76371 "BA P145"
{
    PageType = NavigatePage;
    SourceTable = "BA T145";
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

page 76372 "BA P146"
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
        CurrPage.LookupMode(true);
    end;
}

page 76373 "BA P147"
{
    PageType = NavigatePage;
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

table 76300 "BA T148"
{
    DataClassification = SystemMetadata;
    LookupPageId = "BA P148";
    fields
    {
        field(1; "Code"; Code[10]) { }
        field(2; Name; Text[30]) { }
        field(3; Grp; Code[10]) { }
    }
    keys { key(PK; "Code") { Clustered = true; } }
}

page 76374 "BA P148"
{
    PageType = NavigatePage;
    SourceTable = "BA T148";
    SourceTableView = where(Grp = const('A'));
    ApplicationArea = All;
    layout
    {
        area(Content)
        {
            repeater(Rows) { ShowCaption = false; field("Code"; Rec."Code") { ApplicationArea = All; } field(Name; Rec.Name) { ApplicationArea = All; } }
        }
    }
}

table 76301 "BA T149"
{
    DataClassification = SystemMetadata;
    LookupPageId = "BA P149";
    fields
    {
        field(1; "Code"; Code[10]) { }
        field(2; Name; Text[30]) { }
        field(3; Grp; Code[10]) { }
    }
    keys { key(PK; "Code") { Clustered = true; } }
}

page 76375 "BA P149"
{
    PageType = NavigatePage;
    SourceTable = "BA T149";
    SourceTableView = where(Grp = const('A'));
    ApplicationArea = All;
    layout
    {
        area(Content)
        {
            repeater(Rows) { ShowCaption = false; field("Code"; Rec."Code") { ApplicationArea = All; } field(Name; Rec.Name) { ApplicationArea = All; } }
        }
    }
    trigger OnFindRecord(Which: Text): Boolean
    begin
        exit(false);
    end;
}

page 76376 "BA P150"
{
    PageType = NavigatePage;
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
        CurrPage.LookupMode(true);
    end;
}

codeunit 76413 "BA NavigatePage Actions 3"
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
    [HandlerFunctions('H145')]
    procedure NavigatePage_SR_none_group_FindF()
    begin
        Initialize();
        State := 'FindF';
        Out := One145('SR', '');
        Out += One145('SR', 'OK');
        Assert.AreEqual('has=OK,;ret=OK;rec=/|OK>ret=OK;rec=/|', Out, 'NavigatePage_SR_none_group_FindF');
    end;

    [Test]
    [HandlerFunctions('H145')]
    procedure NavigatePage_S0_none_group_FindF()
    begin
        Initialize();
        State := 'FindF';
        Out := One145('S0', '');
        Out += One145('S0', 'OK');
        Assert.AreEqual('has=OK,;ret=OK;rec=/|OK>ret=OK;rec=/|', Out, 'NavigatePage_S0_none_group_FindF');
    end;

    [Test]
    [HandlerFunctions('H145')]
    procedure NavigatePage_VL_none_group_FindF()
    begin
        Initialize();
        State := 'FindF';
        Out := One145('VL', '');
        Out += One145('VL', 'OK');
        Assert.AreEqual('has=OK,;ret=OK;get=/|OK>ret=OK;get=/|', Out, 'NavigatePage_VL_none_group_FindF');
    end;

    [Test]
    [HandlerFunctions('H146')]
    procedure NavigatePage_V_true_group_Row()
    begin
        Initialize();
        State := 'Row';
        Out := One146('V', '');
        Out += One146('V', 'OK');
        Assert.AreEqual('has=OK,;ret=OK;get=A/stored|OK>ret=OK;get=A/stored|', Out, 'NavigatePage_V_true_group_Row');
    end;

    [Test]
    [HandlerFunctions('H147')]
    procedure NavigatePage_SR_false_nocap_Row()
    begin
        Initialize();
        State := 'Row';
        Out := One147('SR', '');
        Out += One147('SR', 'OK');
        Assert.AreEqual('has=OK,;ret=OK;rec=A/stored|OK>ret=OK;rec=A/stored|', Out, 'NavigatePage_SR_false_nocap_Row');
    end;

    [Test]
    [HandlerFunctions('H148')]
    procedure NavigatePage_SR_none_nocap_Empty()
    begin
        Initialize();
        State := 'Empty';
        Out := One148('SR', '');
        Out += One148('SR', 'OK');
        Assert.AreEqual('has=OK,;ret=OK;rec=/|OK>ret=OK;rec=/|', Out, 'NavigatePage_SR_none_nocap_Empty');
    end;

    [Test]
    [HandlerFunctions('H148')]
    procedure NavigatePage_V_none_nocap_Empty()
    begin
        Initialize();
        State := 'Empty';
        Out := One148('V', '');
        Out += One148('V', 'OK');
        Assert.AreEqual('has=OK,;ret=OK;get=/|OK>ret=OK;get=/|', Out, 'NavigatePage_V_none_nocap_Empty');
    end;

    [Test]
    [HandlerFunctions('H148')]
    procedure NavigatePage_S0_none_nocap_NewE()
    begin
        Initialize();
        State := 'NewE';
        Out := One148('S0', '');
        Out += One148('S0', 'OK');
        Assert.AreEqual('new=ok;has=OK,;ret=OK;rec=/|OK>new=ok;ret=OK;rec=/|', Out, 'NavigatePage_S0_none_nocap_NewE');
    end;

    [Test]
    [HandlerFunctions('H148')]
    procedure NavigatePage_SStmt_none_nocap_NewE()
    begin
        Initialize();
        State := 'NewE';
        Out := One148('SStmt', '');
        Out += One148('SStmt', 'OK');
        Assert.AreEqual('new=ok;has=OK,;|OK>new=ok;|', Out, 'NavigatePage_SStmt_none_nocap_NewE');
    end;

    [Test]
    [HandlerFunctions('H148')]
    procedure NavigatePage_SR_none_nocap_Del()
    begin
        Initialize();
        State := 'Del';
        Out := One148('SR', '');
        Out += One148('SR', 'OK');
        Assert.AreEqual('has=OK,;ret=OK;rec=A/stored|OK>ret=OK;rec=A/stored|', Out, 'NavigatePage_SR_none_nocap_Del');
    end;

    [Test]
    [HandlerFunctions('H148')]
    procedure NavigatePage_S0_none_nocap_Del()
    begin
        Initialize();
        State := 'Del';
        Out := One148('S0', '');
        Out += One148('S0', 'OK');
        Assert.AreEqual('has=OK,;ret=OK;rec=A/stored|OK>ret=OK;rec=A/stored|', Out, 'NavigatePage_S0_none_nocap_Del');
    end;

    [Test]
    [HandlerFunctions('H148')]
    procedure NavigatePage_VL_none_nocap_Del()
    begin
        Initialize();
        State := 'Del';
        Out := One148('VL', '');
        Out += One148('VL', 'OK');
        Assert.AreEqual('has=OK,;ret=OK;get=A/stored|OK>ret=OK;get=A/stored|', Out, 'NavigatePage_VL_none_nocap_Del');
    end;

    [Test]
    [HandlerFunctions('H148')]
    procedure NavigatePage_SStmt_none_nocap_Del()
    begin
        Initialize();
        State := 'Del';
        Out := One148('SStmt', '');
        Out += One148('SStmt', 'OK');
        Assert.AreEqual('has=OK,;|OK>|', Out, 'NavigatePage_SStmt_none_nocap_Del');
    end;

    [Test]
    [HandlerFunctions('H148')]
    procedure NavigatePage_SR_none_nocap_ModOut()
    begin
        Initialize();
        State := 'ModOut';
        Out := One148('SR', '');
        Out += One148('SR', 'OK');
        Assert.AreEqual('has=OK,;ret=OK;rec=A/stored|OK>ret=OK;rec=A/stored|', Out, 'NavigatePage_SR_none_nocap_ModOut');
    end;

    [Test]
    [HandlerFunctions('H148')]
    procedure NavigatePage_S0_none_nocap_ModOut()
    begin
        Initialize();
        State := 'ModOut';
        Out := One148('S0', '');
        Out += One148('S0', 'OK');
        Assert.AreEqual('has=OK,;ret=OK;rec=A/stored|OK>ret=OK;rec=A/stored|', Out, 'NavigatePage_S0_none_nocap_ModOut');
    end;

    [Test]
    [HandlerFunctions('H148')]
    procedure NavigatePage_VL_none_nocap_ModOut()
    begin
        Initialize();
        State := 'ModOut';
        Out := One148('VL', '');
        Out += One148('VL', 'OK');
        Assert.AreEqual('has=OK,;ret=OK;get=A/stored|OK>ret=OK;get=A/stored|', Out, 'NavigatePage_VL_none_nocap_ModOut');
    end;

    [Test]
    [HandlerFunctions('H149')]
    procedure NavigatePage_SR_none_nocap_FindF()
    begin
        Initialize();
        State := 'FindF';
        Out := One149('SR', '');
        Out += One149('SR', 'OK');
        Assert.AreEqual('has=OK,;ret=OK;rec=/|OK>ret=OK;rec=/|', Out, 'NavigatePage_SR_none_nocap_FindF');
    end;

    [Test]
    [HandlerFunctions('H149')]
    procedure NavigatePage_S0_none_nocap_FindF()
    begin
        Initialize();
        State := 'FindF';
        Out := One149('S0', '');
        Out += One149('S0', 'OK');
        Assert.AreEqual('has=OK,;ret=OK;rec=/|OK>ret=OK;rec=/|', Out, 'NavigatePage_S0_none_nocap_FindF');
    end;

    [Test]
    [HandlerFunctions('H149')]
    procedure NavigatePage_VL_none_nocap_FindF()
    begin
        Initialize();
        State := 'FindF';
        Out := One149('VL', '');
        Out += One149('VL', 'OK');
        Assert.AreEqual('has=OK,;ret=OK;get=/|OK>ret=OK;get=/|', Out, 'NavigatePage_VL_none_nocap_FindF');
    end;

    [Test]
    [HandlerFunctions('H150')]
    procedure NavigatePage_SStmt_true_nocap_NewE()
    begin
        Initialize();
        State := 'NewE';
        Out := One150('SStmt', '');
        Out += One150('SStmt', 'OK');
        Assert.AreEqual('new=ok;has=OK,;|OK>new=ok;|', Out, 'NavigatePage_SStmt_true_nocap_NewE');
    end;

    local procedure One145(Form: Text; DoAct: Text) Result: Text
    var
        Row: Record "BA T145";
        Got2: Record "BA T145";
        Pg: Page "BA P145";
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
                    Ret := Page.RunModal(Page::"BA P145", Row);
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
    procedure H145(var P: TestPage "BA P145")
    var
        I: Integer;
        E: Boolean;
        V: Boolean;
    begin
        if Act = '' then begin
            Got += 'has=';
            for I := 1 to 4 do
                if TryRead145(P, I, E, V) then
                    AddFound(I, E, V)
                else
                    AddMissing(I);
            Got += ';';
        end else
            if not TryInvoke145(P, Act) then
                Got += 'invoke=!' + GetLastErrorCode() + ';';
    end;

    [TryFunction]
    local procedure TryRead145(var P: TestPage "BA P145"; I: Integer; var E: Boolean; var V: Boolean)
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
    local procedure TryInvoke145(var P: TestPage "BA P145"; Which: Text)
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

    local procedure One146(Form: Text; DoAct: Text) Result: Text
    var
        Row: Record "BA Row";
        Got2: Record "BA Row";
        Pg: Page "BA P146";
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
    procedure H146(var P: TestPage "BA P146")
    var
        I: Integer;
        E: Boolean;
        V: Boolean;
    begin
        if Act = '' then begin
            Got += 'has=';
            for I := 1 to 4 do
                if TryRead146(P, I, E, V) then
                    AddFound(I, E, V)
                else
                    AddMissing(I);
            Got += ';';
        end else
            if not TryInvoke146(P, Act) then
                Got += 'invoke=!' + GetLastErrorCode() + ';';
    end;

    [TryFunction]
    local procedure TryRead146(var P: TestPage "BA P146"; I: Integer; var E: Boolean; var V: Boolean)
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
    local procedure TryInvoke146(var P: TestPage "BA P146"; Which: Text)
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

    local procedure One147(Form: Text; DoAct: Text) Result: Text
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
        Ret := Page.RunModal(Page::"BA P147", Row);
        Got += 'ret=' + Format(Ret) + ';rec=' + Row."Code" + '/' + Row.Name;
        Result += Got + '|';
    end;

    [ModalPageHandler]
    procedure H147(var P: TestPage "BA P147")
    var
        I: Integer;
        E: Boolean;
        V: Boolean;
    begin
        if Act = '' then begin
            Got += 'has=';
            for I := 1 to 4 do
                if TryRead147(P, I, E, V) then
                    AddFound(I, E, V)
                else
                    AddMissing(I);
            Got += ';';
        end else
            if not TryInvoke147(P, Act) then
                Got += 'invoke=!' + GetLastErrorCode() + ';';
    end;

    [TryFunction]
    local procedure TryRead147(var P: TestPage "BA P147"; I: Integer; var E: Boolean; var V: Boolean)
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
    local procedure TryInvoke147(var P: TestPage "BA P147"; Which: Text)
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

    local procedure One148(Form: Text; DoAct: Text) Result: Text
    var
        Row: Record "BA T148";
        Got2: Record "BA T148";
        Pg: Page "BA P148";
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
                    Ret := Page.RunModal(Page::"BA P148", Row);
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
                    Page.RunModal(Page::"BA P148");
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
    procedure H148(var P: TestPage "BA P148")
    var
        I: Integer;
        E: Boolean;
        V: Boolean;
    begin
        ChangeRow(Database::"BA T148");
        if State in ['NewE', 'NewR'] then
            if TryNew148(P) then
                Got += 'new=ok;'
            else
                Got += 'new=!' + GetLastErrorCode() + ';';
        if Act = '' then begin
            Got += 'has=';
            for I := 1 to 4 do
                if TryRead148(P, I, E, V) then
                    AddFound(I, E, V)
                else
                    AddMissing(I);
            Got += ';';
        end else
            if not TryInvoke148(P, Act) then
                Got += 'invoke=!' + GetLastErrorCode() + ';';
    end;

    [TryFunction]
    local procedure TryNew148(var P: TestPage "BA P148")
    begin
        P.New();
    end;

    [TryFunction]
    local procedure TryRead148(var P: TestPage "BA P148"; I: Integer; var E: Boolean; var V: Boolean)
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
    local procedure TryInvoke148(var P: TestPage "BA P148"; Which: Text)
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

    local procedure One149(Form: Text; DoAct: Text) Result: Text
    var
        Row: Record "BA T149";
        Got2: Record "BA T149";
        Pg: Page "BA P149";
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
                    Ret := Page.RunModal(Page::"BA P149", Row);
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
    procedure H149(var P: TestPage "BA P149")
    var
        I: Integer;
        E: Boolean;
        V: Boolean;
    begin
        if Act = '' then begin
            Got += 'has=';
            for I := 1 to 4 do
                if TryRead149(P, I, E, V) then
                    AddFound(I, E, V)
                else
                    AddMissing(I);
            Got += ';';
        end else
            if not TryInvoke149(P, Act) then
                Got += 'invoke=!' + GetLastErrorCode() + ';';
    end;

    [TryFunction]
    local procedure TryRead149(var P: TestPage "BA P149"; I: Integer; var E: Boolean; var V: Boolean)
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
    local procedure TryInvoke149(var P: TestPage "BA P149"; Which: Text)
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

    local procedure One150(Form: Text; DoAct: Text) Result: Text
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
        Page.RunModal(Page::"BA P150");
        Result += Got + '|';
    end;

    [ModalPageHandler]
    procedure H150(var P: TestPage "BA P150")
    var
        I: Integer;
        E: Boolean;
        V: Boolean;
    begin
        if State in ['NewE', 'NewR'] then
            if TryNew150(P) then
                Got += 'new=ok;'
            else
                Got += 'new=!' + GetLastErrorCode() + ';';
        if Act = '' then begin
            Got += 'has=';
            for I := 1 to 4 do
                if TryRead150(P, I, E, V) then
                    AddFound(I, E, V)
                else
                    AddMissing(I);
            Got += ';';
        end else
            if not TryInvoke150(P, Act) then
                Got += 'invoke=!' + GetLastErrorCode() + ';';
    end;

    [TryFunction]
    local procedure TryNew150(var P: TestPage "BA P150")
    begin
        P.New();
    end;

    [TryFunction]
    local procedure TryRead150(var P: TestPage "BA P150"; I: Integer; var E: Boolean; var V: Boolean)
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
    local procedure TryInvoke150(var P: TestPage "BA P150"; Which: Text)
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
