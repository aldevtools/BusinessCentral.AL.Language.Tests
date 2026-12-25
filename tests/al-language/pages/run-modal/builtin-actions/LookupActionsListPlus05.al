// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testaction/testaction-enabled-method
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/page/page-runmodal--method
// Scope: in-scope (Cloud). TestPage in a ModalPageHandler.
// Fixtures used: own tables, pages and test codeunit of this file, the shared row table and host page of
//   LookupActionsCommon.al, Library Assert.
// Probe (values observed on BC 28.5; not observed on BC 27 or 29). Area: which of the built-in OK, Cancel, Yes and No
//   actions a modal page with PageType ListPlus has, what Invoke() of each returns, and what the caller's record holds.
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

table 76264 "BA T96"
{
    DataClassification = SystemMetadata;
    LookupPageId = "BA P96";
    fields
    {
        field(1; "Code"; Code[10]) { }
        field(2; Name; Text[30]) { }
        field(3; Grp; Code[10]) { }
    }
    keys { key(PK; "Code") { Clustered = true; } }
}

page 76317 "BA P96"
{
    PageType = ListPlus;
    SourceTable = "BA T96";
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

table 76265 "BA T97"
{
    DataClassification = SystemMetadata;
    LookupPageId = "BA P97";
    fields
    {
        field(1; "Code"; Code[10]) { }
        field(2; Name; Text[30]) { }
        field(3; Grp; Code[10]) { }
    }
    keys { key(PK; "Code") { Clustered = true; } }
}

page 76318 "BA P97"
{
    PageType = ListPlus;
    SourceTable = "BA T97";
    SourceTableView = where(Grp = const('A'));
    ApplicationArea = All;
    layout
    {
        area(Content)
        {
            repeater(Rows) { Editable = false; field("Code"; Rec."Code") { ApplicationArea = All; } field(Name; Rec.Name) { ApplicationArea = All; } }
        }
    }
    trigger OnFindRecord(Which: Text): Boolean
    begin
        exit(false);
    end;
}

table 76266 "BA T98"
{
    DataClassification = SystemMetadata;
    LookupPageId = "BA P98";
    fields
    {
        field(1; "Code"; Code[10]) { }
        field(2; Name; Text[30]) { }
        field(3; Grp; Code[10]) { }
    }
    keys { key(PK; "Code") { Clustered = true; } }
}

page 76319 "BA P98"
{
    PageType = ListPlus;
    SourceTable = "BA T98";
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

page 76320 "BA P99"
{
    PageType = ListPlus;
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
        CurrPage.LookupMode(false);
    end;
}

codeunit 76380 "BA ListPlus Actions 5"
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
    [HandlerFunctions('H96')]
    procedure ListPlus_VL_none_noedit_Empty()
    begin
        Initialize();
        State := 'Empty';
        Out := One96('VL', '');
        Out += One96('VL', 'Cancel');
        Assert.AreEqual('has=Cancel,;ret=LookupCancel;get=/|Cancel>ret=LookupCancel;get=/|', Out, 'ListPlus_VL_none_noedit_Empty');
    end;

    [Test]
    [HandlerFunctions('H96')]
    procedure ListPlus_SRStmt_none_noedit_Empty()
    begin
        Initialize();
        State := 'Empty';
        Out := One96('SRStmt', '');
        Out += One96('SRStmt', 'OK');
        Assert.AreEqual('has=OK,;rec=PRE/caller|OK>rec=PRE/caller|', Out, 'ListPlus_SRStmt_none_noedit_Empty');
    end;

    [Test]
    [HandlerFunctions('H96')]
    procedure ListPlus_TR_none_noedit_NewE()
    begin
        Initialize();
        State := 'NewE';
        Out := One96('TR', '');
        Out += One96('TR', 'OK');
        Out += One96('TR', 'Cancel');
        Assert.AreEqual('new=ok;has=OK,Cancel,;field=|OK>new=ok;field=|Cancel>new=ok;field=|', Out, 'ListPlus_TR_none_noedit_NewE');
    end;

    [Test]
    [HandlerFunctions('H96')]
    procedure ListPlus_V_none_noedit_NewE()
    begin
        Initialize();
        State := 'NewE';
        Out := One96('V', '');
        Out += One96('V', 'OK');
        Assert.AreEqual('new=ok;has=OK,;ret=OK;get=/|OK>new=ok;ret=OK;get=/|', Out, 'ListPlus_V_none_noedit_NewE');
    end;

    [Test]
    [HandlerFunctions('H96')]
    procedure ListPlus_SR_none_noedit_Del()
    begin
        Initialize();
        State := 'Del';
        Out := One96('SR', '');
        Out += One96('SR', 'OK');
        Out += One96('SR', 'Cancel');
        Assert.AreEqual('has=OK,Cancel,;ret=LookupCancel;rec=A/stored|OK>ret=LookupOK;rec=A/stored|Cancel>ret=LookupCancel;rec=/|', Out, 'ListPlus_SR_none_noedit_Del');
    end;

    [Test]
    [HandlerFunctions('H96')]
    procedure ListPlus_S0_none_noedit_Del()
    begin
        Initialize();
        State := 'Del';
        Out := One96('S0', '');
        Out += One96('S0', 'OK');
        Out += One96('S0', 'Cancel');
        Assert.AreEqual('has=OK,Cancel,;ret=LookupCancel;rec=A/stored|OK>ret=LookupOK;rec=A/stored|Cancel>ret=LookupCancel;rec=/|', Out, 'ListPlus_S0_none_noedit_Del');
    end;

    [Test]
    [HandlerFunctions('H96')]
    procedure ListPlus_VL_none_noedit_Del()
    begin
        Initialize();
        State := 'Del';
        Out := One96('VL', '');
        Out += One96('VL', 'OK');
        Out += One96('VL', 'Cancel');
        Assert.AreEqual('has=OK,Cancel,;ret=LookupCancel;get=A/stored|OK>ret=LookupOK;get=A/stored|Cancel>ret=LookupCancel;get=/|', Out, 'ListPlus_VL_none_noedit_Del');
    end;

    [Test]
    [HandlerFunctions('H96')]
    procedure ListPlus_SR_none_noedit_ModOut()
    begin
        Initialize();
        State := 'ModOut';
        Out := One96('SR', '');
        Out += One96('SR', 'OK');
        Out += One96('SR', 'Cancel');
        Assert.AreEqual('has=OK,Cancel,;ret=LookupCancel;rec=A/stored|OK>ret=LookupOK;rec=A/stored|Cancel>ret=LookupCancel;rec=A/stored|', Out, 'ListPlus_SR_none_noedit_ModOut');
    end;

    [Test]
    [HandlerFunctions('H96')]
    procedure ListPlus_S0_none_noedit_ModOut()
    begin
        Initialize();
        State := 'ModOut';
        Out := One96('S0', '');
        Out += One96('S0', 'OK');
        Out += One96('S0', 'Cancel');
        Assert.AreEqual('has=OK,Cancel,;ret=LookupCancel;rec=A/stored|OK>ret=LookupOK;rec=A/stored|Cancel>ret=LookupCancel;rec=A/stored|', Out, 'ListPlus_S0_none_noedit_ModOut');
    end;

    [Test]
    [HandlerFunctions('H96')]
    procedure ListPlus_VL_none_noedit_ModOut()
    begin
        Initialize();
        State := 'ModOut';
        Out := One96('VL', '');
        Out += One96('VL', 'OK');
        Out += One96('VL', 'Cancel');
        Assert.AreEqual('has=OK,Cancel,;ret=LookupCancel;get=A/stored|OK>ret=LookupOK;get=A/stored|Cancel>ret=LookupCancel;get=/|', Out, 'ListPlus_VL_none_noedit_ModOut');
    end;

    [Test]
    [HandlerFunctions('H97')]
    procedure ListPlus_SR_none_noedit_FindF()
    begin
        Initialize();
        State := 'FindF';
        Out := One97('SR', '');
        Out += One97('SR', 'Cancel');
        Assert.AreEqual('has=Cancel,;ret=LookupCancel;rec=A/stored|Cancel>ret=LookupCancel;rec=A/stored|', Out, 'ListPlus_SR_none_noedit_FindF');
    end;

    [Test]
    [HandlerFunctions('H97')]
    procedure ListPlus_S0_none_noedit_FindF()
    begin
        Initialize();
        State := 'FindF';
        Out := One97('S0', '');
        Out += One97('S0', 'Cancel');
        Assert.AreEqual('has=Cancel,;ret=LookupCancel;rec=A/stored|Cancel>ret=LookupCancel;rec=A/stored|', Out, 'ListPlus_S0_none_noedit_FindF');
    end;

    [Test]
    [HandlerFunctions('H97')]
    procedure ListPlus_VL_none_noedit_FindF()
    begin
        Initialize();
        State := 'FindF';
        Out := One97('VL', '');
        Out += One97('VL', 'Cancel');
        Assert.AreEqual('has=Cancel,;ret=LookupCancel;get=/|Cancel>ret=LookupCancel;get=/|', Out, 'ListPlus_VL_none_noedit_FindF');
    end;

    [Test]
    [HandlerFunctions('H97')]
    procedure ListPlus_SStmt_none_noedit_FindF()
    begin
        Initialize();
        State := 'FindF';
        Out := One97('SStmt', '');
        Out += One97('SStmt', 'OK');
        Assert.AreEqual('has=OK,;|OK>|', Out, 'ListPlus_SStmt_none_noedit_FindF');
    end;

    [Test]
    [HandlerFunctions('H98')]
    procedure ListPlus_SStmt_true_noedit_Del()
    begin
        Initialize();
        State := 'Del';
        Out := One98('SStmt', '');
        Out += One98('SStmt', 'OK');
        Assert.AreEqual('has=OK,;|OK>|', Out, 'ListPlus_SStmt_true_noedit_Del');
    end;

    [Test]
    [HandlerFunctions('H98')]
    procedure ListPlus_S0_true_noedit_ModOut()
    begin
        Initialize();
        State := 'ModOut';
        Out := One98('S0', '');
        Out += One98('S0', 'OK');
        Out += One98('S0', 'Cancel');
        Assert.AreEqual('has=OK,Cancel,;ret=LookupCancel;rec=A/stored|OK>ret=LookupOK;rec=A/stored|Cancel>ret=LookupCancel;rec=A/stored|', Out, 'ListPlus_S0_true_noedit_ModOut');
    end;

    [Test]
    [HandlerFunctions('H99')]
    procedure ListPlus_SR_false_invis_Del()
    begin
        Initialize();
        State := 'Del';
        Out := One99('SR', '');
        Out += One99('SR', 'OK');
        Out += One99('SR', 'Cancel');
        Assert.AreEqual('has=OK,Cancel,;ret=LookupCancel;rec=A/stored|OK>ret=LookupOK;rec=A/stored|Cancel>ret=LookupCancel;rec=/|', Out, 'ListPlus_SR_false_invis_Del');
    end;

    local procedure One96(Form: Text; DoAct: Text) Result: Text
    var
        Row: Record "BA T96";
        Got2: Record "BA T96";
        Pg: Page "BA P96";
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
                    Ret := Page.RunModal(Page::"BA P96", Row);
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
                    HostPage.R96.Lookup();
                    Got += 'field=' + HostPage.R96.Value();
                    HostPage.Close();
                end;
            'SRStmt':
                begin
                    Page.RunModal(Page::"BA P96", Row);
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
    procedure H96(var P: TestPage "BA P96")
    var
        I: Integer;
        E: Boolean;
        V: Boolean;
    begin
        ChangeRow(Database::"BA T96");
        if State in ['NewE', 'NewR'] then
            if TryNew96(P) then
                Got += 'new=ok;'
            else
                Got += 'new=!' + GetLastErrorCode() + ';';
        if Act = '' then begin
            Got += 'has=';
            for I := 1 to 4 do
                if TryRead96(P, I, E, V) then
                    AddFound(I, E, V)
                else
                    AddMissing(I);
            Got += ';';
        end else
            if not TryInvoke96(P, Act) then
                Got += 'invoke=!' + GetLastErrorCode() + ';';
    end;

    [TryFunction]
    local procedure TryNew96(var P: TestPage "BA P96")
    begin
        P.New();
    end;

    [TryFunction]
    local procedure TryRead96(var P: TestPage "BA P96"; I: Integer; var E: Boolean; var V: Boolean)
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
    local procedure TryInvoke96(var P: TestPage "BA P96"; Which: Text)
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

    local procedure One97(Form: Text; DoAct: Text) Result: Text
    var
        Row: Record "BA T97";
        Got2: Record "BA T97";
        Pg: Page "BA P97";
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
                    Ret := Page.RunModal(Page::"BA P97", Row);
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
                    Page.RunModal(Page::"BA P97");
                end;
        end;
        Result += Got + '|';
    end;

    [ModalPageHandler]
    procedure H97(var P: TestPage "BA P97")
    var
        I: Integer;
        E: Boolean;
        V: Boolean;
    begin
        if Act = '' then begin
            Got += 'has=';
            for I := 1 to 4 do
                if TryRead97(P, I, E, V) then
                    AddFound(I, E, V)
                else
                    AddMissing(I);
            Got += ';';
        end else
            if not TryInvoke97(P, Act) then
                Got += 'invoke=!' + GetLastErrorCode() + ';';
    end;

    [TryFunction]
    local procedure TryRead97(var P: TestPage "BA P97"; I: Integer; var E: Boolean; var V: Boolean)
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
    local procedure TryInvoke97(var P: TestPage "BA P97"; Which: Text)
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

    local procedure One98(Form: Text; DoAct: Text) Result: Text
    var
        Row: Record "BA T98";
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
            'S0':
                begin
                    Ret := Page.RunModal(0, Row);
                    Got += 'ret=' + Format(Ret) + ';rec=' + Row."Code" + '/' + Row.Name;
                end;
            'SStmt':
                begin
                    Page.RunModal(Page::"BA P98");
                end;
        end;
        Result += Got + '|';
    end;

    [ModalPageHandler]
    procedure H98(var P: TestPage "BA P98")
    var
        I: Integer;
        E: Boolean;
        V: Boolean;
    begin
        ChangeRow(Database::"BA T98");
        if Act = '' then begin
            Got += 'has=';
            for I := 1 to 4 do
                if TryRead98(P, I, E, V) then
                    AddFound(I, E, V)
                else
                    AddMissing(I);
            Got += ';';
        end else
            if not TryInvoke98(P, Act) then
                Got += 'invoke=!' + GetLastErrorCode() + ';';
    end;

    [TryFunction]
    local procedure TryRead98(var P: TestPage "BA P98"; I: Integer; var E: Boolean; var V: Boolean)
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
    local procedure TryInvoke98(var P: TestPage "BA P98"; Which: Text)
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

    local procedure One99(Form: Text; DoAct: Text) Result: Text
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
        Ret := Page.RunModal(Page::"BA P99", Row);
        Got += 'ret=' + Format(Ret) + ';rec=' + Row."Code" + '/' + Row.Name;
        Result += Got + '|';
    end;

    [ModalPageHandler]
    procedure H99(var P: TestPage "BA P99")
    var
        I: Integer;
        E: Boolean;
        V: Boolean;
    begin
        ChangeRow(Database::"BA Row");
        if Act = '' then begin
            Got += 'has=';
            for I := 1 to 4 do
                if TryRead99(P, I, E, V) then
                    AddFound(I, E, V)
                else
                    AddMissing(I);
            Got += ';';
        end else
            if not TryInvoke99(P, Act) then
                Got += 'invoke=!' + GetLastErrorCode() + ';';
    end;

    [TryFunction]
    local procedure TryRead99(var P: TestPage "BA P99"; I: Integer; var E: Boolean; var V: Boolean)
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
    local procedure TryInvoke99(var P: TestPage "BA P99"; Which: Text)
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
