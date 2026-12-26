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

table 76329 "BA T176"
{
    DataClassification = SystemMetadata;
    LookupPageId = "BA P176";
    fields
    {
        field(1; "Code"; Code[10]) { }
        field(2; Name; Text[30]) { }
        field(3; Grp; Code[10]) { }
    }
    keys { key(PK; "Code") { Clustered = true; } }
}

page 76420 "BA P176"
{
    PageType = ConfirmationDialog;
    SourceTable = "BA T176";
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

table 76330 "BA T177"
{
    DataClassification = SystemMetadata;
    LookupPageId = "BA P177";
    fields
    {
        field(1; "Code"; Code[10]) { }
        field(2; Name; Text[30]) { }
        field(3; Grp; Code[10]) { }
    }
    keys { key(PK; "Code") { Clustered = true; } }
}

page 76421 "BA P177"
{
    PageType = ConfirmationDialog;
    SourceTable = "BA T177";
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

page 76422 "BA P178"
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
        CurrPage.LookupMode(true);
    end;
}

table 76331 "BA T179"
{
    DataClassification = SystemMetadata;
    LookupPageId = "BA P179";
    fields
    {
        field(1; "Code"; Code[10]) { }
        field(2; Name; Text[30]) { }
        field(3; Grp; Code[10]) { }
    }
    keys { key(PK; "Code") { Clustered = true; } }
}

page 76426 "BA P179"
{
    PageType = ConfirmationDialog;
    SourceTable = "BA T179";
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

codeunit 76500 "BA ConfirmDialog Actions 4"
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
    [HandlerFunctions('H176')]
    procedure ConfirmationDialog_VL_none_nocap_Empty()
    begin
        Initialize();
        State := 'Empty';
        Out := One176('VL', '');
        Out += One176('VL', 'Yes');
        Out += One176('VL', 'No');
        Assert.AreEqual('has=Yes,No,;ret=Cancel;get=/|Yes>ret=Yes;get=/|No>ret=No;get=/|', Out, 'ConfirmationDialog_VL_none_nocap_Empty');
    end;

    [Test]
    [HandlerFunctions('H176')]
    procedure ConfirmationDialog_V_none_nocap_Empty()
    begin
        Initialize();
        State := 'Empty';
        Out := One176('V', '');
        Out += One176('V', 'Yes');
        Out += One176('V', 'No');
        Assert.AreEqual('has=Yes,No,;ret=Cancel;get=/|Yes>ret=Yes;get=/|No>ret=No;get=/|', Out, 'ConfirmationDialog_V_none_nocap_Empty');
    end;

    [Test]
    procedure ConfirmationDialog_TR_none_nocap_NewE()
    begin
        Initialize();
        State := 'NewE';
        asserterror One176('TR', '');
        Assert.ExpectedError('Server page is already open.');
    end;

    [Test]
    [HandlerFunctions('H176')]
    procedure ConfirmationDialog_SStmt_none_nocap_NewE()
    begin
        Initialize();
        State := 'NewE';
        Out := One176('SStmt', '');
        Out += One176('SStmt', 'Yes');
        Out += One176('SStmt', 'No');
        Assert.AreEqual('new=ok;has=Yes,No,;|Yes>new=ok;|No>new=ok;|', Out, 'ConfirmationDialog_SStmt_none_nocap_NewE');
    end;

    [Test]
    [HandlerFunctions('H176')]
    procedure ConfirmationDialog_SR_none_nocap_Del()
    begin
        Initialize();
        State := 'Del';
        Out := One176('SR', '');
        Out += One176('SR', 'Yes');
        Out += One176('SR', 'No');
        Assert.AreEqual('has=Yes,No,;ret=Cancel;rec=A/caller|Yes>ret=Yes;rec=A/stored|No>ret=No;rec=A/stored|', Out, 'ConfirmationDialog_SR_none_nocap_Del');
    end;

    [Test]
    [HandlerFunctions('H176')]
    procedure ConfirmationDialog_S0_none_nocap_Del()
    begin
        Initialize();
        State := 'Del';
        Out := One176('S0', '');
        Out += One176('S0', 'Yes');
        Out += One176('S0', 'No');
        Assert.AreEqual('has=Yes,No,;ret=Cancel;rec=A/caller|Yes>ret=Yes;rec=A/stored|No>ret=No;rec=A/stored|', Out, 'ConfirmationDialog_S0_none_nocap_Del');
    end;

    [Test]
    [HandlerFunctions('H176')]
    procedure ConfirmationDialog_VL_none_nocap_Del()
    begin
        Initialize();
        State := 'Del';
        Out := One176('VL', '');
        Out += One176('VL', 'Yes');
        Out += One176('VL', 'No');
        Assert.AreEqual('has=Yes,No,;ret=Cancel;get=A/stored|Yes>ret=Yes;get=A/stored|No>ret=No;get=A/stored|', Out, 'ConfirmationDialog_VL_none_nocap_Del');
    end;

    [Test]
    [HandlerFunctions('H176')]
    procedure ConfirmationDialog_V_none_nocap_Del()
    begin
        Initialize();
        State := 'Del';
        Out := One176('V', '');
        Out += One176('V', 'Yes');
        Out += One176('V', 'No');
        Assert.AreEqual('has=Yes,No,;ret=Cancel;get=A/stored|Yes>ret=Yes;get=A/stored|No>ret=No;get=A/stored|', Out, 'ConfirmationDialog_V_none_nocap_Del');
    end;

    [Test]
    [HandlerFunctions('H176')]
    procedure ConfirmationDialog_SR_none_nocap_ModOut()
    begin
        Initialize();
        State := 'ModOut';
        Out := One176('SR', '');
        Out += One176('SR', 'Yes');
        Out += One176('SR', 'No');
        Assert.AreEqual('has=Yes,No,;ret=Cancel;rec=A/caller|Yes>ret=Yes;rec=A/stored|No>ret=No;rec=A/stored|', Out, 'ConfirmationDialog_SR_none_nocap_ModOut');
    end;

    [Test]
    [HandlerFunctions('H176')]
    procedure ConfirmationDialog_S0_none_nocap_ModOut()
    begin
        Initialize();
        State := 'ModOut';
        Out := One176('S0', '');
        Out += One176('S0', 'Yes');
        Out += One176('S0', 'No');
        Assert.AreEqual('has=Yes,No,;ret=Cancel;rec=A/caller|Yes>ret=Yes;rec=A/stored|No>ret=No;rec=A/stored|', Out, 'ConfirmationDialog_S0_none_nocap_ModOut');
    end;

    [Test]
    [HandlerFunctions('H176')]
    procedure ConfirmationDialog_VL_none_nocap_ModOut()
    begin
        Initialize();
        State := 'ModOut';
        Out := One176('VL', '');
        Out += One176('VL', 'Yes');
        Out += One176('VL', 'No');
        Assert.AreEqual('has=Yes,No,;ret=Cancel;get=A/stored|Yes>ret=Yes;get=A/stored|No>ret=No;get=A/stored|', Out, 'ConfirmationDialog_VL_none_nocap_ModOut');
    end;

    [Test]
    [HandlerFunctions('H177')]
    procedure ConfirmationDialog_SR_none_nocap_FindF()
    begin
        Initialize();
        State := 'FindF';
        Out := One177('SR', '');
        Out += One177('SR', 'Yes');
        Out += One177('SR', 'No');
        Assert.AreEqual('has=Yes,No,;ret=Cancel;rec=A/caller|Yes>ret=Yes;rec=/|No>ret=No;rec=/|', Out, 'ConfirmationDialog_SR_none_nocap_FindF');
    end;

    [Test]
    [HandlerFunctions('H177')]
    procedure ConfirmationDialog_S0_none_nocap_FindF()
    begin
        Initialize();
        State := 'FindF';
        Out := One177('S0', '');
        Out += One177('S0', 'Yes');
        Out += One177('S0', 'No');
        Assert.AreEqual('has=Yes,No,;ret=Cancel;rec=A/caller|Yes>ret=Yes;rec=/|No>ret=No;rec=/|', Out, 'ConfirmationDialog_S0_none_nocap_FindF');
    end;

    [Test]
    [HandlerFunctions('H177')]
    procedure ConfirmationDialog_VL_none_nocap_FindF()
    begin
        Initialize();
        State := 'FindF';
        Out := One177('VL', '');
        Out += One177('VL', 'Yes');
        Out += One177('VL', 'No');
        Assert.AreEqual('has=Yes,No,;ret=Cancel;get=/|Yes>ret=Yes;get=/|No>ret=No;get=/|', Out, 'ConfirmationDialog_VL_none_nocap_FindF');
    end;

    [Test]
    [HandlerFunctions('H178')]
    procedure ConfirmationDialog_V_true_nocap_NewE()
    begin
        Initialize();
        State := 'NewE';
        Out := One178('V', '');
        Out += One178('V', 'Yes');
        Out += One178('V', 'No');
        Assert.AreEqual('new=ok;has=Yes,No,;ret=Cancel;get=/|Yes>new=ok;ret=Yes;get=/|No>new=ok;ret=No;get=/|', Out, 'ConfirmationDialog_V_true_nocap_NewE');
    end;

    [Test]
    procedure ConfirmationDialog_TR_false_noedit_NewE()
    begin
        Initialize();
        State := 'NewE';
        asserterror One179('TR', '');
        Assert.ExpectedError('Server page is already open.');
    end;

    local procedure One176(Form: Text; DoAct: Text) Result: Text
    var
        Row: Record "BA T176";
        Got2: Record "BA T176";
        Pg: Page "BA P176";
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
                    Ret := Page.RunModal(Page::"BA P176", Row);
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
                    HostPage.R176.Lookup();
                    Got += 'field=' + HostPage.R176.Value();
                    HostPage.Close();
                end;
            'SStmt':
                begin
                    Page.RunModal(Page::"BA P176");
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
    procedure H176(var P: TestPage "BA P176")
    var
        I: Integer;
        E: Boolean;
        V: Boolean;
    begin
        ChangeRow(Database::"BA T176");
        if State in ['NewE', 'NewR'] then
            if TryNew176(P) then
                Got += 'new=ok;'
            else
                Got += 'new=!' + GetLastErrorCode() + ';';
        if Act = '' then begin
            Got += 'has=';
            for I := 1 to 4 do
                if TryRead176(P, I, E, V) then
                    AddFound(I, E, V)
                else
                    AddMissing(I);
            Got += ';';
        end else
            if not TryInvoke176(P, Act) then
                Got += 'invoke=!' + GetLastErrorCode() + ';';
    end;

    [TryFunction]
    local procedure TryNew176(var P: TestPage "BA P176")
    begin
        P.New();
    end;

    [TryFunction]
    local procedure TryRead176(var P: TestPage "BA P176"; I: Integer; var E: Boolean; var V: Boolean)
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
    local procedure TryInvoke176(var P: TestPage "BA P176"; Which: Text)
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

    local procedure One177(Form: Text; DoAct: Text) Result: Text
    var
        Row: Record "BA T177";
        Got2: Record "BA T177";
        Pg: Page "BA P177";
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
                    Ret := Page.RunModal(Page::"BA P177", Row);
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
    procedure H177(var P: TestPage "BA P177")
    var
        I: Integer;
        E: Boolean;
        V: Boolean;
    begin
        if Act = '' then begin
            Got += 'has=';
            for I := 1 to 4 do
                if TryRead177(P, I, E, V) then
                    AddFound(I, E, V)
                else
                    AddMissing(I);
            Got += ';';
        end else
            if not TryInvoke177(P, Act) then
                Got += 'invoke=!' + GetLastErrorCode() + ';';
    end;

    [TryFunction]
    local procedure TryRead177(var P: TestPage "BA P177"; I: Integer; var E: Boolean; var V: Boolean)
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
    local procedure TryInvoke177(var P: TestPage "BA P177"; Which: Text)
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

    local procedure One178(Form: Text; DoAct: Text) Result: Text
    var
        Row: Record "BA Row";
        Got2: Record "BA Row";
        Pg: Page "BA P178";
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
    procedure H178(var P: TestPage "BA P178")
    var
        I: Integer;
        E: Boolean;
        V: Boolean;
    begin
        if State in ['NewE', 'NewR'] then
            if TryNew178(P) then
                Got += 'new=ok;'
            else
                Got += 'new=!' + GetLastErrorCode() + ';';
        if Act = '' then begin
            Got += 'has=';
            for I := 1 to 4 do
                if TryRead178(P, I, E, V) then
                    AddFound(I, E, V)
                else
                    AddMissing(I);
            Got += ';';
        end else
            if not TryInvoke178(P, Act) then
                Got += 'invoke=!' + GetLastErrorCode() + ';';
    end;

    [TryFunction]
    local procedure TryNew178(var P: TestPage "BA P178")
    begin
        P.New();
    end;

    [TryFunction]
    local procedure TryRead178(var P: TestPage "BA P178"; I: Integer; var E: Boolean; var V: Boolean)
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
    local procedure TryInvoke178(var P: TestPage "BA P178"; Which: Text)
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

    local procedure One179(Form: Text; DoAct: Text) Result: Text
    var
        Row: Record "BA T179";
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
        HostPage.R179.Lookup();
        Got += 'field=' + HostPage.R179.Value();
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
