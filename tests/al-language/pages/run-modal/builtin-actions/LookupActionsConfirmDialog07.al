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

page 76525 "BA Part188"
{
    PageType = ListPart;
    SourceTable = "BA T188";
    ApplicationArea = All;
    layout { area(Content) { repeater(Rows) { field("Code"; Rec."Code") { ApplicationArea = All; } field(Name; Rec.Name) { ApplicationArea = All; } } } }
}

table 76347 "BA T188"
{
    DataClassification = SystemMetadata;
    LookupPageId = "BA P188";
    fields
    {
        field(1; "Code"; Code[10]) { }
        field(2; Name; Text[30]) { }
        field(3; Grp; Code[10]) { }
    }
    keys { key(PK; "Code") { Clustered = true; } }
}

page 76435 "BA P188"
{
    PageType = ConfirmationDialog;
    SourceTable = "BA T188";
    SourceTableView = where(Grp = const('A'));
    ApplicationArea = All;
    layout
    {
        area(Content)
        {
            group(G) { field("Code"; Rec."Code") { ApplicationArea = All; } field(Name; Rec.Name) { ApplicationArea = All; } } part(Lines; "BA Part188") { ApplicationArea = All; }
        }
    }
}

page 76526 "BA Part189"
{
    PageType = ListPart;
    SourceTable = "BA T189";
    ApplicationArea = All;
    layout { area(Content) { repeater(Rows) { field("Code"; Rec."Code") { ApplicationArea = All; } field(Name; Rec.Name) { ApplicationArea = All; } } } }
}

table 76348 "BA T189"
{
    DataClassification = SystemMetadata;
    LookupPageId = "BA P189";
    fields
    {
        field(1; "Code"; Code[10]) { }
        field(2; Name; Text[30]) { }
        field(3; Grp; Code[10]) { }
    }
    keys { key(PK; "Code") { Clustered = true; } }
}

page 76436 "BA P189"
{
    PageType = ConfirmationDialog;
    SourceTable = "BA T189";
    SourceTableView = where(Grp = const('A'));
    ApplicationArea = All;
    layout
    {
        area(Content)
        {
            group(G) { field("Code"; Rec."Code") { ApplicationArea = All; } field(Name; Rec.Name) { ApplicationArea = All; } } part(Lines; "BA Part189") { ApplicationArea = All; }
        }
    }
    trigger OnFindRecord(Which: Text): Boolean
    begin
        exit(false);
    end;
}

page 76437 "BA P190"
{
    PageType = ConfirmationDialog;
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
        CurrPage.LookupMode(true);
    end;
}

codeunit 76503 "BA ConfirmDialog Actions 7"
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
    [HandlerFunctions('H188')]
    procedure ConfirmationDialog_VL_none_part_Empty()
    begin
        Initialize();
        State := 'Empty';
        Out := One188('VL', '');
        Out += One188('VL', 'Yes');
        Out += One188('VL', 'No');
        Assert.AreEqual('has=Yes,No,;ret=Cancel;get=/|Yes>ret=Yes;get=/|No>ret=No;get=/|', Out, 'ConfirmationDialog_VL_none_part_Empty');
    end;

    [Test]
    [HandlerFunctions('H188')]
    procedure ConfirmationDialog_SRStmt_none_part_Empty()
    begin
        Initialize();
        State := 'Empty';
        Out := One188('SRStmt', '');
        Out += One188('SRStmt', 'Yes');
        Out += One188('SRStmt', 'No');
        Assert.AreEqual('has=Yes,No,;rec=PRE/caller|Yes>rec=PRE/caller|No>rec=PRE/caller|', Out, 'ConfirmationDialog_SRStmt_none_part_Empty');
    end;

    [Test]
    procedure ConfirmationDialog_TR_none_part_NewE()
    begin
        Initialize();
        State := 'NewE';
        asserterror One188('TR', '');
        Assert.ExpectedError('Server page is already open.');
    end;

    [Test]
    [HandlerFunctions('H188')]
    procedure ConfirmationDialog_V_none_part_NewE()
    begin
        Initialize();
        State := 'NewE';
        Out := One188('V', '');
        Out += One188('V', 'Yes');
        Out += One188('V', 'No');
        Assert.AreEqual('new=ok;has=Yes,No,;ret=Cancel;get=/|Yes>new=ok;ret=Yes;get=/|No>new=ok;ret=No;get=/|', Out, 'ConfirmationDialog_V_none_part_NewE');
    end;

    [Test]
    [HandlerFunctions('H188')]
    procedure ConfirmationDialog_SStmt_none_part_NewR()
    begin
        Initialize();
        State := 'NewR';
        Out := One188('SStmt', '');
        Out += One188('SStmt', 'Yes');
        Out += One188('SStmt', 'No');
        Assert.AreEqual('new=ok;has=Yes,No,;|Yes>new=ok;|No>new=ok;|', Out, 'ConfirmationDialog_SStmt_none_part_NewR');
    end;

    [Test]
    [HandlerFunctions('H188')]
    procedure ConfirmationDialog_SR_none_part_Del()
    begin
        Initialize();
        State := 'Del';
        Out := One188('SR', '');
        Out += One188('SR', 'Yes');
        Out += One188('SR', 'No');
        Assert.AreEqual('has=Yes,No,;ret=Cancel;rec=A/caller|Yes>ret=Yes;rec=A/stored|No>ret=No;rec=A/stored|', Out, 'ConfirmationDialog_SR_none_part_Del');
    end;

    [Test]
    [HandlerFunctions('H188')]
    procedure ConfirmationDialog_S0_none_part_Del()
    begin
        Initialize();
        State := 'Del';
        Out := One188('S0', '');
        Out += One188('S0', 'Yes');
        Out += One188('S0', 'No');
        Assert.AreEqual('has=Yes,No,;ret=Cancel;rec=A/caller|Yes>ret=Yes;rec=A/stored|No>ret=No;rec=A/stored|', Out, 'ConfirmationDialog_S0_none_part_Del');
    end;

    [Test]
    [HandlerFunctions('H188')]
    procedure ConfirmationDialog_VL_none_part_Del()
    begin
        Initialize();
        State := 'Del';
        Out := One188('VL', '');
        Out += One188('VL', 'Yes');
        Out += One188('VL', 'No');
        Assert.AreEqual('has=Yes,No,;ret=Cancel;get=A/stored|Yes>ret=Yes;get=A/stored|No>ret=No;get=A/stored|', Out, 'ConfirmationDialog_VL_none_part_Del');
    end;

    [Test]
    [HandlerFunctions('H188')]
    procedure ConfirmationDialog_SR_none_part_ModOut()
    begin
        Initialize();
        State := 'ModOut';
        Out := One188('SR', '');
        Out += One188('SR', 'Yes');
        Out += One188('SR', 'No');
        Assert.AreEqual('has=Yes,No,;ret=Cancel;rec=A/caller|Yes>ret=Yes;rec=A/stored|No>ret=No;rec=A/stored|', Out, 'ConfirmationDialog_SR_none_part_ModOut');
    end;

    [Test]
    [HandlerFunctions('H188')]
    procedure ConfirmationDialog_S0_none_part_ModOut()
    begin
        Initialize();
        State := 'ModOut';
        Out := One188('S0', '');
        Out += One188('S0', 'Yes');
        Out += One188('S0', 'No');
        Assert.AreEqual('has=Yes,No,;ret=Cancel;rec=A/caller|Yes>ret=Yes;rec=A/stored|No>ret=No;rec=A/stored|', Out, 'ConfirmationDialog_S0_none_part_ModOut');
    end;

    [Test]
    [HandlerFunctions('H188')]
    procedure ConfirmationDialog_VL_none_part_ModOut()
    begin
        Initialize();
        State := 'ModOut';
        Out := One188('VL', '');
        Out += One188('VL', 'Yes');
        Out += One188('VL', 'No');
        Assert.AreEqual('has=Yes,No,;ret=Cancel;get=A/stored|Yes>ret=Yes;get=A/stored|No>ret=No;get=A/stored|', Out, 'ConfirmationDialog_VL_none_part_ModOut');
    end;

    [Test]
    procedure ConfirmationDialog_TR_none_part_ModOut()
    begin
        Initialize();
        State := 'ModOut';
        asserterror One188('TR', '');
        Assert.ExpectedError('Server page is already open.');
    end;

    [Test]
    [HandlerFunctions('H189')]
    procedure ConfirmationDialog_SR_none_part_FindF()
    begin
        Initialize();
        State := 'FindF';
        Out := One189('SR', '');
        Out += One189('SR', 'Yes');
        Out += One189('SR', 'No');
        Assert.AreEqual('has=Yes,No,;ret=Cancel;rec=A/caller|Yes>ret=Yes;rec=/|No>ret=No;rec=/|', Out, 'ConfirmationDialog_SR_none_part_FindF');
    end;

    [Test]
    [HandlerFunctions('H189')]
    procedure ConfirmationDialog_S0_none_part_FindF()
    begin
        Initialize();
        State := 'FindF';
        Out := One189('S0', '');
        Out += One189('S0', 'Yes');
        Out += One189('S0', 'No');
        Assert.AreEqual('has=Yes,No,;ret=Cancel;rec=A/caller|Yes>ret=Yes;rec=/|No>ret=No;rec=/|', Out, 'ConfirmationDialog_S0_none_part_FindF');
    end;

    [Test]
    [HandlerFunctions('H189')]
    procedure ConfirmationDialog_VL_none_part_FindF()
    begin
        Initialize();
        State := 'FindF';
        Out := One189('VL', '');
        Out += One189('VL', 'Yes');
        Out += One189('VL', 'No');
        Assert.AreEqual('has=Yes,No,;ret=Cancel;get=/|Yes>ret=Yes;get=/|No>ret=No;get=/|', Out, 'ConfirmationDialog_VL_none_part_FindF');
    end;

    [Test]
    [HandlerFunctions('H190')]
    procedure ConfirmationDialog_SStmt_true_part_Empty()
    begin
        Initialize();
        State := 'Empty';
        Out := One190('SStmt', '');
        Out += One190('SStmt', 'Yes');
        Out += One190('SStmt', 'No');
        Assert.AreEqual('has=Yes,No,;|Yes>|No>|', Out, 'ConfirmationDialog_SStmt_true_part_Empty');
    end;

    local procedure One188(Form: Text; DoAct: Text) Result: Text
    var
        Row: Record "BA T188";
        Got2: Record "BA T188";
        Pg: Page "BA P188";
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
                    Ret := Page.RunModal(Page::"BA P188", Row);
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
                    HostPage.R188.Lookup();
                    Got += 'field=' + HostPage.R188.Value();
                    HostPage.Close();
                end;
            'SStmt':
                begin
                    Page.RunModal(Page::"BA P188");
                end;
            'SRStmt':
                begin
                    Page.RunModal(Page::"BA P188", Row);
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
    procedure H188(var P: TestPage "BA P188")
    var
        I: Integer;
        E: Boolean;
        V: Boolean;
    begin
        ChangeRow(Database::"BA T188");
        if State in ['NewE', 'NewR'] then
            if TryNew188(P) then
                Got += 'new=ok;'
            else
                Got += 'new=!' + GetLastErrorCode() + ';';
        if Act = '' then begin
            Got += 'has=';
            for I := 1 to 4 do
                if TryRead188(P, I, E, V) then
                    AddFound(I, E, V)
                else
                    AddMissing(I);
            Got += ';';
        end else
            if not TryInvoke188(P, Act) then
                Got += 'invoke=!' + GetLastErrorCode() + ';';
    end;

    [TryFunction]
    local procedure TryNew188(var P: TestPage "BA P188")
    begin
        P.New();
    end;

    [TryFunction]
    local procedure TryRead188(var P: TestPage "BA P188"; I: Integer; var E: Boolean; var V: Boolean)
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
    local procedure TryInvoke188(var P: TestPage "BA P188"; Which: Text)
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

    local procedure One189(Form: Text; DoAct: Text) Result: Text
    var
        Row: Record "BA T189";
        Got2: Record "BA T189";
        Pg: Page "BA P189";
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
                    Ret := Page.RunModal(Page::"BA P189", Row);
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
    procedure H189(var P: TestPage "BA P189")
    var
        I: Integer;
        E: Boolean;
        V: Boolean;
    begin
        if Act = '' then begin
            Got += 'has=';
            for I := 1 to 4 do
                if TryRead189(P, I, E, V) then
                    AddFound(I, E, V)
                else
                    AddMissing(I);
            Got += ';';
        end else
            if not TryInvoke189(P, Act) then
                Got += 'invoke=!' + GetLastErrorCode() + ';';
    end;

    [TryFunction]
    local procedure TryRead189(var P: TestPage "BA P189"; I: Integer; var E: Boolean; var V: Boolean)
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
    local procedure TryInvoke189(var P: TestPage "BA P189"; Which: Text)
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

    local procedure One190(Form: Text; DoAct: Text) Result: Text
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
        Page.RunModal(Page::"BA P190");
        Result += Got + '|';
    end;

    [ModalPageHandler]
    procedure H190(var P: TestPage "BA P190")
    var
        I: Integer;
        E: Boolean;
        V: Boolean;
    begin
        if Act = '' then begin
            Got += 'has=';
            for I := 1 to 4 do
                if TryRead190(P, I, E, V) then
                    AddFound(I, E, V)
                else
                    AddMissing(I);
            Got += ';';
        end else
            if not TryInvoke190(P, Act) then
                Got += 'invoke=!' + GetLastErrorCode() + ';';
    end;

    [TryFunction]
    local procedure TryRead190(var P: TestPage "BA P190"; I: Integer; var E: Boolean; var V: Boolean)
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
    local procedure TryInvoke190(var P: TestPage "BA P190"; Which: Text)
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
