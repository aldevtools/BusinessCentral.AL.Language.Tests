// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testaction/testaction-enabled-method
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/page/page-runmodal--method
// Scope: in-scope (Cloud). TestPage in a ModalPageHandler.
// Fixtures used: own tables, pages and test codeunit of this file, the shared row table and host page of
//   LookupActionsCommon.al, Library Assert.
// Probe (values observed on BC 28.5; not observed on BC 27 or 29). Area: which of the built-in OK, Cancel, Yes and No
//   actions a modal page with PageType List has, what Invoke() of each returns, and what the caller's record holds.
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

page 76213 "BA P1"
{
    PageType = List;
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
        CurrPage.LookupMode(false);
    end;
}

table 76200 "BA T2"
{
    DataClassification = SystemMetadata;
    LookupPageId = "BA P2";
    fields
    {
        field(1; "Code"; Code[10]) { }
        field(2; Name; Text[30]) { }
        field(3; Grp; Code[10]) { }
    }
    keys { key(PK; "Code") { Clustered = true; } }
}

page 76214 "BA P2"
{
    PageType = List;
    SourceTable = "BA T2";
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

table 76201 "BA T3"
{
    DataClassification = SystemMetadata;
    LookupPageId = "BA P3";
    fields
    {
        field(1; "Code"; Code[10]) { }
        field(2; Name; Text[30]) { }
        field(3; Grp; Code[10]) { }
    }
    keys { key(PK; "Code") { Clustered = true; } }
}

page 76215 "BA P3"
{
    PageType = List;
    SourceTable = "BA T3";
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

page 76216 "BA P4"
{
    PageType = List;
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

table 76202 "BA T5"
{
    DataClassification = SystemMetadata;
    LookupPageId = "BA P5";
    fields
    {
        field(1; "Code"; Code[10]) { }
        field(2; Name; Text[30]) { }
        field(3; Grp; Code[10]) { }
    }
    keys { key(PK; "Code") { Clustered = true; } }
}

page 76217 "BA P5"
{
    PageType = List;
    SourceTable = "BA T5";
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

codeunit 76200 "BA List Actions 1"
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
    [HandlerFunctions('H1')]
    procedure List_VL_false_none_Empty()
    begin
        Initialize();
        State := 'Empty';
        Out := One1('VL', '');
        Out += One1('VL', 'Cancel');
        Assert.AreEqual('has=Cancel,;ret=LookupCancel;get=/|Cancel>ret=LookupCancel;get=/|', Out, 'List_VL_false_none_Empty');
    end;

    [Test]
    [HandlerFunctions('H2')]
    procedure List_S_none_none_Row()
    begin
        Initialize();
        State := 'Row';
        Out := One2('S', '');
        Out += One2('S', 'OK');
        Out += One2('S', 'Cancel');
        Assert.AreEqual('has=OK,Cancel,;ret=LookupCancel|OK>ret=LookupOK|Cancel>ret=LookupCancel|', Out, 'List_S_none_none_Row');
    end;

    [Test]
    [HandlerFunctions('H2')]
    procedure List_SR_none_none_Empty()
    begin
        Initialize();
        State := 'Empty';
        Out := One2('SR', '');
        Out += One2('SR', 'Cancel');
        Assert.AreEqual('has=Cancel,;ret=LookupCancel;rec=/|Cancel>ret=LookupCancel;rec=/|', Out, 'List_SR_none_none_Empty');
    end;

    [Test]
    [HandlerFunctions('H2')]
    procedure List_SStmt_none_none_Empty()
    begin
        Initialize();
        State := 'Empty';
        Out := One2('SStmt', '');
        Out += One2('SStmt', 'OK');
        Assert.AreEqual('has=OK,;|OK>|', Out, 'List_SStmt_none_none_Empty');
    end;

    [Test]
    [HandlerFunctions('H2')]
    procedure List_S0_none_none_NewE()
    begin
        Initialize();
        State := 'NewE';
        Out := One2('S0', '');
        Out += One2('S0', 'OK');
        Out += One2('S0', 'Cancel');
        Assert.AreEqual('new=ok;has=OK,Cancel,;ret=LookupCancel;rec=/|OK>new=ok;ret=LookupOK;rec=/|Cancel>new=ok;ret=LookupCancel;rec=/|', Out, 'List_S0_none_none_NewE');
    end;

    [Test]
    [HandlerFunctions('H2')]
    procedure List_SRStmt_none_none_NewE()
    begin
        Initialize();
        State := 'NewE';
        Out := One2('SRStmt', '');
        Out += One2('SRStmt', 'OK');
        Assert.AreEqual('new=ok;has=OK,;rec=PRE/caller|OK>new=ok;rec=PRE/caller|', Out, 'List_SRStmt_none_none_NewE');
    end;

    [Test]
    [HandlerFunctions('H2')]
    procedure List_SR_none_none_Del()
    begin
        Initialize();
        State := 'Del';
        Out := One2('SR', '');
        Out += One2('SR', 'OK');
        Out += One2('SR', 'Cancel');
        Assert.AreEqual('has=OK,Cancel,;ret=LookupCancel;rec=A/stored|OK>ret=LookupOK;rec=A/stored|Cancel>ret=LookupCancel;rec=/|', Out, 'List_SR_none_none_Del');
    end;

    [Test]
    [HandlerFunctions('H2')]
    procedure List_S0_none_none_Del()
    begin
        Initialize();
        State := 'Del';
        Out := One2('S0', '');
        Out += One2('S0', 'OK');
        Out += One2('S0', 'Cancel');
        Assert.AreEqual('has=OK,Cancel,;ret=LookupCancel;rec=A/stored|OK>ret=LookupOK;rec=A/stored|Cancel>ret=LookupCancel;rec=/|', Out, 'List_S0_none_none_Del');
    end;

    [Test]
    [HandlerFunctions('H2')]
    procedure List_VL_none_none_Del()
    begin
        Initialize();
        State := 'Del';
        Out := One2('VL', '');
        Out += One2('VL', 'OK');
        Out += One2('VL', 'Cancel');
        Assert.AreEqual('has=OK,Cancel,;ret=LookupCancel;get=A/stored|OK>ret=LookupOK;get=A/stored|Cancel>ret=LookupCancel;get=/|', Out, 'List_VL_none_none_Del');
    end;

    [Test]
    [HandlerFunctions('H2')]
    procedure List_SR_none_none_ModOut()
    begin
        Initialize();
        State := 'ModOut';
        Out := One2('SR', '');
        Out += One2('SR', 'OK');
        Out += One2('SR', 'Cancel');
        Assert.AreEqual('has=OK,Cancel,;ret=LookupCancel;rec=A/stored|OK>ret=LookupOK;rec=A/stored|Cancel>ret=LookupCancel;rec=/|', Out, 'List_SR_none_none_ModOut');
    end;

    [Test]
    [HandlerFunctions('H2')]
    procedure List_S0_none_none_ModOut()
    begin
        Initialize();
        State := 'ModOut';
        Out := One2('S0', '');
        Out += One2('S0', 'OK');
        Out += One2('S0', 'Cancel');
        Assert.AreEqual('has=OK,Cancel,;ret=LookupCancel;rec=A/stored|OK>ret=LookupOK;rec=A/stored|Cancel>ret=LookupCancel;rec=/|', Out, 'List_S0_none_none_ModOut');
    end;

    [Test]
    [HandlerFunctions('H2')]
    procedure List_VL_none_none_ModOut()
    begin
        Initialize();
        State := 'ModOut';
        Out := One2('VL', '');
        Out += One2('VL', 'OK');
        Out += One2('VL', 'Cancel');
        Assert.AreEqual('has=OK,Cancel,;ret=LookupCancel;get=A/stored|OK>ret=LookupOK;get=A/stored|Cancel>ret=LookupCancel;get=/|', Out, 'List_VL_none_none_ModOut');
    end;

    [Test]
    [HandlerFunctions('H3')]
    procedure List_SR_none_none_FindF()
    begin
        Initialize();
        State := 'FindF';
        Out := One3('SR', '');
        Out += One3('SR', 'Cancel');
        Assert.AreEqual('has=Cancel,;ret=LookupCancel;rec=/|Cancel>ret=LookupCancel;rec=/|', Out, 'List_SR_none_none_FindF');
    end;

    [Test]
    [HandlerFunctions('H3')]
    procedure List_S0_none_none_FindF()
    begin
        Initialize();
        State := 'FindF';
        Out := One3('S0', '');
        Out += One3('S0', 'Cancel');
        Assert.AreEqual('has=Cancel,;ret=LookupCancel;rec=/|Cancel>ret=LookupCancel;rec=/|', Out, 'List_S0_none_none_FindF');
    end;

    [Test]
    [HandlerFunctions('H3')]
    procedure List_VL_none_none_FindF()
    begin
        Initialize();
        State := 'FindF';
        Out := One3('VL', '');
        Out += One3('VL', 'Cancel');
        Assert.AreEqual('has=Cancel,;ret=LookupCancel;get=/|Cancel>ret=LookupCancel;get=/|', Out, 'List_VL_none_none_FindF');
    end;

    [Test]
    [HandlerFunctions('H4')]
    procedure List_SRStmt_true_none_NewR()
    begin
        Initialize();
        State := 'NewR';
        Out := One4('SRStmt', '');
        Out += One4('SRStmt', 'OK');
        Assert.AreEqual('new=ok;has=OK,;rec=A/caller|OK>new=ok;rec=A/caller|', Out, 'List_SRStmt_true_none_NewR');
    end;

    [Test]
    [HandlerFunctions('H5')]
    procedure List_S0_false_plain_NewR()
    begin
        Initialize();
        State := 'NewR';
        Out := One5('S0', '');
        Out += One5('S0', 'OK');
        Out += One5('S0', 'Cancel');
        Assert.AreEqual('new=ok;has=OK,Cancel,;ret=LookupCancel;rec=/|OK>new=ok;ret=LookupOK;rec=/|Cancel>new=ok;ret=LookupCancel;rec=/|', Out, 'List_S0_false_plain_NewR');
    end;

    local procedure One1(Form: Text; DoAct: Text) Result: Text
    var
        Row: Record "BA Row";
        Got2: Record "BA Row";
        Pg: Page "BA P1";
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
    procedure H1(var P: TestPage "BA P1")
    var
        I: Integer;
        E: Boolean;
        V: Boolean;
    begin
        if Act = '' then begin
            Got += 'has=';
            for I := 1 to 4 do
                if TryRead1(P, I, E, V) then
                    AddFound(I, E, V)
                else
                    AddMissing(I);
            Got += ';';
        end else
            if not TryInvoke1(P, Act) then
                Got += 'invoke=!' + GetLastErrorCode() + ';';
    end;

    [TryFunction]
    local procedure TryRead1(var P: TestPage "BA P1"; I: Integer; var E: Boolean; var V: Boolean)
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
    local procedure TryInvoke1(var P: TestPage "BA P1"; Which: Text)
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

    local procedure One2(Form: Text; DoAct: Text) Result: Text
    var
        Row: Record "BA T2";
        Got2: Record "BA T2";
        Pg: Page "BA P2";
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
                    Ret := Page.RunModal(Page::"BA P2");
                    Got += 'ret=' + Format(Ret);
                end;
            'SR':
                begin
                    Ret := Page.RunModal(Page::"BA P2", Row);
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
                    Page.RunModal(Page::"BA P2");
                end;
            'SRStmt':
                begin
                    Page.RunModal(Page::"BA P2", Row);
                    Got += 'rec=' + Row."Code" + '/' + Row.Name;
                end;
        end;
        Result += Got + '|';
    end;

    [ModalPageHandler]
    procedure H2(var P: TestPage "BA P2")
    var
        I: Integer;
        E: Boolean;
        V: Boolean;
    begin
        ChangeRow(Database::"BA T2");
        if State in ['NewE', 'NewR'] then
            if TryNew2(P) then
                Got += 'new=ok;'
            else
                Got += 'new=!' + GetLastErrorCode() + ';';
        if Act = '' then begin
            Got += 'has=';
            for I := 1 to 4 do
                if TryRead2(P, I, E, V) then
                    AddFound(I, E, V)
                else
                    AddMissing(I);
            Got += ';';
        end else
            if not TryInvoke2(P, Act) then
                Got += 'invoke=!' + GetLastErrorCode() + ';';
    end;

    [TryFunction]
    local procedure TryNew2(var P: TestPage "BA P2")
    begin
        P.New();
    end;

    [TryFunction]
    local procedure TryRead2(var P: TestPage "BA P2"; I: Integer; var E: Boolean; var V: Boolean)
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
    local procedure TryInvoke2(var P: TestPage "BA P2"; Which: Text)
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

    local procedure One3(Form: Text; DoAct: Text) Result: Text
    var
        Row: Record "BA T3";
        Got2: Record "BA T3";
        Pg: Page "BA P3";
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
                    Ret := Page.RunModal(Page::"BA P3", Row);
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
    procedure H3(var P: TestPage "BA P3")
    var
        I: Integer;
        E: Boolean;
        V: Boolean;
    begin
        if Act = '' then begin
            Got += 'has=';
            for I := 1 to 4 do
                if TryRead3(P, I, E, V) then
                    AddFound(I, E, V)
                else
                    AddMissing(I);
            Got += ';';
        end else
            if not TryInvoke3(P, Act) then
                Got += 'invoke=!' + GetLastErrorCode() + ';';
    end;

    [TryFunction]
    local procedure TryRead3(var P: TestPage "BA P3"; I: Integer; var E: Boolean; var V: Boolean)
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
    local procedure TryInvoke3(var P: TestPage "BA P3"; Which: Text)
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

    local procedure One4(Form: Text; DoAct: Text) Result: Text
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
        Page.RunModal(Page::"BA P4", Row);
        Got += 'rec=' + Row."Code" + '/' + Row.Name;
        Result += Got + '|';
    end;

    [ModalPageHandler]
    procedure H4(var P: TestPage "BA P4")
    var
        I: Integer;
        E: Boolean;
        V: Boolean;
    begin
        if State in ['NewE', 'NewR'] then
            if TryNew4(P) then
                Got += 'new=ok;'
            else
                Got += 'new=!' + GetLastErrorCode() + ';';
        if Act = '' then begin
            Got += 'has=';
            for I := 1 to 4 do
                if TryRead4(P, I, E, V) then
                    AddFound(I, E, V)
                else
                    AddMissing(I);
            Got += ';';
        end else
            if not TryInvoke4(P, Act) then
                Got += 'invoke=!' + GetLastErrorCode() + ';';
    end;

    [TryFunction]
    local procedure TryNew4(var P: TestPage "BA P4")
    begin
        P.New();
    end;

    [TryFunction]
    local procedure TryRead4(var P: TestPage "BA P4"; I: Integer; var E: Boolean; var V: Boolean)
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
    local procedure TryInvoke4(var P: TestPage "BA P4"; Which: Text)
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

    local procedure One5(Form: Text; DoAct: Text) Result: Text
    var
        Row: Record "BA T5";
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
        Ret := Page.RunModal(0, Row);
        Got += 'ret=' + Format(Ret) + ';rec=' + Row."Code" + '/' + Row.Name;
        Result += Got + '|';
    end;

    [ModalPageHandler]
    procedure H5(var P: TestPage "BA P5")
    var
        I: Integer;
        E: Boolean;
        V: Boolean;
    begin
        if State in ['NewE', 'NewR'] then
            if TryNew5(P) then
                Got += 'new=ok;'
            else
                Got += 'new=!' + GetLastErrorCode() + ';';
        if Act = '' then begin
            Got += 'has=';
            for I := 1 to 4 do
                if TryRead5(P, I, E, V) then
                    AddFound(I, E, V)
                else
                    AddMissing(I);
            Got += ';';
        end else
            if not TryInvoke5(P, Act) then
                Got += 'invoke=!' + GetLastErrorCode() + ';';
    end;

    [TryFunction]
    local procedure TryNew5(var P: TestPage "BA P5")
    begin
        P.New();
    end;

    [TryFunction]
    local procedure TryRead5(var P: TestPage "BA P5"; I: Integer; var E: Boolean; var V: Boolean)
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
    local procedure TryInvoke5(var P: TestPage "BA P5"; Which: Text)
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
