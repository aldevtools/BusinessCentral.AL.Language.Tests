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

page 76377 "BA P151"
{
    PageType = NavigatePage;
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
        CurrPage.LookupMode(false);
    end;
}

table 76302 "BA T152"
{
    DataClassification = SystemMetadata;
    LookupPageId = "BA P152";
    fields
    {
        field(1; "Code"; Code[10]) { }
        field(2; Name; Text[30]) { }
        field(3; Grp; Code[10]) { }
    }
    keys { key(PK; "Code") { Clustered = true; } }
}

page 76378 "BA P152"
{
    PageType = NavigatePage;
    SourceTable = "BA T152";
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

table 76316 "BA T153"
{
    DataClassification = SystemMetadata;
    LookupPageId = "BA P153";
    fields
    {
        field(1; "Code"; Code[10]) { }
        field(2; Name; Text[30]) { }
        field(3; Grp; Code[10]) { }
    }
    keys { key(PK; "Code") { Clustered = true; } }
}

page 76379 "BA P153"
{
    PageType = NavigatePage;
    SourceTable = "BA T153";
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

page 76380 "BA P154"
{
    PageType = NavigatePage;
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

table 76317 "BA T155"
{
    DataClassification = SystemMetadata;
    LookupPageId = "BA P155";
    fields
    {
        field(1; "Code"; Code[10]) { }
        field(2; Name; Text[30]) { }
        field(3; Grp; Code[10]) { }
    }
    keys { key(PK; "Code") { Clustered = true; } }
}

page 76381 "BA P155"
{
    PageType = NavigatePage;
    SourceTable = "BA T155";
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

codeunit 76425 "BA NavigatePage Actions 4"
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
    [HandlerFunctions('H151')]
    procedure NavigatePage_S_false_noedit_NewE()
    begin
        Initialize();
        State := 'NewE';
        Out := One151('S', '');
        Out += One151('S', 'OK');
        Assert.AreEqual('new=ok;has=OK,;ret=OK|OK>new=ok;ret=OK|', Out, 'NavigatePage_S_false_noedit_NewE');
    end;

    [Test]
    [HandlerFunctions('H152')]
    procedure NavigatePage_S0_none_noedit_Empty()
    begin
        Initialize();
        State := 'Empty';
        Out := One152('S0', '');
        Out += One152('S0', 'OK');
        Assert.AreEqual('has=OK,;ret=OK;rec=/|OK>ret=OK;rec=/|', Out, 'NavigatePage_S0_none_noedit_Empty');
    end;

    [Test]
    [HandlerFunctions('H152')]
    procedure NavigatePage_SRStmt_none_noedit_Empty()
    begin
        Initialize();
        State := 'Empty';
        Out := One152('SRStmt', '');
        Out += One152('SRStmt', 'OK');
        Assert.AreEqual('has=OK,;rec=PRE/caller|OK>rec=PRE/caller|', Out, 'NavigatePage_SRStmt_none_noedit_Empty');
    end;

    [Test]
    [HandlerFunctions('H152')]
    procedure NavigatePage_VL_none_noedit_NewE()
    begin
        Initialize();
        State := 'NewE';
        Out := One152('VL', '');
        Out += One152('VL', 'OK');
        Assert.AreEqual('new=ok;has=OK,;ret=OK;get=/|OK>new=ok;ret=OK;get=/|', Out, 'NavigatePage_VL_none_noedit_NewE');
    end;

    [Test]
    [HandlerFunctions('H152')]
    procedure NavigatePage_V_none_noedit_NewE()
    begin
        Initialize();
        State := 'NewE';
        Out := One152('V', '');
        Out += One152('V', 'OK');
        Assert.AreEqual('new=ok;has=OK,;ret=OK;get=/|OK>new=ok;ret=OK;get=/|', Out, 'NavigatePage_V_none_noedit_NewE');
    end;

    [Test]
    [HandlerFunctions('H152')]
    procedure NavigatePage_SR_none_noedit_Del()
    begin
        Initialize();
        State := 'Del';
        Out := One152('SR', '');
        Out += One152('SR', 'OK');
        Assert.AreEqual('has=OK,;ret=OK;rec=A/stored|OK>ret=OK;rec=A/stored|', Out, 'NavigatePage_SR_none_noedit_Del');
    end;

    [Test]
    [HandlerFunctions('H152')]
    procedure NavigatePage_S0_none_noedit_Del()
    begin
        Initialize();
        State := 'Del';
        Out := One152('S0', '');
        Out += One152('S0', 'OK');
        Assert.AreEqual('has=OK,;ret=OK;rec=A/stored|OK>ret=OK;rec=A/stored|', Out, 'NavigatePage_S0_none_noedit_Del');
    end;

    [Test]
    [HandlerFunctions('H152')]
    procedure NavigatePage_VL_none_noedit_Del()
    begin
        Initialize();
        State := 'Del';
        Out := One152('VL', '');
        Out += One152('VL', 'OK');
        Assert.AreEqual('has=OK,;ret=OK;get=A/stored|OK>ret=OK;get=A/stored|', Out, 'NavigatePage_VL_none_noedit_Del');
    end;

    [Test]
    [HandlerFunctions('H152')]
    procedure NavigatePage_SR_none_noedit_ModOut()
    begin
        Initialize();
        State := 'ModOut';
        Out := One152('SR', '');
        Out += One152('SR', 'OK');
        Assert.AreEqual('has=OK,;ret=OK;rec=A/stored|OK>ret=OK;rec=A/stored|', Out, 'NavigatePage_SR_none_noedit_ModOut');
    end;

    [Test]
    [HandlerFunctions('H152')]
    procedure NavigatePage_S0_none_noedit_ModOut()
    begin
        Initialize();
        State := 'ModOut';
        Out := One152('S0', '');
        Out += One152('S0', 'OK');
        Assert.AreEqual('has=OK,;ret=OK;rec=A/stored|OK>ret=OK;rec=A/stored|', Out, 'NavigatePage_S0_none_noedit_ModOut');
    end;

    [Test]
    [HandlerFunctions('H152')]
    procedure NavigatePage_VL_none_noedit_ModOut()
    begin
        Initialize();
        State := 'ModOut';
        Out := One152('VL', '');
        Out += One152('VL', 'OK');
        Assert.AreEqual('has=OK,;ret=OK;get=A/stored|OK>ret=OK;get=A/stored|', Out, 'NavigatePage_VL_none_noedit_ModOut');
    end;

    [Test]
    [HandlerFunctions('H153')]
    procedure NavigatePage_SR_none_noedit_FindF()
    begin
        Initialize();
        State := 'FindF';
        Out := One153('SR', '');
        Out += One153('SR', 'OK');
        Assert.AreEqual('has=OK,;ret=OK;rec=/|OK>ret=OK;rec=/|', Out, 'NavigatePage_SR_none_noedit_FindF');
    end;

    [Test]
    [HandlerFunctions('H153')]
    procedure NavigatePage_S0_none_noedit_FindF()
    begin
        Initialize();
        State := 'FindF';
        Out := One153('S0', '');
        Out += One153('S0', 'OK');
        Assert.AreEqual('has=OK,;ret=OK;rec=/|OK>ret=OK;rec=/|', Out, 'NavigatePage_S0_none_noedit_FindF');
    end;

    [Test]
    [HandlerFunctions('H153')]
    procedure NavigatePage_VL_none_noedit_FindF()
    begin
        Initialize();
        State := 'FindF';
        Out := One153('VL', '');
        Out += One153('VL', 'OK');
        Assert.AreEqual('has=OK,;ret=OK;get=/|OK>ret=OK;get=/|', Out, 'NavigatePage_VL_none_noedit_FindF');
    end;

    [Test]
    [HandlerFunctions('H153')]
    procedure NavigatePage_SRStmt_none_noedit_FindF()
    begin
        Initialize();
        State := 'FindF';
        Out := One153('SRStmt', '');
        Out += One153('SRStmt', 'OK');
        Assert.AreEqual('has=OK,;rec=A/caller|OK>rec=A/caller|', Out, 'NavigatePage_SRStmt_none_noedit_FindF');
    end;

    [Test]
    [HandlerFunctions('H154')]
    procedure NavigatePage_SRStmt_true_noedit_Del()
    begin
        Initialize();
        State := 'Del';
        Out := One154('SRStmt', '');
        Out += One154('SRStmt', 'OK');
        Assert.AreEqual('has=OK,;rec=A/caller|OK>rec=A/caller|', Out, 'NavigatePage_SRStmt_true_noedit_Del');
    end;

    [Test]
    procedure NavigatePage_TR_false_invis_Del()
    begin
        Initialize();
        State := 'Del';
        asserterror One155('TR', '');
        Assert.ExpectedError('Server page is already open.');
    end;

    local procedure One151(Form: Text; DoAct: Text) Result: Text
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
        Ret := Page.RunModal(Page::"BA P151");
        Got += 'ret=' + Format(Ret);
        Result += Got + '|';
    end;

    [ModalPageHandler]
    procedure H151(var P: TestPage "BA P151")
    var
        I: Integer;
        E: Boolean;
        V: Boolean;
    begin
        if State in ['NewE', 'NewR'] then
            if TryNew151(P) then
                Got += 'new=ok;'
            else
                Got += 'new=!' + GetLastErrorCode() + ';';
        if Act = '' then begin
            Got += 'has=';
            for I := 1 to 4 do
                if TryRead151(P, I, E, V) then
                    AddFound(I, E, V)
                else
                    AddMissing(I);
            Got += ';';
        end else
            if not TryInvoke151(P, Act) then
                Got += 'invoke=!' + GetLastErrorCode() + ';';
    end;

    [TryFunction]
    local procedure TryNew151(var P: TestPage "BA P151")
    begin
        P.New();
    end;

    [TryFunction]
    local procedure TryRead151(var P: TestPage "BA P151"; I: Integer; var E: Boolean; var V: Boolean)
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
    local procedure TryInvoke151(var P: TestPage "BA P151"; Which: Text)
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

    local procedure One152(Form: Text; DoAct: Text) Result: Text
    var
        Row: Record "BA T152";
        Got2: Record "BA T152";
        Pg: Page "BA P152";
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
                    Ret := Page.RunModal(Page::"BA P152", Row);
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
                    Page.RunModal(Page::"BA P152", Row);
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
    procedure H152(var P: TestPage "BA P152")
    var
        I: Integer;
        E: Boolean;
        V: Boolean;
    begin
        ChangeRow(Database::"BA T152");
        if State in ['NewE', 'NewR'] then
            if TryNew152(P) then
                Got += 'new=ok;'
            else
                Got += 'new=!' + GetLastErrorCode() + ';';
        if Act = '' then begin
            Got += 'has=';
            for I := 1 to 4 do
                if TryRead152(P, I, E, V) then
                    AddFound(I, E, V)
                else
                    AddMissing(I);
            Got += ';';
        end else
            if not TryInvoke152(P, Act) then
                Got += 'invoke=!' + GetLastErrorCode() + ';';
    end;

    [TryFunction]
    local procedure TryNew152(var P: TestPage "BA P152")
    begin
        P.New();
    end;

    [TryFunction]
    local procedure TryRead152(var P: TestPage "BA P152"; I: Integer; var E: Boolean; var V: Boolean)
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
    local procedure TryInvoke152(var P: TestPage "BA P152"; Which: Text)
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

    local procedure One153(Form: Text; DoAct: Text) Result: Text
    var
        Row: Record "BA T153";
        Got2: Record "BA T153";
        Pg: Page "BA P153";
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
                    Ret := Page.RunModal(Page::"BA P153", Row);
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
                    Page.RunModal(Page::"BA P153", Row);
                    Got += 'rec=' + Row."Code" + '/' + Row.Name;
                end;
        end;
        Result += Got + '|';
    end;

    [ModalPageHandler]
    procedure H153(var P: TestPage "BA P153")
    var
        I: Integer;
        E: Boolean;
        V: Boolean;
    begin
        if Act = '' then begin
            Got += 'has=';
            for I := 1 to 4 do
                if TryRead153(P, I, E, V) then
                    AddFound(I, E, V)
                else
                    AddMissing(I);
            Got += ';';
        end else
            if not TryInvoke153(P, Act) then
                Got += 'invoke=!' + GetLastErrorCode() + ';';
    end;

    [TryFunction]
    local procedure TryRead153(var P: TestPage "BA P153"; I: Integer; var E: Boolean; var V: Boolean)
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
    local procedure TryInvoke153(var P: TestPage "BA P153"; Which: Text)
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

    local procedure One154(Form: Text; DoAct: Text) Result: Text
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
        Page.RunModal(Page::"BA P154", Row);
        Got += 'rec=' + Row."Code" + '/' + Row.Name;
        Result += Got + '|';
    end;

    [ModalPageHandler]
    procedure H154(var P: TestPage "BA P154")
    var
        I: Integer;
        E: Boolean;
        V: Boolean;
    begin
        ChangeRow(Database::"BA Row");
        if Act = '' then begin
            Got += 'has=';
            for I := 1 to 4 do
                if TryRead154(P, I, E, V) then
                    AddFound(I, E, V)
                else
                    AddMissing(I);
            Got += ';';
        end else
            if not TryInvoke154(P, Act) then
                Got += 'invoke=!' + GetLastErrorCode() + ';';
    end;

    [TryFunction]
    local procedure TryRead154(var P: TestPage "BA P154"; I: Integer; var E: Boolean; var V: Boolean)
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
    local procedure TryInvoke154(var P: TestPage "BA P154"; Which: Text)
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

    local procedure One155(Form: Text; DoAct: Text) Result: Text
    var
        Row: Record "BA T155";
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
        HostPage.R155.Lookup();
        Got += 'field=' + HostPage.R155.Value();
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
