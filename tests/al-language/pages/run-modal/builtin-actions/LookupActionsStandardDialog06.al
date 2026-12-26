// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testaction/testaction-enabled-method
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/page/page-runmodal--method
// Scope: in-scope (Cloud). TestPage in a ModalPageHandler.
// Fixtures used: own tables, pages and test codeunit of this file, the shared row table and host page of
//   LookupActionsCommon.al, Library Assert.
// Probe (values observed on BC 28.5; not observed on BC 27 or 29). Area: which of the built-in OK, Cancel, Yes and No
//   actions a modal page with PageType StandardDialog has, what Invoke() of each returns, and what the caller's record holds.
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

table 76362 "BA T212"
{
    DataClassification = SystemMetadata;
    LookupPageId = "BA P212";
    fields
    {
        field(1; "Code"; Code[10]) { }
        field(2; Name; Text[30]) { }
        field(3; Grp; Code[10]) { }
    }
    keys { key(PK; "Code") { Clustered = true; } }
}

page 76460 "BA P212"
{
    PageType = StandardDialog;
    SourceTable = "BA T212";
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

table 76363 "BA T213"
{
    DataClassification = SystemMetadata;
    LookupPageId = "BA P213";
    fields
    {
        field(1; "Code"; Code[10]) { }
        field(2; Name; Text[30]) { }
        field(3; Grp; Code[10]) { }
    }
    keys { key(PK; "Code") { Clustered = true; } }
}

page 76461 "BA P213"
{
    PageType = StandardDialog;
    SourceTable = "BA T213";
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

page 76462 "BA P214"
{
    PageType = StandardDialog;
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

page 76463 "BA P215"
{
    PageType = StandardDialog;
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

codeunit 76509 "BA StandardDialog Actions 6"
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
    [HandlerFunctions('H212')]
    procedure StandardDialog_VL_none_invis_Empty()
    begin
        Initialize();
        State := 'Empty';
        Out := One212('VL', '');
        Out += One212('VL', 'OK');
        Out += One212('VL', 'Cancel');
        Assert.AreEqual('has=OK,Cancel,;ret=LookupCancel;get=/|OK>ret=LookupOK;get=/|Cancel>ret=LookupCancel;get=/|', Out, 'StandardDialog_VL_none_invis_Empty');
    end;

    [Test]
    [HandlerFunctions('H212')]
    procedure StandardDialog_SRStmt_none_invis_Empty()
    begin
        Initialize();
        State := 'Empty';
        Out := One212('SRStmt', '');
        Out += One212('SRStmt', 'OK');
        Out += One212('SRStmt', 'Cancel');
        Assert.AreEqual('has=OK,Cancel,;rec=PRE/caller|OK>rec=PRE/caller|Cancel>rec=PRE/caller|', Out, 'StandardDialog_SRStmt_none_invis_Empty');
    end;

    [Test]
    procedure StandardDialog_TR_none_invis_NewE()
    begin
        Initialize();
        State := 'NewE';
        asserterror One212('TR', '');
        Assert.ExpectedError('Server page is already open.');
    end;

    [Test]
    [HandlerFunctions('H212')]
    procedure StandardDialog_SStmt_none_invis_NewE()
    begin
        Initialize();
        State := 'NewE';
        Out := One212('SStmt', '');
        Out += One212('SStmt', 'OK');
        Out += One212('SStmt', 'Cancel');
        Assert.AreEqual('new=ok;has=OK,Cancel,;|OK>new=ok;|Cancel>new=ok;|', Out, 'StandardDialog_SStmt_none_invis_NewE');
    end;

    [Test]
    procedure StandardDialog_TR_none_invis_NewR()
    begin
        Initialize();
        State := 'NewR';
        asserterror One212('TR', '');
        Assert.ExpectedError('Server page is already open.');
    end;

    [Test]
    [HandlerFunctions('H212')]
    procedure StandardDialog_SR_none_invis_Del()
    begin
        Initialize();
        State := 'Del';
        Out := One212('SR', '');
        Out += One212('SR', 'OK');
        Out += One212('SR', 'Cancel');
        Assert.AreEqual('has=OK,Cancel,;ret=LookupCancel;rec=A/stored|OK>ret=LookupOK;rec=A/stored|Cancel>ret=LookupCancel;rec=/|', Out, 'StandardDialog_SR_none_invis_Del');
    end;

    [Test]
    [HandlerFunctions('H212')]
    procedure StandardDialog_S0_none_invis_Del()
    begin
        Initialize();
        State := 'Del';
        Out := One212('S0', '');
        Out += One212('S0', 'OK');
        Out += One212('S0', 'Cancel');
        Assert.AreEqual('has=OK,Cancel,;ret=LookupCancel;rec=A/stored|OK>ret=LookupOK;rec=A/stored|Cancel>ret=LookupCancel;rec=/|', Out, 'StandardDialog_S0_none_invis_Del');
    end;

    [Test]
    [HandlerFunctions('H212')]
    procedure StandardDialog_VL_none_invis_Del()
    begin
        Initialize();
        State := 'Del';
        Out := One212('VL', '');
        Out += One212('VL', 'OK');
        Out += One212('VL', 'Cancel');
        Assert.AreEqual('has=OK,Cancel,;ret=LookupCancel;get=A/stored|OK>ret=LookupOK;get=A/stored|Cancel>ret=LookupCancel;get=/|', Out, 'StandardDialog_VL_none_invis_Del');
    end;

    [Test]
    [HandlerFunctions('H212')]
    procedure StandardDialog_SR_none_invis_ModOut()
    begin
        Initialize();
        State := 'ModOut';
        Out := One212('SR', '');
        Out += One212('SR', 'OK');
        Out += One212('SR', 'Cancel');
        Assert.AreEqual('has=OK,Cancel,;ret=LookupCancel;rec=A/stored|OK>ret=LookupOK;rec=A/stored|Cancel>ret=LookupCancel;rec=/|', Out, 'StandardDialog_SR_none_invis_ModOut');
    end;

    [Test]
    [HandlerFunctions('H212')]
    procedure StandardDialog_S0_none_invis_ModOut()
    begin
        Initialize();
        State := 'ModOut';
        Out := One212('S0', '');
        Out += One212('S0', 'OK');
        Out += One212('S0', 'Cancel');
        Assert.AreEqual('has=OK,Cancel,;ret=LookupCancel;rec=A/stored|OK>ret=LookupOK;rec=A/stored|Cancel>ret=LookupCancel;rec=/|', Out, 'StandardDialog_S0_none_invis_ModOut');
    end;

    [Test]
    [HandlerFunctions('H212')]
    procedure StandardDialog_VL_none_invis_ModOut()
    begin
        Initialize();
        State := 'ModOut';
        Out := One212('VL', '');
        Out += One212('VL', 'OK');
        Out += One212('VL', 'Cancel');
        Assert.AreEqual('has=OK,Cancel,;ret=LookupCancel;get=A/stored|OK>ret=LookupOK;get=A/stored|Cancel>ret=LookupCancel;get=/|', Out, 'StandardDialog_VL_none_invis_ModOut');
    end;

    [Test]
    [HandlerFunctions('H213')]
    procedure StandardDialog_SR_none_invis_FindF()
    begin
        Initialize();
        State := 'FindF';
        Out := One213('SR', '');
        Out += One213('SR', 'OK');
        Out += One213('SR', 'Cancel');
        Assert.AreEqual('has=OK,Cancel,;ret=LookupCancel;rec=/|OK>ret=LookupOK;rec=/|Cancel>ret=LookupCancel;rec=/|', Out, 'StandardDialog_SR_none_invis_FindF');
    end;

    [Test]
    [HandlerFunctions('H213')]
    procedure StandardDialog_S0_none_invis_FindF()
    begin
        Initialize();
        State := 'FindF';
        Out := One213('S0', '');
        Out += One213('S0', 'OK');
        Out += One213('S0', 'Cancel');
        Assert.AreEqual('has=OK,Cancel,;ret=LookupCancel;rec=/|OK>ret=LookupOK;rec=/|Cancel>ret=LookupCancel;rec=/|', Out, 'StandardDialog_S0_none_invis_FindF');
    end;

    [Test]
    [HandlerFunctions('H213')]
    procedure StandardDialog_VL_none_invis_FindF()
    begin
        Initialize();
        State := 'FindF';
        Out := One213('VL', '');
        Out += One213('VL', 'OK');
        Out += One213('VL', 'Cancel');
        Assert.AreEqual('has=OK,Cancel,;ret=LookupCancel;get=/|OK>ret=LookupOK;get=/|Cancel>ret=LookupCancel;get=/|', Out, 'StandardDialog_VL_none_invis_FindF');
    end;

    [Test]
    [HandlerFunctions('H214')]
    procedure StandardDialog_SStmt_true_invis_FindF()
    begin
        Initialize();
        State := 'FindF';
        Out := One214('SStmt', '');
        Out += One214('SStmt', 'OK');
        Out += One214('SStmt', 'Cancel');
        Assert.AreEqual('has=OK,Cancel,;|OK>|Cancel>|', Out, 'StandardDialog_SStmt_true_invis_FindF');
    end;

    [Test]
    [HandlerFunctions('H215')]
    procedure StandardDialog_SR_false_part_FindF()
    begin
        Initialize();
        State := 'FindF';
        Out := One215('SR', '');
        Out += One215('SR', 'Cancel');
        Assert.AreEqual('has=Cancel,;ret=LookupCancel;rec=/|Cancel>ret=LookupCancel;rec=/|', Out, 'StandardDialog_SR_false_part_FindF');
    end;

    local procedure One212(Form: Text; DoAct: Text) Result: Text
    var
        Row: Record "BA T212";
        Got2: Record "BA T212";
        Pg: Page "BA P212";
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
                    Ret := Page.RunModal(Page::"BA P212", Row);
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
                    HostPage.R212.Lookup();
                    Got += 'field=' + HostPage.R212.Value();
                    HostPage.Close();
                end;
            'SStmt':
                begin
                    Page.RunModal(Page::"BA P212");
                end;
            'SRStmt':
                begin
                    Page.RunModal(Page::"BA P212", Row);
                    Got += 'rec=' + Row."Code" + '/' + Row.Name;
                end;
        end;
        Result += Got + '|';
    end;

    [ModalPageHandler]
    procedure H212(var P: TestPage "BA P212")
    var
        I: Integer;
        E: Boolean;
        V: Boolean;
    begin
        ChangeRow(Database::"BA T212");
        if State in ['NewE', 'NewR'] then
            if TryNew212(P) then
                Got += 'new=ok;'
            else
                Got += 'new=!' + GetLastErrorCode() + ';';
        if Act = '' then begin
            Got += 'has=';
            for I := 1 to 4 do
                if TryRead212(P, I, E, V) then
                    AddFound(I, E, V)
                else
                    AddMissing(I);
            Got += ';';
        end else
            if not TryInvoke212(P, Act) then
                Got += 'invoke=!' + GetLastErrorCode() + ';';
    end;

    [TryFunction]
    local procedure TryNew212(var P: TestPage "BA P212")
    begin
        P.New();
    end;

    [TryFunction]
    local procedure TryRead212(var P: TestPage "BA P212"; I: Integer; var E: Boolean; var V: Boolean)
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
    local procedure TryInvoke212(var P: TestPage "BA P212"; Which: Text)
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

    local procedure One213(Form: Text; DoAct: Text) Result: Text
    var
        Row: Record "BA T213";
        Got2: Record "BA T213";
        Pg: Page "BA P213";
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
                    Ret := Page.RunModal(Page::"BA P213", Row);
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
    procedure H213(var P: TestPage "BA P213")
    var
        I: Integer;
        E: Boolean;
        V: Boolean;
    begin
        if Act = '' then begin
            Got += 'has=';
            for I := 1 to 4 do
                if TryRead213(P, I, E, V) then
                    AddFound(I, E, V)
                else
                    AddMissing(I);
            Got += ';';
        end else
            if not TryInvoke213(P, Act) then
                Got += 'invoke=!' + GetLastErrorCode() + ';';
    end;

    [TryFunction]
    local procedure TryRead213(var P: TestPage "BA P213"; I: Integer; var E: Boolean; var V: Boolean)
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
    local procedure TryInvoke213(var P: TestPage "BA P213"; Which: Text)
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

    local procedure One214(Form: Text; DoAct: Text) Result: Text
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
        Page.RunModal(Page::"BA P214");
        Result += Got + '|';
    end;

    [ModalPageHandler]
    procedure H214(var P: TestPage "BA P214")
    var
        I: Integer;
        E: Boolean;
        V: Boolean;
    begin
        if Act = '' then begin
            Got += 'has=';
            for I := 1 to 4 do
                if TryRead214(P, I, E, V) then
                    AddFound(I, E, V)
                else
                    AddMissing(I);
            Got += ';';
        end else
            if not TryInvoke214(P, Act) then
                Got += 'invoke=!' + GetLastErrorCode() + ';';
    end;

    [TryFunction]
    local procedure TryRead214(var P: TestPage "BA P214"; I: Integer; var E: Boolean; var V: Boolean)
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
    local procedure TryInvoke214(var P: TestPage "BA P214"; Which: Text)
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

    local procedure One215(Form: Text; DoAct: Text) Result: Text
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
        Ret := Page.RunModal(Page::"BA P215", Row);
        Got += 'ret=' + Format(Ret) + ';rec=' + Row."Code" + '/' + Row.Name;
        Result += Got + '|';
    end;

    [ModalPageHandler]
    procedure H215(var P: TestPage "BA P215")
    var
        I: Integer;
        E: Boolean;
        V: Boolean;
    begin
        if Act = '' then begin
            Got += 'has=';
            for I := 1 to 4 do
                if TryRead215(P, I, E, V) then
                    AddFound(I, E, V)
                else
                    AddMissing(I);
            Got += ';';
        end else
            if not TryInvoke215(P, Act) then
                Got += 'invoke=!' + GetLastErrorCode() + ';';
    end;

    [TryFunction]
    local procedure TryRead215(var P: TestPage "BA P215"; I: Integer; var E: Boolean; var V: Boolean)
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
    local procedure TryInvoke215(var P: TestPage "BA P215"; Which: Text)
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
