// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testaction/testaction-enabled-method
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/page/page-runmodal--method
// Scope: in-scope (Cloud). TestPage in a ModalPageHandler.
// Fixtures used: own tables, pages and test codeunit of this file, the shared row table and host page of
//   LookupActionsCommon.al, Library Assert.
// Probe (values observed on BC 28.5; not observed on BC 27 or 29). Area: which of the built-in OK, Cancel, Yes and No
//   actions a modal page with PageType Worksheet has, what Invoke() of each returns, and what the caller's record holds.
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

table 76273 "BA T107"
{
    DataClassification = SystemMetadata;
    LookupPageId = "BA P107";
    fields
    {
        field(1; "Code"; Code[10]) { }
        field(2; Name; Text[30]) { }
        field(3; Grp; Code[10]) { }
    }
    keys { key(PK; "Code") { Clustered = true; } }
}

page 76328 "BA P107"
{
    PageType = Worksheet;
    SourceTable = "BA T107";
    SourceTableView = where(Grp = const('A'));
    ApplicationArea = All;
    layout
    {
        area(Content)
        {
            group(G) { field("Code"; Rec."Code") { ApplicationArea = All; } field(Name; Rec.Name) { ApplicationArea = All; } }
        }
    }
    trigger OnOpenPage()
    begin
        CurrPage.LookupMode(false);
    end;
}

table 76274 "BA T108"
{
    DataClassification = SystemMetadata;
    LookupPageId = "BA P108";
    fields
    {
        field(1; "Code"; Code[10]) { }
        field(2; Name; Text[30]) { }
        field(3; Grp; Code[10]) { }
    }
    keys { key(PK; "Code") { Clustered = true; } }
}

page 76329 "BA P108"
{
    PageType = Worksheet;
    SourceTable = "BA T108";
    SourceTableView = where(Grp = const('A'));
    ApplicationArea = All;
    layout
    {
        area(Content)
        {
            group(G) { field("Code"; Rec."Code") { ApplicationArea = All; } field(Name; Rec.Name) { ApplicationArea = All; } }
        }
    }
}

table 76275 "BA T109"
{
    DataClassification = SystemMetadata;
    LookupPageId = "BA P109";
    fields
    {
        field(1; "Code"; Code[10]) { }
        field(2; Name; Text[30]) { }
        field(3; Grp; Code[10]) { }
    }
    keys { key(PK; "Code") { Clustered = true; } }
}

page 76330 "BA P109"
{
    PageType = Worksheet;
    SourceTable = "BA T109";
    SourceTableView = where(Grp = const('A'));
    ApplicationArea = All;
    layout
    {
        area(Content)
        {
            group(G) { field("Code"; Rec."Code") { ApplicationArea = All; } field(Name; Rec.Name) { ApplicationArea = All; } }
        }
    }
    trigger OnFindRecord(Which: Text): Boolean
    begin
        exit(false);
    end;
}

page 76331 "BA P110"
{
    PageType = Worksheet;
    SourceTable = "BA Row";
    SourceTableView = where(Grp = const('A'));
    ApplicationArea = All;
    layout
    {
        area(Content)
        {
            group(G) { field("Code"; Rec."Code") { ApplicationArea = All; } field(Name; Rec.Name) { ApplicationArea = All; } }
        }
    }
    trigger OnOpenPage()
    begin
        CurrPage.LookupMode(true);
    end;
}

page 76337 "BA P111"
{
    PageType = Worksheet;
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
        CurrPage.LookupMode(false);
    end;
}

codeunit 76383 "BA Worksheet Actions 1"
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
    [HandlerFunctions('H107')]
    procedure Worksheet_TR_false_none_Empty()
    begin
        Initialize();
        State := 'Empty';
        Out := One107('TR', '');
        Out += One107('TR', 'Cancel');
        Assert.AreEqual('has=Cancel,;field=|Cancel>field=|', Out, 'Worksheet_TR_false_none_Empty');
    end;

    [Test]
    [HandlerFunctions('H108')]
    procedure Worksheet_SR_none_none_Row()
    begin
        Initialize();
        State := 'Row';
        Out := One108('SR', '');
        Out += One108('SR', 'OK');
        Out += One108('SR', 'Cancel');
        Assert.AreEqual('has=OK,Cancel,;ret=LookupCancel;rec=A/stored|OK>ret=LookupOK;rec=A/stored|Cancel>ret=LookupCancel;rec=A/stored|', Out, 'Worksheet_SR_none_none_Row');
    end;

    [Test]
    [HandlerFunctions('H108')]
    procedure Worksheet_TR_none_none_Empty()
    begin
        Initialize();
        State := 'Empty';
        Out := One108('TR', '');
        Out += One108('TR', 'Cancel');
        Assert.AreEqual('has=Cancel,;field=|Cancel>field=|', Out, 'Worksheet_TR_none_none_Empty');
    end;

    [Test]
    [HandlerFunctions('H108')]
    procedure Worksheet_SStmt_none_none_Empty()
    begin
        Initialize();
        State := 'Empty';
        Out := One108('SStmt', '');
        Out += One108('SStmt', 'OK');
        Assert.AreEqual('has=OK,;|OK>|', Out, 'Worksheet_SStmt_none_none_Empty');
    end;

    [Test]
    [HandlerFunctions('H108')]
    procedure Worksheet_S_none_none_NewE()
    begin
        Initialize();
        State := 'NewE';
        Out := One108('S', '');
        Out += One108('S', 'OK');
        Out += One108('S', 'Cancel');
        Assert.AreEqual('new=ok;has=OK,Cancel,;ret=LookupCancel|OK>new=ok;ret=LookupOK|Cancel>new=ok;ret=LookupCancel|', Out, 'Worksheet_S_none_none_NewE');
    end;

    [Test]
    [HandlerFunctions('H108')]
    procedure Worksheet_SRStmt_none_none_NewE()
    begin
        Initialize();
        State := 'NewE';
        Out := One108('SRStmt', '');
        Out += One108('SRStmt', 'OK');
        Assert.AreEqual('new=ok;has=OK,;rec=PRE/caller|OK>new=ok;rec=PRE/caller|', Out, 'Worksheet_SRStmt_none_none_NewE');
    end;

    [Test]
    [HandlerFunctions('H108')]
    procedure Worksheet_SR_none_none_Del()
    begin
        Initialize();
        State := 'Del';
        Out := One108('SR', '');
        Out += One108('SR', 'OK');
        Out += One108('SR', 'Cancel');
        Assert.AreEqual('has=OK,Cancel,;ret=LookupCancel;rec=A/stored|OK>ret=LookupOK;rec=A/stored|Cancel>ret=LookupCancel;rec=/|', Out, 'Worksheet_SR_none_none_Del');
    end;

    [Test]
    [HandlerFunctions('H108')]
    procedure Worksheet_S0_none_none_Del()
    begin
        Initialize();
        State := 'Del';
        Out := One108('S0', '');
        Out += One108('S0', 'OK');
        Out += One108('S0', 'Cancel');
        Assert.AreEqual('has=OK,Cancel,;ret=LookupCancel;rec=A/stored|OK>ret=LookupOK;rec=A/stored|Cancel>ret=LookupCancel;rec=/|', Out, 'Worksheet_S0_none_none_Del');
    end;

    [Test]
    [HandlerFunctions('H108')]
    procedure Worksheet_VL_none_none_Del()
    begin
        Initialize();
        State := 'Del';
        Out := One108('VL', '');
        Out += One108('VL', 'OK');
        Out += One108('VL', 'Cancel');
        Assert.AreEqual('has=OK,Cancel,;ret=LookupCancel;get=A/stored|OK>ret=LookupOK;get=A/stored|Cancel>ret=LookupCancel;get=/|', Out, 'Worksheet_VL_none_none_Del');
    end;

    [Test]
    [HandlerFunctions('H108')]
    procedure Worksheet_SR_none_none_ModOut()
    begin
        Initialize();
        State := 'ModOut';
        Out := One108('SR', '');
        Out += One108('SR', 'OK');
        Out += One108('SR', 'Cancel');
        Assert.AreEqual('has=OK,Cancel,;ret=LookupCancel;rec=A/stored|OK>ret=LookupOK;rec=A/stored|Cancel>ret=LookupCancel;rec=/|', Out, 'Worksheet_SR_none_none_ModOut');
    end;

    [Test]
    [HandlerFunctions('H108')]
    procedure Worksheet_S0_none_none_ModOut()
    begin
        Initialize();
        State := 'ModOut';
        Out := One108('S0', '');
        Out += One108('S0', 'OK');
        Out += One108('S0', 'Cancel');
        Assert.AreEqual('has=OK,Cancel,;ret=LookupCancel;rec=A/stored|OK>ret=LookupOK;rec=A/stored|Cancel>ret=LookupCancel;rec=/|', Out, 'Worksheet_S0_none_none_ModOut');
    end;

    [Test]
    [HandlerFunctions('H108')]
    procedure Worksheet_VL_none_none_ModOut()
    begin
        Initialize();
        State := 'ModOut';
        Out := One108('VL', '');
        Out += One108('VL', 'OK');
        Out += One108('VL', 'Cancel');
        Assert.AreEqual('has=OK,Cancel,;ret=LookupCancel;get=A/stored|OK>ret=LookupOK;get=A/stored|Cancel>ret=LookupCancel;get=/|', Out, 'Worksheet_VL_none_none_ModOut');
    end;

    [Test]
    [HandlerFunctions('H108')]
    procedure Worksheet_SStmt_none_none_ModOut()
    begin
        Initialize();
        State := 'ModOut';
        Out := One108('SStmt', '');
        Out += One108('SStmt', 'OK');
        Assert.AreEqual('has=OK,;|OK>|', Out, 'Worksheet_SStmt_none_none_ModOut');
    end;

    [Test]
    [HandlerFunctions('H109')]
    procedure Worksheet_SR_none_none_FindF()
    begin
        Initialize();
        State := 'FindF';
        Out := One109('SR', '');
        Out += One109('SR', 'Cancel');
        Assert.AreEqual('has=Cancel,;ret=LookupCancel;rec=/|Cancel>ret=LookupCancel;rec=/|', Out, 'Worksheet_SR_none_none_FindF');
    end;

    [Test]
    [HandlerFunctions('H109')]
    procedure Worksheet_S0_none_none_FindF()
    begin
        Initialize();
        State := 'FindF';
        Out := One109('S0', '');
        Out += One109('S0', 'Cancel');
        Assert.AreEqual('has=Cancel,;ret=LookupCancel;rec=/|Cancel>ret=LookupCancel;rec=/|', Out, 'Worksheet_S0_none_none_FindF');
    end;

    [Test]
    [HandlerFunctions('H109')]
    procedure Worksheet_VL_none_none_FindF()
    begin
        Initialize();
        State := 'FindF';
        Out := One109('VL', '');
        Out += One109('VL', 'Cancel');
        Assert.AreEqual('has=Cancel,;ret=LookupCancel;get=/|Cancel>ret=LookupCancel;get=/|', Out, 'Worksheet_VL_none_none_FindF');
    end;

    [Test]
    [HandlerFunctions('H110')]
    procedure Worksheet_SStmt_true_none_NewR()
    begin
        Initialize();
        State := 'NewR';
        Out := One110('SStmt', '');
        Out += One110('SStmt', 'OK');
        Assert.AreEqual('new=ok;has=OK,;|OK>new=ok;|', Out, 'Worksheet_SStmt_true_none_NewR');
    end;

    [Test]
    [HandlerFunctions('H111')]
    procedure Worksheet_VL_false_plain_NewR()
    begin
        Initialize();
        State := 'NewR';
        Out := One111('VL', '');
        Out += One111('VL', 'OK');
        Out += One111('VL', 'Cancel');
        Assert.AreEqual('new=ok;has=OK,Cancel,;ret=LookupCancel;get=/|OK>new=ok;ret=LookupOK;get=/|Cancel>new=ok;ret=LookupCancel;get=/|', Out, 'Worksheet_VL_false_plain_NewR');
    end;

    local procedure One107(Form: Text; DoAct: Text) Result: Text
    var
        Row: Record "BA T107";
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
        HostPage.R107.Lookup();
        Got += 'field=' + HostPage.R107.Value();
        HostPage.Close();
        Result += Got + '|';
    end;

    [ModalPageHandler]
    procedure H107(var P: TestPage "BA P107")
    var
        I: Integer;
        E: Boolean;
        V: Boolean;
    begin
        if Act = '' then begin
            Got += 'has=';
            for I := 1 to 4 do
                if TryRead107(P, I, E, V) then
                    AddFound(I, E, V)
                else
                    AddMissing(I);
            Got += ';';
        end else
            if not TryInvoke107(P, Act) then
                Got += 'invoke=!' + GetLastErrorCode() + ';';
    end;

    [TryFunction]
    local procedure TryRead107(var P: TestPage "BA P107"; I: Integer; var E: Boolean; var V: Boolean)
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
    local procedure TryInvoke107(var P: TestPage "BA P107"; Which: Text)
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

    local procedure One108(Form: Text; DoAct: Text) Result: Text
    var
        Row: Record "BA T108";
        Got2: Record "BA T108";
        Pg: Page "BA P108";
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
            'S':
                begin
                    Ret := Page.RunModal(Page::"BA P108");
                    Got += 'ret=' + Format(Ret);
                end;
            'SR':
                begin
                    Ret := Page.RunModal(Page::"BA P108", Row);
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
                    HostPage.R108.Lookup();
                    Got += 'field=' + HostPage.R108.Value();
                    HostPage.Close();
                end;
            'SStmt':
                begin
                    Page.RunModal(Page::"BA P108");
                end;
            'SRStmt':
                begin
                    Page.RunModal(Page::"BA P108", Row);
                    Got += 'rec=' + Row."Code" + '/' + Row.Name;
                end;
        end;
        Result += Got + '|';
    end;

    [ModalPageHandler]
    procedure H108(var P: TestPage "BA P108")
    var
        I: Integer;
        E: Boolean;
        V: Boolean;
    begin
        ChangeRow(Database::"BA T108");
        if State in ['NewE', 'NewR'] then
            if TryNew108(P) then
                Got += 'new=ok;'
            else
                Got += 'new=!' + GetLastErrorCode() + ';';
        if Act = '' then begin
            Got += 'has=';
            for I := 1 to 4 do
                if TryRead108(P, I, E, V) then
                    AddFound(I, E, V)
                else
                    AddMissing(I);
            Got += ';';
        end else
            if not TryInvoke108(P, Act) then
                Got += 'invoke=!' + GetLastErrorCode() + ';';
    end;

    [TryFunction]
    local procedure TryNew108(var P: TestPage "BA P108")
    begin
        P.New();
    end;

    [TryFunction]
    local procedure TryRead108(var P: TestPage "BA P108"; I: Integer; var E: Boolean; var V: Boolean)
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
    local procedure TryInvoke108(var P: TestPage "BA P108"; Which: Text)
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

    local procedure One109(Form: Text; DoAct: Text) Result: Text
    var
        Row: Record "BA T109";
        Got2: Record "BA T109";
        Pg: Page "BA P109";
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
                    Ret := Page.RunModal(Page::"BA P109", Row);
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
    procedure H109(var P: TestPage "BA P109")
    var
        I: Integer;
        E: Boolean;
        V: Boolean;
    begin
        if Act = '' then begin
            Got += 'has=';
            for I := 1 to 4 do
                if TryRead109(P, I, E, V) then
                    AddFound(I, E, V)
                else
                    AddMissing(I);
            Got += ';';
        end else
            if not TryInvoke109(P, Act) then
                Got += 'invoke=!' + GetLastErrorCode() + ';';
    end;

    [TryFunction]
    local procedure TryRead109(var P: TestPage "BA P109"; I: Integer; var E: Boolean; var V: Boolean)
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
    local procedure TryInvoke109(var P: TestPage "BA P109"; Which: Text)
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

    local procedure One110(Form: Text; DoAct: Text) Result: Text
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
        Page.RunModal(Page::"BA P110");
        Result += Got + '|';
    end;

    [ModalPageHandler]
    procedure H110(var P: TestPage "BA P110")
    var
        I: Integer;
        E: Boolean;
        V: Boolean;
    begin
        if State in ['NewE', 'NewR'] then
            if TryNew110(P) then
                Got += 'new=ok;'
            else
                Got += 'new=!' + GetLastErrorCode() + ';';
        if Act = '' then begin
            Got += 'has=';
            for I := 1 to 4 do
                if TryRead110(P, I, E, V) then
                    AddFound(I, E, V)
                else
                    AddMissing(I);
            Got += ';';
        end else
            if not TryInvoke110(P, Act) then
                Got += 'invoke=!' + GetLastErrorCode() + ';';
    end;

    [TryFunction]
    local procedure TryNew110(var P: TestPage "BA P110")
    begin
        P.New();
    end;

    [TryFunction]
    local procedure TryRead110(var P: TestPage "BA P110"; I: Integer; var E: Boolean; var V: Boolean)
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
    local procedure TryInvoke110(var P: TestPage "BA P110"; Which: Text)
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

    local procedure One111(Form: Text; DoAct: Text) Result: Text
    var
        Row: Record "BA Row";
        Got2: Record "BA Row";
        Pg: Page "BA P111";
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
        Pg.LookupMode(true);
        Ret := Pg.RunModal();
        Pg.GetRecord(Got2);
        Got += 'ret=' + Format(Ret) + ';get=' + Got2."Code" + '/' + Got2.Name;
        Result += Got + '|';
    end;

    [ModalPageHandler]
    procedure H111(var P: TestPage "BA P111")
    var
        I: Integer;
        E: Boolean;
        V: Boolean;
    begin
        if State in ['NewE', 'NewR'] then
            if TryNew111(P) then
                Got += 'new=ok;'
            else
                Got += 'new=!' + GetLastErrorCode() + ';';
        if Act = '' then begin
            Got += 'has=';
            for I := 1 to 4 do
                if TryRead111(P, I, E, V) then
                    AddFound(I, E, V)
                else
                    AddMissing(I);
            Got += ';';
        end else
            if not TryInvoke111(P, Act) then
                Got += 'invoke=!' + GetLastErrorCode() + ';';
    end;

    [TryFunction]
    local procedure TryNew111(var P: TestPage "BA P111")
    begin
        P.New();
    end;

    [TryFunction]
    local procedure TryRead111(var P: TestPage "BA P111"; I: Integer; var E: Boolean; var V: Boolean)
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
    local procedure TryInvoke111(var P: TestPage "BA P111"; Which: Text)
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
