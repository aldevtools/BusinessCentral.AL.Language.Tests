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

table 76351 "BA T196"
{
    DataClassification = SystemMetadata;
    LookupPageId = "BA P196";
    fields
    {
        field(1; "Code"; Code[10]) { }
        field(2; Name; Text[30]) { }
        field(3; Grp; Code[10]) { }
    }
    keys { key(PK; "Code") { Clustered = true; } }
}

page 76444 "BA P196"
{
    PageType = StandardDialog;
    SourceTable = "BA T196";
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

table 76352 "BA T197"
{
    DataClassification = SystemMetadata;
    LookupPageId = "BA P197";
    fields
    {
        field(1; "Code"; Code[10]) { }
        field(2; Name; Text[30]) { }
        field(3; Grp; Code[10]) { }
    }
    keys { key(PK; "Code") { Clustered = true; } }
}

page 76445 "BA P197"
{
    PageType = StandardDialog;
    SourceTable = "BA T197";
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

page 76446 "BA P198"
{
    PageType = StandardDialog;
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

table 76353 "BA T199"
{
    DataClassification = SystemMetadata;
    LookupPageId = "BA P199";
    fields
    {
        field(1; "Code"; Code[10]) { }
        field(2; Name; Text[30]) { }
        field(3; Grp; Code[10]) { }
    }
    keys { key(PK; "Code") { Clustered = true; } }
}

page 76447 "BA P199"
{
    PageType = StandardDialog;
    SourceTable = "BA T199";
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

codeunit 76505 "BA StandardDialog Actions 2"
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
    [HandlerFunctions('H196')]
    procedure StandardDialog_V_none_plain_Row()
    begin
        Initialize();
        State := 'Row';
        Out := One196('V', '');
        Out += One196('V', 'OK');
        Out += One196('V', 'Cancel');
        Assert.AreEqual('has=OK,Cancel,;ret=Cancel;get=A/stored|OK>ret=OK;get=A/stored|Cancel>ret=Cancel;get=A/stored|', Out, 'StandardDialog_V_none_plain_Row');
    end;

    [Test]
    [HandlerFunctions('H196')]
    procedure StandardDialog_S0_none_plain_Empty()
    begin
        Initialize();
        State := 'Empty';
        Out := One196('S0', '');
        Out += One196('S0', 'OK');
        Out += One196('S0', 'Cancel');
        Assert.AreEqual('has=OK,Cancel,;ret=LookupCancel;rec=/|OK>ret=LookupOK;rec=/|Cancel>ret=LookupCancel;rec=/|', Out, 'StandardDialog_S0_none_plain_Empty');
    end;

    [Test]
    [HandlerFunctions('H196')]
    procedure StandardDialog_V_none_plain_Empty()
    begin
        Initialize();
        State := 'Empty';
        Out := One196('V', '');
        Out += One196('V', 'OK');
        Out += One196('V', 'Cancel');
        Assert.AreEqual('has=OK,Cancel,;ret=Cancel;get=/|OK>ret=OK;get=/|Cancel>ret=Cancel;get=/|', Out, 'StandardDialog_V_none_plain_Empty');
    end;

    [Test]
    [HandlerFunctions('H196')]
    procedure StandardDialog_S0_none_plain_NewE()
    begin
        Initialize();
        State := 'NewE';
        Out := One196('S0', '');
        Out += One196('S0', 'OK');
        Out += One196('S0', 'Cancel');
        Assert.AreEqual('new=ok;has=OK,Cancel,;ret=LookupCancel;rec=/|OK>new=ok;ret=LookupOK;rec=/|Cancel>new=ok;ret=LookupCancel;rec=/|', Out, 'StandardDialog_S0_none_plain_NewE');
    end;

    [Test]
    [HandlerFunctions('H196')]
    procedure StandardDialog_SStmt_none_plain_NewE()
    begin
        Initialize();
        State := 'NewE';
        Out := One196('SStmt', '');
        Out += One196('SStmt', 'OK');
        Out += One196('SStmt', 'Cancel');
        Assert.AreEqual('new=ok;has=OK,Cancel,;|OK>new=ok;|Cancel>new=ok;|', Out, 'StandardDialog_SStmt_none_plain_NewE');
    end;

    [Test]
    [HandlerFunctions('H196')]
    procedure StandardDialog_SR_none_plain_Del()
    begin
        Initialize();
        State := 'Del';
        Out := One196('SR', '');
        Out += One196('SR', 'OK');
        Out += One196('SR', 'Cancel');
        Assert.AreEqual('has=OK,Cancel,;ret=LookupCancel;rec=A/stored|OK>ret=LookupOK;rec=A/stored|Cancel>ret=LookupCancel;rec=/|', Out, 'StandardDialog_SR_none_plain_Del');
    end;

    [Test]
    [HandlerFunctions('H196')]
    procedure StandardDialog_S0_none_plain_Del()
    begin
        Initialize();
        State := 'Del';
        Out := One196('S0', '');
        Out += One196('S0', 'OK');
        Out += One196('S0', 'Cancel');
        Assert.AreEqual('has=OK,Cancel,;ret=LookupCancel;rec=A/stored|OK>ret=LookupOK;rec=A/stored|Cancel>ret=LookupCancel;rec=/|', Out, 'StandardDialog_S0_none_plain_Del');
    end;

    [Test]
    [HandlerFunctions('H196')]
    procedure StandardDialog_VL_none_plain_Del()
    begin
        Initialize();
        State := 'Del';
        Out := One196('VL', '');
        Out += One196('VL', 'OK');
        Out += One196('VL', 'Cancel');
        Assert.AreEqual('has=OK,Cancel,;ret=LookupCancel;get=A/stored|OK>ret=LookupOK;get=A/stored|Cancel>ret=LookupCancel;get=/|', Out, 'StandardDialog_VL_none_plain_Del');
    end;

    [Test]
    [HandlerFunctions('H196')]
    procedure StandardDialog_SR_none_plain_ModOut()
    begin
        Initialize();
        State := 'ModOut';
        Out := One196('SR', '');
        Out += One196('SR', 'OK');
        Out += One196('SR', 'Cancel');
        Assert.AreEqual('has=OK,Cancel,;ret=LookupCancel;rec=A/stored|OK>ret=LookupOK;rec=A/stored|Cancel>ret=LookupCancel;rec=/|', Out, 'StandardDialog_SR_none_plain_ModOut');
    end;

    [Test]
    [HandlerFunctions('H196')]
    procedure StandardDialog_S0_none_plain_ModOut()
    begin
        Initialize();
        State := 'ModOut';
        Out := One196('S0', '');
        Out += One196('S0', 'OK');
        Out += One196('S0', 'Cancel');
        Assert.AreEqual('has=OK,Cancel,;ret=LookupCancel;rec=A/stored|OK>ret=LookupOK;rec=A/stored|Cancel>ret=LookupCancel;rec=/|', Out, 'StandardDialog_S0_none_plain_ModOut');
    end;

    [Test]
    [HandlerFunctions('H196')]
    procedure StandardDialog_VL_none_plain_ModOut()
    begin
        Initialize();
        State := 'ModOut';
        Out := One196('VL', '');
        Out += One196('VL', 'OK');
        Out += One196('VL', 'Cancel');
        Assert.AreEqual('has=OK,Cancel,;ret=LookupCancel;get=A/stored|OK>ret=LookupOK;get=A/stored|Cancel>ret=LookupCancel;get=/|', Out, 'StandardDialog_VL_none_plain_ModOut');
    end;

    [Test]
    [HandlerFunctions('H197')]
    procedure StandardDialog_SR_none_plain_FindF()
    begin
        Initialize();
        State := 'FindF';
        Out := One197('SR', '');
        Out += One197('SR', 'OK');
        Out += One197('SR', 'Cancel');
        Assert.AreEqual('has=OK,Cancel,;ret=LookupCancel;rec=/|OK>ret=LookupOK;rec=/|Cancel>ret=LookupCancel;rec=/|', Out, 'StandardDialog_SR_none_plain_FindF');
    end;

    [Test]
    [HandlerFunctions('H197')]
    procedure StandardDialog_S0_none_plain_FindF()
    begin
        Initialize();
        State := 'FindF';
        Out := One197('S0', '');
        Out += One197('S0', 'OK');
        Out += One197('S0', 'Cancel');
        Assert.AreEqual('has=OK,Cancel,;ret=LookupCancel;rec=/|OK>ret=LookupOK;rec=/|Cancel>ret=LookupCancel;rec=/|', Out, 'StandardDialog_S0_none_plain_FindF');
    end;

    [Test]
    [HandlerFunctions('H197')]
    procedure StandardDialog_VL_none_plain_FindF()
    begin
        Initialize();
        State := 'FindF';
        Out := One197('VL', '');
        Out += One197('VL', 'OK');
        Out += One197('VL', 'Cancel');
        Assert.AreEqual('has=OK,Cancel,;ret=LookupCancel;get=/|OK>ret=LookupOK;get=/|Cancel>ret=LookupCancel;get=/|', Out, 'StandardDialog_VL_none_plain_FindF');
    end;

    [Test]
    [HandlerFunctions('H198')]
    procedure StandardDialog_SRStmt_true_plain_ModOut()
    begin
        Initialize();
        State := 'ModOut';
        Out := One198('SRStmt', '');
        Out += One198('SRStmt', 'OK');
        Out += One198('SRStmt', 'Cancel');
        Assert.AreEqual('has=OK,Cancel,;rec=A/caller|OK>rec=A/caller|Cancel>rec=A/caller|', Out, 'StandardDialog_SRStmt_true_plain_ModOut');
    end;

    [Test]
    procedure StandardDialog_TR_false_group_ModOut()
    begin
        Initialize();
        State := 'ModOut';
        asserterror One199('TR', '');
        Assert.ExpectedError('Server page is already open.');
    end;

    local procedure One196(Form: Text; DoAct: Text) Result: Text
    var
        Row: Record "BA T196";
        Got2: Record "BA T196";
        Pg: Page "BA P196";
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
                    Ret := Page.RunModal(Page::"BA P196", Row);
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
                    Page.RunModal(Page::"BA P196");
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
    procedure H196(var P: TestPage "BA P196")
    var
        I: Integer;
        E: Boolean;
        V: Boolean;
    begin
        ChangeRow(Database::"BA T196");
        if State in ['NewE', 'NewR'] then
            if TryNew196(P) then
                Got += 'new=ok;'
            else
                Got += 'new=!' + GetLastErrorCode() + ';';
        if Act = '' then begin
            Got += 'has=';
            for I := 1 to 4 do
                if TryRead196(P, I, E, V) then
                    AddFound(I, E, V)
                else
                    AddMissing(I);
            Got += ';';
        end else
            if not TryInvoke196(P, Act) then
                Got += 'invoke=!' + GetLastErrorCode() + ';';
    end;

    [TryFunction]
    local procedure TryNew196(var P: TestPage "BA P196")
    begin
        P.New();
    end;

    [TryFunction]
    local procedure TryRead196(var P: TestPage "BA P196"; I: Integer; var E: Boolean; var V: Boolean)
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
    local procedure TryInvoke196(var P: TestPage "BA P196"; Which: Text)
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

    local procedure One197(Form: Text; DoAct: Text) Result: Text
    var
        Row: Record "BA T197";
        Got2: Record "BA T197";
        Pg: Page "BA P197";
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
                    Ret := Page.RunModal(Page::"BA P197", Row);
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
    procedure H197(var P: TestPage "BA P197")
    var
        I: Integer;
        E: Boolean;
        V: Boolean;
    begin
        if Act = '' then begin
            Got += 'has=';
            for I := 1 to 4 do
                if TryRead197(P, I, E, V) then
                    AddFound(I, E, V)
                else
                    AddMissing(I);
            Got += ';';
        end else
            if not TryInvoke197(P, Act) then
                Got += 'invoke=!' + GetLastErrorCode() + ';';
    end;

    [TryFunction]
    local procedure TryRead197(var P: TestPage "BA P197"; I: Integer; var E: Boolean; var V: Boolean)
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
    local procedure TryInvoke197(var P: TestPage "BA P197"; Which: Text)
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

    local procedure One198(Form: Text; DoAct: Text) Result: Text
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
        Page.RunModal(Page::"BA P198", Row);
        Got += 'rec=' + Row."Code" + '/' + Row.Name;
        Result += Got + '|';
    end;

    [ModalPageHandler]
    procedure H198(var P: TestPage "BA P198")
    var
        I: Integer;
        E: Boolean;
        V: Boolean;
    begin
        ChangeRow(Database::"BA Row");
        if Act = '' then begin
            Got += 'has=';
            for I := 1 to 4 do
                if TryRead198(P, I, E, V) then
                    AddFound(I, E, V)
                else
                    AddMissing(I);
            Got += ';';
        end else
            if not TryInvoke198(P, Act) then
                Got += 'invoke=!' + GetLastErrorCode() + ';';
    end;

    [TryFunction]
    local procedure TryRead198(var P: TestPage "BA P198"; I: Integer; var E: Boolean; var V: Boolean)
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
    local procedure TryInvoke198(var P: TestPage "BA P198"; Which: Text)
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

    local procedure One199(Form: Text; DoAct: Text) Result: Text
    var
        Row: Record "BA T199";
        Host: Record "BA Host";
        HostPage: TestPage "BA Host Page";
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
        Host.DeleteAll();
        Host.Insert();
        Commit();
        HostPage.OpenEdit();
        HostPage.R199.Lookup();
        Got += 'field=' + HostPage.R199.Value();
        HostPage.Close();
        Result += Got + '|';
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
