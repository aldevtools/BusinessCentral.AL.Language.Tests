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

table 76222 "BA T38"
{
    DataClassification = SystemMetadata;
    LookupPageId = "BA P38";
    fields
    {
        field(1; "Code"; Code[10]) { }
        field(2; Name; Text[30]) { }
        field(3; Grp; Code[10]) { }
    }
    keys { key(PK; "Code") { Clustered = true; } }
}

page 76250 "BA P38"
{
    PageType = Card;
    SourceTable = "BA T38";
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

table 76223 "BA T39"
{
    DataClassification = SystemMetadata;
    LookupPageId = "BA P39";
    fields
    {
        field(1; "Code"; Code[10]) { }
        field(2; Name; Text[30]) { }
        field(3; Grp; Code[10]) { }
    }
    keys { key(PK; "Code") { Clustered = true; } }
}

page 76251 "BA P39"
{
    PageType = Card;
    SourceTable = "BA T39";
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

page 76252 "BA P40"
{
    PageType = Card;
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

table 76224 "BA T41"
{
    DataClassification = SystemMetadata;
    LookupPageId = "BA P41";
    fields
    {
        field(1; "Code"; Code[10]) { }
        field(2; Name; Text[30]) { }
        field(3; Grp; Code[10]) { }
    }
    keys { key(PK; "Code") { Clustered = true; } }
}

page 76253 "BA P41"
{
    PageType = Card;
    SourceTable = "BA T41";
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

codeunit 76209 "BA Card Actions 3"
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
    [HandlerFunctions('H38')]
    procedure Card_SR_none_group_Empty()
    begin
        Initialize();
        State := 'Empty';
        Out := One38('SR', '');
        Out += One38('SR', 'OK');
        Out += One38('SR', 'Cancel');
        Assert.AreEqual('has=OK,Cancel,;ret=LookupCancel;rec=/|OK>ret=LookupOK;rec=/|Cancel>ret=LookupCancel;rec=/|', Out, 'Card_SR_none_group_Empty');
    end;

    [Test]
    [HandlerFunctions('H38')]
    procedure Card_SRStmt_none_group_Empty()
    begin
        Initialize();
        State := 'Empty';
        Out := One38('SRStmt', '');
        Out += One38('SRStmt', 'OK');
        Assert.AreEqual('has=OK,;rec=PRE/caller|OK>rec=PRE/caller|', Out, 'Card_SRStmt_none_group_Empty');
    end;

    [Test]
    [HandlerFunctions('H38')]
    procedure Card_S0_none_group_NewE()
    begin
        Initialize();
        State := 'NewE';
        Out := One38('S0', '');
        Out += One38('S0', 'OK');
        Out += One38('S0', 'Cancel');
        Assert.AreEqual('new=ok;has=OK,Cancel,;ret=LookupCancel;rec=/|OK>new=ok;ret=LookupOK;rec=/|Cancel>new=ok;ret=LookupCancel;rec=/|', Out, 'Card_S0_none_group_NewE');
    end;

    [Test]
    [HandlerFunctions('H38')]
    procedure Card_SStmt_none_group_NewE()
    begin
        Initialize();
        State := 'NewE';
        Out := One38('SStmt', '');
        Out += One38('SStmt', 'OK');
        Assert.AreEqual('new=ok;has=OK,;|OK>new=ok;|', Out, 'Card_SStmt_none_group_NewE');
    end;

    [Test]
    [HandlerFunctions('H38')]
    procedure Card_V_none_group_NewR()
    begin
        Initialize();
        State := 'NewR';
        Out := One38('V', '');
        Out += One38('V', 'OK');
        Assert.AreEqual('new=ok;has=OK,;ret=OK;get=/|OK>new=ok;ret=OK;get=/|', Out, 'Card_V_none_group_NewR');
    end;

    [Test]
    [HandlerFunctions('H38')]
    procedure Card_SR_none_group_Del()
    begin
        Initialize();
        State := 'Del';
        Out := One38('SR', '');
        Out += One38('SR', 'OK');
        Out += One38('SR', 'Cancel');
        Assert.AreEqual('has=OK,Cancel,;ret=LookupCancel;rec=A/stored|OK>ret=LookupOK;rec=A/stored|Cancel>ret=LookupCancel;rec=/|', Out, 'Card_SR_none_group_Del');
    end;

    [Test]
    [HandlerFunctions('H38')]
    procedure Card_S0_none_group_Del()
    begin
        Initialize();
        State := 'Del';
        Out := One38('S0', '');
        Out += One38('S0', 'OK');
        Out += One38('S0', 'Cancel');
        Assert.AreEqual('has=OK,Cancel,;ret=LookupCancel;rec=A/stored|OK>ret=LookupOK;rec=A/stored|Cancel>ret=LookupCancel;rec=/|', Out, 'Card_S0_none_group_Del');
    end;

    [Test]
    [HandlerFunctions('H38')]
    procedure Card_VL_none_group_Del()
    begin
        Initialize();
        State := 'Del';
        Out := One38('VL', '');
        Out += One38('VL', 'OK');
        Out += One38('VL', 'Cancel');
        Assert.AreEqual('has=OK,Cancel,;ret=LookupCancel;get=A/stored|OK>ret=LookupOK;get=A/stored|Cancel>ret=LookupCancel;get=/|', Out, 'Card_VL_none_group_Del');
    end;

    [Test]
    [HandlerFunctions('H38')]
    procedure Card_SR_none_group_ModOut()
    begin
        Initialize();
        State := 'ModOut';
        Out := One38('SR', '');
        Out += One38('SR', 'OK');
        Out += One38('SR', 'Cancel');
        Assert.AreEqual('has=OK,Cancel,;ret=LookupCancel;rec=A/stored|OK>ret=LookupOK;rec=A/stored|Cancel>ret=LookupCancel;rec=/|', Out, 'Card_SR_none_group_ModOut');
    end;

    [Test]
    [HandlerFunctions('H38')]
    procedure Card_S0_none_group_ModOut()
    begin
        Initialize();
        State := 'ModOut';
        Out := One38('S0', '');
        Out += One38('S0', 'OK');
        Out += One38('S0', 'Cancel');
        Assert.AreEqual('has=OK,Cancel,;ret=LookupCancel;rec=A/stored|OK>ret=LookupOK;rec=A/stored|Cancel>ret=LookupCancel;rec=/|', Out, 'Card_S0_none_group_ModOut');
    end;

    [Test]
    [HandlerFunctions('H38')]
    procedure Card_VL_none_group_ModOut()
    begin
        Initialize();
        State := 'ModOut';
        Out := One38('VL', '');
        Out += One38('VL', 'OK');
        Out += One38('VL', 'Cancel');
        Assert.AreEqual('has=OK,Cancel,;ret=LookupCancel;get=A/stored|OK>ret=LookupOK;get=A/stored|Cancel>ret=LookupCancel;get=/|', Out, 'Card_VL_none_group_ModOut');
    end;

    [Test]
    [HandlerFunctions('H39')]
    procedure Card_S_none_group_FindF()
    begin
        Initialize();
        State := 'FindF';
        Out := One39('S', '');
        Out += One39('S', 'OK');
        Out += One39('S', 'Cancel');
        Assert.AreEqual('has=OK,Cancel,;ret=LookupCancel|OK>ret=LookupOK|Cancel>ret=LookupCancel|', Out, 'Card_S_none_group_FindF');
    end;

    [Test]
    [HandlerFunctions('H39')]
    procedure Card_SR_none_group_FindF()
    begin
        Initialize();
        State := 'FindF';
        Out := One39('SR', '');
        Out += One39('SR', 'OK');
        Out += One39('SR', 'Cancel');
        Assert.AreEqual('has=OK,Cancel,;ret=LookupCancel;rec=/|OK>ret=LookupOK;rec=/|Cancel>ret=LookupCancel;rec=/|', Out, 'Card_SR_none_group_FindF');
    end;

    [Test]
    [HandlerFunctions('H39')]
    procedure Card_S0_none_group_FindF()
    begin
        Initialize();
        State := 'FindF';
        Out := One39('S0', '');
        Out += One39('S0', 'OK');
        Out += One39('S0', 'Cancel');
        Assert.AreEqual('has=OK,Cancel,;ret=LookupCancel;rec=/|OK>ret=LookupOK;rec=/|Cancel>ret=LookupCancel;rec=/|', Out, 'Card_S0_none_group_FindF');
    end;

    [Test]
    [HandlerFunctions('H39')]
    procedure Card_VL_none_group_FindF()
    begin
        Initialize();
        State := 'FindF';
        Out := One39('VL', '');
        Out += One39('VL', 'OK');
        Out += One39('VL', 'Cancel');
        Assert.AreEqual('has=OK,Cancel,;ret=LookupCancel;get=/|OK>ret=LookupOK;get=/|Cancel>ret=LookupCancel;get=/|', Out, 'Card_VL_none_group_FindF');
    end;

    [Test]
    [HandlerFunctions('H40')]
    procedure Card_S_false_nocap_NewR()
    begin
        Initialize();
        State := 'NewR';
        Out := One40('S', '');
        Out += One40('S', 'OK');
        Out += One40('S', 'Cancel');
        Assert.AreEqual('new=ok;has=OK,Cancel,;ret=LookupCancel|OK>new=ok;ret=LookupOK|Cancel>new=ok;ret=LookupCancel|', Out, 'Card_S_false_nocap_NewR');
    end;

    [Test]
    [HandlerFunctions('H41')]
    procedure Card_VL_none_nocap_Empty()
    begin
        Initialize();
        State := 'Empty';
        Out := One41('VL', '');
        Out += One41('VL', 'OK');
        Out += One41('VL', 'Cancel');
        Assert.AreEqual('has=OK,Cancel,;ret=LookupCancel;get=/|OK>ret=LookupOK;get=/|Cancel>ret=LookupCancel;get=/|', Out, 'Card_VL_none_nocap_Empty');
    end;

    [Test]
    [HandlerFunctions('H41')]
    procedure Card_SRStmt_none_nocap_Empty()
    begin
        Initialize();
        State := 'Empty';
        Out := One41('SRStmt', '');
        Out += One41('SRStmt', 'OK');
        Assert.AreEqual('has=OK,;rec=PRE/caller|OK>rec=PRE/caller|', Out, 'Card_SRStmt_none_nocap_Empty');
    end;

    [Test]
    [HandlerFunctions('H41')]
    procedure Card_TR_none_nocap_NewE()
    begin
        Initialize();
        State := 'NewE';
        Out := One41('TR', '');
        Out += One41('TR', 'OK');
        Out += One41('TR', 'Cancel');
        Assert.AreEqual('new=ok;has=OK,Cancel,;field=|OK>new=ok;field=|Cancel>new=ok;field=|', Out, 'Card_TR_none_nocap_NewE');
    end;

    [Test]
    [HandlerFunctions('H41')]
    procedure Card_V_none_nocap_NewE()
    begin
        Initialize();
        State := 'NewE';
        Out := One41('V', '');
        Out += One41('V', 'OK');
        Assert.AreEqual('new=ok;has=OK,;ret=OK;get=/|OK>new=ok;ret=OK;get=/|', Out, 'Card_V_none_nocap_NewE');
    end;

    [Test]
    [HandlerFunctions('H41')]
    procedure Card_TR_none_nocap_NewR()
    begin
        Initialize();
        State := 'NewR';
        Out := One41('TR', '');
        Out += One41('TR', 'OK');
        Out += One41('TR', 'Cancel');
        Assert.AreEqual('new=ok;has=OK,Cancel,;field=|OK>new=ok;field=|Cancel>new=ok;field=|', Out, 'Card_TR_none_nocap_NewR');
    end;

    [Test]
    [HandlerFunctions('H41')]
    procedure Card_SR_none_nocap_Del()
    begin
        Initialize();
        State := 'Del';
        Out := One41('SR', '');
        Out += One41('SR', 'OK');
        Out += One41('SR', 'Cancel');
        Assert.AreEqual('has=OK,Cancel,;ret=LookupCancel;rec=A/stored|OK>ret=LookupOK;rec=A/stored|Cancel>ret=LookupCancel;rec=/|', Out, 'Card_SR_none_nocap_Del');
    end;

    [Test]
    [HandlerFunctions('H41')]
    procedure Card_S0_none_nocap_Del()
    begin
        Initialize();
        State := 'Del';
        Out := One41('S0', '');
        Out += One41('S0', 'OK');
        Out += One41('S0', 'Cancel');
        Assert.AreEqual('has=OK,Cancel,;ret=LookupCancel;rec=A/stored|OK>ret=LookupOK;rec=A/stored|Cancel>ret=LookupCancel;rec=/|', Out, 'Card_S0_none_nocap_Del');
    end;

    [Test]
    [HandlerFunctions('H41')]
    procedure Card_VL_none_nocap_Del()
    begin
        Initialize();
        State := 'Del';
        Out := One41('VL', '');
        Out += One41('VL', 'OK');
        Out += One41('VL', 'Cancel');
        Assert.AreEqual('has=OK,Cancel,;ret=LookupCancel;get=A/stored|OK>ret=LookupOK;get=A/stored|Cancel>ret=LookupCancel;get=/|', Out, 'Card_VL_none_nocap_Del');
    end;

    [Test]
    [HandlerFunctions('H41')]
    procedure Card_SR_none_nocap_ModOut()
    begin
        Initialize();
        State := 'ModOut';
        Out := One41('SR', '');
        Out += One41('SR', 'OK');
        Out += One41('SR', 'Cancel');
        Assert.AreEqual('has=OK,Cancel,;ret=LookupCancel;rec=A/stored|OK>ret=LookupOK;rec=A/stored|Cancel>ret=LookupCancel;rec=/|', Out, 'Card_SR_none_nocap_ModOut');
    end;

    [Test]
    [HandlerFunctions('H41')]
    procedure Card_S0_none_nocap_ModOut()
    begin
        Initialize();
        State := 'ModOut';
        Out := One41('S0', '');
        Out += One41('S0', 'OK');
        Out += One41('S0', 'Cancel');
        Assert.AreEqual('has=OK,Cancel,;ret=LookupCancel;rec=A/stored|OK>ret=LookupOK;rec=A/stored|Cancel>ret=LookupCancel;rec=/|', Out, 'Card_S0_none_nocap_ModOut');
    end;

    [Test]
    [HandlerFunctions('H41')]
    procedure Card_VL_none_nocap_ModOut()
    begin
        Initialize();
        State := 'ModOut';
        Out := One41('VL', '');
        Out += One41('VL', 'OK');
        Out += One41('VL', 'Cancel');
        Assert.AreEqual('has=OK,Cancel,;ret=LookupCancel;get=A/stored|OK>ret=LookupOK;get=A/stored|Cancel>ret=LookupCancel;get=/|', Out, 'Card_VL_none_nocap_ModOut');
    end;

    local procedure One38(Form: Text; DoAct: Text) Result: Text
    var
        Row: Record "BA T38";
        Got2: Record "BA T38";
        Pg: Page "BA P38";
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
                    Ret := Page.RunModal(Page::"BA P38", Row);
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
                    Page.RunModal(Page::"BA P38");
                end;
            'SRStmt':
                begin
                    Page.RunModal(Page::"BA P38", Row);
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
    procedure H38(var P: TestPage "BA P38")
    var
        I: Integer;
        E: Boolean;
        V: Boolean;
    begin
        ChangeRow(Database::"BA T38");
        if State in ['NewE', 'NewR'] then
            if TryNew38(P) then
                Got += 'new=ok;'
            else
                Got += 'new=!' + GetLastErrorCode() + ';';
        if Act = '' then begin
            Got += 'has=';
            for I := 1 to 4 do
                if TryRead38(P, I, E, V) then
                    AddFound(I, E, V)
                else
                    AddMissing(I);
            Got += ';';
        end else
            if not TryInvoke38(P, Act) then
                Got += 'invoke=!' + GetLastErrorCode() + ';';
    end;

    [TryFunction]
    local procedure TryNew38(var P: TestPage "BA P38")
    begin
        P.New();
    end;

    [TryFunction]
    local procedure TryRead38(var P: TestPage "BA P38"; I: Integer; var E: Boolean; var V: Boolean)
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
    local procedure TryInvoke38(var P: TestPage "BA P38"; Which: Text)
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

    local procedure One39(Form: Text; DoAct: Text) Result: Text
    var
        Row: Record "BA T39";
        Got2: Record "BA T39";
        Pg: Page "BA P39";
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
                    Ret := Page.RunModal(Page::"BA P39");
                    Got += 'ret=' + Format(Ret);
                end;
            'SR':
                begin
                    Ret := Page.RunModal(Page::"BA P39", Row);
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
    procedure H39(var P: TestPage "BA P39")
    var
        I: Integer;
        E: Boolean;
        V: Boolean;
    begin
        if Act = '' then begin
            Got += 'has=';
            for I := 1 to 4 do
                if TryRead39(P, I, E, V) then
                    AddFound(I, E, V)
                else
                    AddMissing(I);
            Got += ';';
        end else
            if not TryInvoke39(P, Act) then
                Got += 'invoke=!' + GetLastErrorCode() + ';';
    end;

    [TryFunction]
    local procedure TryRead39(var P: TestPage "BA P39"; I: Integer; var E: Boolean; var V: Boolean)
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
    local procedure TryInvoke39(var P: TestPage "BA P39"; Which: Text)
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

    local procedure One40(Form: Text; DoAct: Text) Result: Text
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
        Ret := Page.RunModal(Page::"BA P40");
        Got += 'ret=' + Format(Ret);
        Result += Got + '|';
    end;

    [ModalPageHandler]
    procedure H40(var P: TestPage "BA P40")
    var
        I: Integer;
        E: Boolean;
        V: Boolean;
    begin
        if State in ['NewE', 'NewR'] then
            if TryNew40(P) then
                Got += 'new=ok;'
            else
                Got += 'new=!' + GetLastErrorCode() + ';';
        if Act = '' then begin
            Got += 'has=';
            for I := 1 to 4 do
                if TryRead40(P, I, E, V) then
                    AddFound(I, E, V)
                else
                    AddMissing(I);
            Got += ';';
        end else
            if not TryInvoke40(P, Act) then
                Got += 'invoke=!' + GetLastErrorCode() + ';';
    end;

    [TryFunction]
    local procedure TryNew40(var P: TestPage "BA P40")
    begin
        P.New();
    end;

    [TryFunction]
    local procedure TryRead40(var P: TestPage "BA P40"; I: Integer; var E: Boolean; var V: Boolean)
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
    local procedure TryInvoke40(var P: TestPage "BA P40"; Which: Text)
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

    local procedure One41(Form: Text; DoAct: Text) Result: Text
    var
        Row: Record "BA T41";
        Got2: Record "BA T41";
        Pg: Page "BA P41";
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
                    Ret := Page.RunModal(Page::"BA P41", Row);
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
                    HostPage.R41.Lookup();
                    Got += 'field=' + HostPage.R41.Value();
                    HostPage.Close();
                end;
            'SRStmt':
                begin
                    Page.RunModal(Page::"BA P41", Row);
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
    procedure H41(var P: TestPage "BA P41")
    var
        I: Integer;
        E: Boolean;
        V: Boolean;
    begin
        ChangeRow(Database::"BA T41");
        if State in ['NewE', 'NewR'] then
            if TryNew41(P) then
                Got += 'new=ok;'
            else
                Got += 'new=!' + GetLastErrorCode() + ';';
        if Act = '' then begin
            Got += 'has=';
            for I := 1 to 4 do
                if TryRead41(P, I, E, V) then
                    AddFound(I, E, V)
                else
                    AddMissing(I);
            Got += ';';
        end else
            if not TryInvoke41(P, Act) then
                Got += 'invoke=!' + GetLastErrorCode() + ';';
    end;

    [TryFunction]
    local procedure TryNew41(var P: TestPage "BA P41")
    begin
        P.New();
    end;

    [TryFunction]
    local procedure TryRead41(var P: TestPage "BA P41"; I: Integer; var E: Boolean; var V: Boolean)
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
    local procedure TryInvoke41(var P: TestPage "BA P41"; Which: Text)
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
