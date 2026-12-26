// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testaction/testaction-enabled-method
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/page/page-runmodal--method
// Scope: in-scope (Cloud). TestPage in a ModalPageHandler.
// Fixtures used: own tables, pages and test codeunit of this file, the shared row table and host page of
//   LookupActionsCommon.al, Library Assert.
// Probe (values observed on BC 28.5; not observed on BC 27 or 29). Area: which of the built-in OK, Cancel, Yes and No
//   actions a modal page with PageType Document has, what Invoke() of each returns, and what the caller's record holds.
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

table 76243 "BA T67"
{
    DataClassification = SystemMetadata;
    LookupPageId = "BA P67";
    fields
    {
        field(1; "Code"; Code[10]) { }
        field(2; Name; Text[30]) { }
        field(3; Grp; Code[10]) { }
    }
    keys { key(PK; "Code") { Clustered = true; } }
}

page 76281 "BA P67"
{
    PageType = Document;
    SourceTable = "BA T67";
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

table 76244 "BA T68"
{
    DataClassification = SystemMetadata;
    LookupPageId = "BA P68";
    fields
    {
        field(1; "Code"; Code[10]) { }
        field(2; Name; Text[30]) { }
        field(3; Grp; Code[10]) { }
    }
    keys { key(PK; "Code") { Clustered = true; } }
}

page 76282 "BA P68"
{
    PageType = Document;
    SourceTable = "BA T68";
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

table 76245 "BA T69"
{
    DataClassification = SystemMetadata;
    LookupPageId = "BA P69";
    fields
    {
        field(1; "Code"; Code[10]) { }
        field(2; Name; Text[30]) { }
        field(3; Grp; Code[10]) { }
    }
    keys { key(PK; "Code") { Clustered = true; } }
}

page 76287 "BA P69"
{
    PageType = Document;
    SourceTable = "BA T69";
    SourceTableView = where(Grp = const('A'));
    ApplicationArea = All;
    layout
    {
        area(Content)
        {
            repeater(Rows) { Editable = false; field("Code"; Rec."Code") { ApplicationArea = All; } field(Name; Rec.Name) { ApplicationArea = All; } }
        }
    }
}

codeunit 76285 "BA Document Actions 4"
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
    [HandlerFunctions('H67')]
    procedure Document_VL_none_nocap_Row()
    begin
        Initialize();
        State := 'Row';
        Out := One67('VL', '');
        Out += One67('VL', 'OK');
        Out += One67('VL', 'Cancel');
        Assert.AreEqual('has=OK,Cancel,;ret=LookupCancel;get=A/stored|OK>ret=LookupOK;get=A/stored|Cancel>ret=LookupCancel;get=A/stored|', Out, 'Document_VL_none_nocap_Row');
    end;

    [Test]
    [HandlerFunctions('H67')]
    procedure Document_S_none_nocap_Empty()
    begin
        Initialize();
        State := 'Empty';
        Out := One67('S', '');
        Out += One67('S', 'OK');
        Out += One67('S', 'Cancel');
        Assert.AreEqual('has=OK,Cancel,;ret=LookupCancel|OK>ret=LookupOK|Cancel>ret=LookupCancel|', Out, 'Document_S_none_nocap_Empty');
    end;

    [Test]
    [HandlerFunctions('H67')]
    procedure Document_SStmt_none_nocap_Empty()
    begin
        Initialize();
        State := 'Empty';
        Out := One67('SStmt', '');
        Out += One67('SStmt', 'OK');
        Assert.AreEqual('has=OK,;|OK>|', Out, 'Document_SStmt_none_nocap_Empty');
    end;

    [Test]
    [HandlerFunctions('H67')]
    procedure Document_SR_none_nocap_NewE()
    begin
        Initialize();
        State := 'NewE';
        Out := One67('SR', '');
        Out += One67('SR', 'OK');
        Out += One67('SR', 'Cancel');
        Assert.AreEqual('new=ok;has=OK,Cancel,;ret=LookupCancel;rec=/|OK>new=ok;ret=LookupOK;rec=/|Cancel>new=ok;ret=LookupCancel;rec=/|', Out, 'Document_SR_none_nocap_NewE');
    end;

    [Test]
    [HandlerFunctions('H67')]
    procedure Document_SRStmt_none_nocap_NewE()
    begin
        Initialize();
        State := 'NewE';
        Out := One67('SRStmt', '');
        Out += One67('SRStmt', 'OK');
        Assert.AreEqual('new=ok;has=OK,;rec=PRE/caller|OK>new=ok;rec=PRE/caller|', Out, 'Document_SRStmt_none_nocap_NewE');
    end;

    [Test]
    [HandlerFunctions('H67')]
    procedure Document_SRStmt_none_nocap_NewR()
    begin
        Initialize();
        State := 'NewR';
        Out := One67('SRStmt', '');
        Out += One67('SRStmt', 'OK');
        Assert.AreEqual('new=ok;has=OK,;rec=A/caller|OK>new=ok;rec=A/caller|', Out, 'Document_SRStmt_none_nocap_NewR');
    end;

    [Test]
    [HandlerFunctions('H67')]
    procedure Document_SR_none_nocap_Del()
    begin
        Initialize();
        State := 'Del';
        Out := One67('SR', '');
        Out += One67('SR', 'OK');
        Out += One67('SR', 'Cancel');
        Assert.AreEqual('has=OK,Cancel,;ret=LookupCancel;rec=A/stored|OK>ret=LookupOK;rec=A/stored|Cancel>ret=LookupCancel;rec=/|', Out, 'Document_SR_none_nocap_Del');
    end;

    [Test]
    [HandlerFunctions('H67')]
    procedure Document_S0_none_nocap_Del()
    begin
        Initialize();
        State := 'Del';
        Out := One67('S0', '');
        Out += One67('S0', 'OK');
        Out += One67('S0', 'Cancel');
        Assert.AreEqual('has=OK,Cancel,;ret=LookupCancel;rec=A/stored|OK>ret=LookupOK;rec=A/stored|Cancel>ret=LookupCancel;rec=/|', Out, 'Document_S0_none_nocap_Del');
    end;

    [Test]
    [HandlerFunctions('H67')]
    procedure Document_VL_none_nocap_Del()
    begin
        Initialize();
        State := 'Del';
        Out := One67('VL', '');
        Out += One67('VL', 'OK');
        Out += One67('VL', 'Cancel');
        Assert.AreEqual('has=OK,Cancel,;ret=LookupCancel;get=A/stored|OK>ret=LookupOK;get=A/stored|Cancel>ret=LookupCancel;get=/|', Out, 'Document_VL_none_nocap_Del');
    end;

    [Test]
    [HandlerFunctions('H67')]
    procedure Document_SStmt_none_nocap_Del()
    begin
        Initialize();
        State := 'Del';
        Out := One67('SStmt', '');
        Out += One67('SStmt', 'OK');
        Assert.AreEqual('has=OK,;|OK>|', Out, 'Document_SStmt_none_nocap_Del');
    end;

    [Test]
    [HandlerFunctions('H67')]
    procedure Document_SR_none_nocap_ModOut()
    begin
        Initialize();
        State := 'ModOut';
        Out := One67('SR', '');
        Out += One67('SR', 'OK');
        Out += One67('SR', 'Cancel');
        Assert.AreEqual('has=OK,Cancel,;ret=LookupCancel;rec=A/stored|OK>ret=LookupOK;rec=A/stored|Cancel>ret=LookupCancel;rec=/|', Out, 'Document_SR_none_nocap_ModOut');
    end;

    [Test]
    [HandlerFunctions('H67')]
    procedure Document_S0_none_nocap_ModOut()
    begin
        Initialize();
        State := 'ModOut';
        Out := One67('S0', '');
        Out += One67('S0', 'OK');
        Out += One67('S0', 'Cancel');
        Assert.AreEqual('has=OK,Cancel,;ret=LookupCancel;rec=A/stored|OK>ret=LookupOK;rec=A/stored|Cancel>ret=LookupCancel;rec=/|', Out, 'Document_S0_none_nocap_ModOut');
    end;

    [Test]
    [HandlerFunctions('H67')]
    procedure Document_VL_none_nocap_ModOut()
    begin
        Initialize();
        State := 'ModOut';
        Out := One67('VL', '');
        Out += One67('VL', 'OK');
        Out += One67('VL', 'Cancel');
        Assert.AreEqual('has=OK,Cancel,;ret=LookupCancel;get=A/stored|OK>ret=LookupOK;get=A/stored|Cancel>ret=LookupCancel;get=/|', Out, 'Document_VL_none_nocap_ModOut');
    end;

    [Test]
    [HandlerFunctions('H68')]
    procedure Document_SR_none_nocap_FindF()
    begin
        Initialize();
        State := 'FindF';
        Out := One68('SR', '');
        Out += One68('SR', 'OK');
        Out += One68('SR', 'Cancel');
        Assert.AreEqual('has=OK,Cancel,;ret=LookupCancel;rec=/|OK>ret=LookupOK;rec=/|Cancel>ret=LookupCancel;rec=/|', Out, 'Document_SR_none_nocap_FindF');
    end;

    [Test]
    [HandlerFunctions('H68')]
    procedure Document_S0_none_nocap_FindF()
    begin
        Initialize();
        State := 'FindF';
        Out := One68('S0', '');
        Out += One68('S0', 'OK');
        Out += One68('S0', 'Cancel');
        Assert.AreEqual('has=OK,Cancel,;ret=LookupCancel;rec=/|OK>ret=LookupOK;rec=/|Cancel>ret=LookupCancel;rec=/|', Out, 'Document_S0_none_nocap_FindF');
    end;

    [Test]
    [HandlerFunctions('H68')]
    procedure Document_VL_none_nocap_FindF()
    begin
        Initialize();
        State := 'FindF';
        Out := One68('VL', '');
        Out += One68('VL', 'OK');
        Out += One68('VL', 'Cancel');
        Assert.AreEqual('has=OK,Cancel,;ret=LookupCancel;get=/|OK>ret=LookupOK;get=/|Cancel>ret=LookupCancel;get=/|', Out, 'Document_VL_none_nocap_FindF');
    end;

    [Test]
    [HandlerFunctions('H69')]
    procedure Document_TR_none_noedit_Empty()
    begin
        Initialize();
        State := 'Empty';
        Out := One69('TR', '');
        Out += One69('TR', 'Cancel');
        Assert.AreEqual('has=Cancel,;field=|Cancel>field=|', Out, 'Document_TR_none_noedit_Empty');
    end;

    [Test]
    [HandlerFunctions('H69')]
    procedure Document_V_none_noedit_Empty()
    begin
        Initialize();
        State := 'Empty';
        Out := One69('V', '');
        Out += One69('V', 'OK');
        Assert.AreEqual('has=OK,;ret=OK;get=/|OK>ret=OK;get=/|', Out, 'Document_V_none_noedit_Empty');
    end;

    [Test]
    [HandlerFunctions('H69')]
    procedure Document_S0_none_noedit_NewE()
    begin
        Initialize();
        State := 'NewE';
        Out := One69('S0', '');
        Out += One69('S0', 'OK');
        Out += One69('S0', 'Cancel');
        Assert.AreEqual('new=ok;has=OK,Cancel,;ret=LookupCancel;rec=/|OK>new=ok;ret=LookupOK;rec=/|Cancel>new=ok;ret=LookupCancel;rec=/|', Out, 'Document_S0_none_noedit_NewE');
    end;

    [Test]
    [HandlerFunctions('H69')]
    procedure Document_SStmt_none_noedit_NewE()
    begin
        Initialize();
        State := 'NewE';
        Out := One69('SStmt', '');
        Out += One69('SStmt', 'OK');
        Assert.AreEqual('new=ok;has=OK,;|OK>new=ok;|', Out, 'Document_SStmt_none_noedit_NewE');
    end;

    [Test]
    [HandlerFunctions('H69')]
    procedure Document_SR_none_noedit_Del()
    begin
        Initialize();
        State := 'Del';
        Out := One69('SR', '');
        Out += One69('SR', 'OK');
        Out += One69('SR', 'Cancel');
        Assert.AreEqual('has=OK,Cancel,;ret=LookupCancel;rec=A/stored|OK>ret=LookupOK;rec=A/stored|Cancel>ret=LookupCancel;rec=/|', Out, 'Document_SR_none_noedit_Del');
    end;

    [Test]
    [HandlerFunctions('H69')]
    procedure Document_S0_none_noedit_Del()
    begin
        Initialize();
        State := 'Del';
        Out := One69('S0', '');
        Out += One69('S0', 'OK');
        Out += One69('S0', 'Cancel');
        Assert.AreEqual('has=OK,Cancel,;ret=LookupCancel;rec=A/stored|OK>ret=LookupOK;rec=A/stored|Cancel>ret=LookupCancel;rec=/|', Out, 'Document_S0_none_noedit_Del');
    end;

    [Test]
    [HandlerFunctions('H69')]
    procedure Document_VL_none_noedit_Del()
    begin
        Initialize();
        State := 'Del';
        Out := One69('VL', '');
        Out += One69('VL', 'OK');
        Out += One69('VL', 'Cancel');
        Assert.AreEqual('has=OK,Cancel,;ret=LookupCancel;get=A/stored|OK>ret=LookupOK;get=A/stored|Cancel>ret=LookupCancel;get=/|', Out, 'Document_VL_none_noedit_Del');
    end;

    [Test]
    [HandlerFunctions('H69')]
    procedure Document_SR_none_noedit_ModOut()
    begin
        Initialize();
        State := 'ModOut';
        Out := One69('SR', '');
        Out += One69('SR', 'OK');
        Out += One69('SR', 'Cancel');
        Assert.AreEqual('has=OK,Cancel,;ret=LookupCancel;rec=A/stored|OK>ret=LookupOK;rec=A/stored|Cancel>ret=LookupCancel;rec=A/stored|', Out, 'Document_SR_none_noedit_ModOut');
    end;

    [Test]
    [HandlerFunctions('H69')]
    procedure Document_S0_none_noedit_ModOut()
    begin
        Initialize();
        State := 'ModOut';
        Out := One69('S0', '');
        Out += One69('S0', 'OK');
        Out += One69('S0', 'Cancel');
        Assert.AreEqual('has=OK,Cancel,;ret=LookupCancel;rec=A/stored|OK>ret=LookupOK;rec=A/stored|Cancel>ret=LookupCancel;rec=A/stored|', Out, 'Document_S0_none_noedit_ModOut');
    end;

    [Test]
    [HandlerFunctions('H69')]
    procedure Document_VL_none_noedit_ModOut()
    begin
        Initialize();
        State := 'ModOut';
        Out := One69('VL', '');
        Out += One69('VL', 'OK');
        Out += One69('VL', 'Cancel');
        Assert.AreEqual('has=OK,Cancel,;ret=LookupCancel;get=A/stored|OK>ret=LookupOK;get=A/stored|Cancel>ret=LookupCancel;get=/|', Out, 'Document_VL_none_noedit_ModOut');
    end;

    local procedure One67(Form: Text; DoAct: Text) Result: Text
    var
        Row: Record "BA T67";
        Got2: Record "BA T67";
        Pg: Page "BA P67";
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
                    Ret := Page.RunModal(Page::"BA P67");
                    Got += 'ret=' + Format(Ret);
                end;
            'SR':
                begin
                    Ret := Page.RunModal(Page::"BA P67", Row);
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
                    Page.RunModal(Page::"BA P67");
                end;
            'SRStmt':
                begin
                    Page.RunModal(Page::"BA P67", Row);
                    Got += 'rec=' + Row."Code" + '/' + Row.Name;
                end;
        end;
        Result += Got + '|';
    end;

    [ModalPageHandler]
    procedure H67(var P: TestPage "BA P67")
    var
        I: Integer;
        E: Boolean;
        V: Boolean;
    begin
        ChangeRow(Database::"BA T67");
        if State in ['NewE', 'NewR'] then
            if TryNew67(P) then
                Got += 'new=ok;'
            else
                Got += 'new=!' + GetLastErrorCode() + ';';
        if Act = '' then begin
            Got += 'has=';
            for I := 1 to 4 do
                if TryRead67(P, I, E, V) then
                    AddFound(I, E, V)
                else
                    AddMissing(I);
            Got += ';';
        end else
            if not TryInvoke67(P, Act) then
                Got += 'invoke=!' + GetLastErrorCode() + ';';
    end;

    [TryFunction]
    local procedure TryNew67(var P: TestPage "BA P67")
    begin
        P.New();
    end;

    [TryFunction]
    local procedure TryRead67(var P: TestPage "BA P67"; I: Integer; var E: Boolean; var V: Boolean)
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
    local procedure TryInvoke67(var P: TestPage "BA P67"; Which: Text)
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

    local procedure One68(Form: Text; DoAct: Text) Result: Text
    var
        Row: Record "BA T68";
        Got2: Record "BA T68";
        Pg: Page "BA P68";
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
                    Ret := Page.RunModal(Page::"BA P68", Row);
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
    procedure H68(var P: TestPage "BA P68")
    var
        I: Integer;
        E: Boolean;
        V: Boolean;
    begin
        if Act = '' then begin
            Got += 'has=';
            for I := 1 to 4 do
                if TryRead68(P, I, E, V) then
                    AddFound(I, E, V)
                else
                    AddMissing(I);
            Got += ';';
        end else
            if not TryInvoke68(P, Act) then
                Got += 'invoke=!' + GetLastErrorCode() + ';';
    end;

    [TryFunction]
    local procedure TryRead68(var P: TestPage "BA P68"; I: Integer; var E: Boolean; var V: Boolean)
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
    local procedure TryInvoke68(var P: TestPage "BA P68"; Which: Text)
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

    local procedure One69(Form: Text; DoAct: Text) Result: Text
    var
        Row: Record "BA T69";
        Got2: Record "BA T69";
        Pg: Page "BA P69";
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
                    Ret := Page.RunModal(Page::"BA P69", Row);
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
                    HostPage.R69.Lookup();
                    Got += 'field=' + HostPage.R69.Value();
                    HostPage.Close();
                end;
            'SStmt':
                begin
                    Page.RunModal(Page::"BA P69");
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
    procedure H69(var P: TestPage "BA P69")
    var
        I: Integer;
        E: Boolean;
        V: Boolean;
    begin
        ChangeRow(Database::"BA T69");
        if State in ['NewE', 'NewR'] then
            if TryNew69(P) then
                Got += 'new=ok;'
            else
                Got += 'new=!' + GetLastErrorCode() + ';';
        if Act = '' then begin
            Got += 'has=';
            for I := 1 to 4 do
                if TryRead69(P, I, E, V) then
                    AddFound(I, E, V)
                else
                    AddMissing(I);
            Got += ';';
        end else
            if not TryInvoke69(P, Act) then
                Got += 'invoke=!' + GetLastErrorCode() + ';';
    end;

    [TryFunction]
    local procedure TryNew69(var P: TestPage "BA P69")
    begin
        P.New();
    end;

    [TryFunction]
    local procedure TryRead69(var P: TestPage "BA P69"; I: Integer; var E: Boolean; var V: Boolean)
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
    local procedure TryInvoke69(var P: TestPage "BA P69"; Which: Text)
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
