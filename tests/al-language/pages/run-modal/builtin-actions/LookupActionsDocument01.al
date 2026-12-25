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

table 76233 "BA T55"
{
    DataClassification = SystemMetadata;
    LookupPageId = "BA P55";
    fields
    {
        field(1; "Code"; Code[10]) { }
        field(2; Name; Text[30]) { }
        field(3; Grp; Code[10]) { }
    }
    keys { key(PK; "Code") { Clustered = true; } }
}

page 76269 "BA P55"
{
    PageType = Document;
    SourceTable = "BA T55";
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

table 76234 "BA T56"
{
    DataClassification = SystemMetadata;
    LookupPageId = "BA P56";
    fields
    {
        field(1; "Code"; Code[10]) { }
        field(2; Name; Text[30]) { }
        field(3; Grp; Code[10]) { }
    }
    keys { key(PK; "Code") { Clustered = true; } }
}

page 76270 "BA P56"
{
    PageType = Document;
    SourceTable = "BA T56";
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

table 76235 "BA T57"
{
    DataClassification = SystemMetadata;
    LookupPageId = "BA P57";
    fields
    {
        field(1; "Code"; Code[10]) { }
        field(2; Name; Text[30]) { }
        field(3; Grp; Code[10]) { }
    }
    keys { key(PK; "Code") { Clustered = true; } }
}

page 76271 "BA P57"
{
    PageType = Document;
    SourceTable = "BA T57";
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

page 76272 "BA P58"
{
    PageType = Document;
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

codeunit 76268 "BA Document Actions 1"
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
    [HandlerFunctions('H55')]
    procedure Document_S_false_none_NewR()
    begin
        Initialize();
        State := 'NewR';
        Out := One55('S', '');
        Out += One55('S', 'OK');
        Out += One55('S', 'Cancel');
        Assert.AreEqual('new=ok;has=OK,Cancel,;ret=LookupCancel|OK>new=ok;ret=LookupOK|Cancel>new=ok;ret=LookupCancel|', Out, 'Document_S_false_none_NewR');
    end;

    [Test]
    [HandlerFunctions('H55')]
    procedure Document_TR_false_none_ModOut()
    begin
        Initialize();
        State := 'ModOut';
        Out := One55('TR', '');
        Out += One55('TR', 'OK');
        Out += One55('TR', 'Cancel');
        Assert.AreEqual('has=OK,Cancel,;field=A|OK>field=A|Cancel>field=|', Out, 'Document_TR_false_none_ModOut');
    end;

    [Test]
    [HandlerFunctions('H56')]
    procedure Document_S_none_none_Empty()
    begin
        Initialize();
        State := 'Empty';
        Out := One56('S', '');
        Out += One56('S', 'Cancel');
        Assert.AreEqual('has=Cancel,;ret=LookupCancel|Cancel>ret=LookupCancel|', Out, 'Document_S_none_none_Empty');
    end;

    [Test]
    [HandlerFunctions('H56')]
    procedure Document_SStmt_none_none_Empty()
    begin
        Initialize();
        State := 'Empty';
        Out := One56('SStmt', '');
        Out += One56('SStmt', 'OK');
        Assert.AreEqual('has=OK,;|OK>|', Out, 'Document_SStmt_none_none_Empty');
    end;

    [Test]
    [HandlerFunctions('H56')]
    procedure Document_S0_none_none_NewE()
    begin
        Initialize();
        State := 'NewE';
        Out := One56('S0', '');
        Out += One56('S0', 'OK');
        Out += One56('S0', 'Cancel');
        Assert.AreEqual('new=ok;has=OK,Cancel,;ret=LookupCancel;rec=/|OK>new=ok;ret=LookupOK;rec=/|Cancel>new=ok;ret=LookupCancel;rec=/|', Out, 'Document_S0_none_none_NewE');
    end;

    [Test]
    [HandlerFunctions('H56')]
    procedure Document_SRStmt_none_none_NewE()
    begin
        Initialize();
        State := 'NewE';
        Out := One56('SRStmt', '');
        Out += One56('SRStmt', 'OK');
        Assert.AreEqual('new=ok;has=OK,;rec=PRE/caller|OK>new=ok;rec=PRE/caller|', Out, 'Document_SRStmt_none_none_NewE');
    end;

    [Test]
    [HandlerFunctions('H56')]
    procedure Document_SR_none_none_Del()
    begin
        Initialize();
        State := 'Del';
        Out := One56('SR', '');
        Out += One56('SR', 'OK');
        Out += One56('SR', 'Cancel');
        Assert.AreEqual('has=OK,Cancel,;ret=LookupCancel;rec=A/stored|OK>ret=LookupOK;rec=A/stored|Cancel>ret=LookupCancel;rec=/|', Out, 'Document_SR_none_none_Del');
    end;

    [Test]
    [HandlerFunctions('H56')]
    procedure Document_S0_none_none_Del()
    begin
        Initialize();
        State := 'Del';
        Out := One56('S0', '');
        Out += One56('S0', 'OK');
        Out += One56('S0', 'Cancel');
        Assert.AreEqual('has=OK,Cancel,;ret=LookupCancel;rec=A/stored|OK>ret=LookupOK;rec=A/stored|Cancel>ret=LookupCancel;rec=/|', Out, 'Document_S0_none_none_Del');
    end;

    [Test]
    [HandlerFunctions('H56')]
    procedure Document_VL_none_none_Del()
    begin
        Initialize();
        State := 'Del';
        Out := One56('VL', '');
        Out += One56('VL', 'OK');
        Out += One56('VL', 'Cancel');
        Assert.AreEqual('has=OK,Cancel,;ret=LookupCancel;get=A/stored|OK>ret=LookupOK;get=A/stored|Cancel>ret=LookupCancel;get=/|', Out, 'Document_VL_none_none_Del');
    end;

    [Test]
    [HandlerFunctions('H56')]
    procedure Document_SR_none_none_ModOut()
    begin
        Initialize();
        State := 'ModOut';
        Out := One56('SR', '');
        Out += One56('SR', 'OK');
        Out += One56('SR', 'Cancel');
        Assert.AreEqual('has=OK,Cancel,;ret=LookupCancel;rec=A/stored|OK>ret=LookupOK;rec=A/stored|Cancel>ret=LookupCancel;rec=A/stored|', Out, 'Document_SR_none_none_ModOut');
    end;

    [Test]
    [HandlerFunctions('H56')]
    procedure Document_S0_none_none_ModOut()
    begin
        Initialize();
        State := 'ModOut';
        Out := One56('S0', '');
        Out += One56('S0', 'OK');
        Out += One56('S0', 'Cancel');
        Assert.AreEqual('has=OK,Cancel,;ret=LookupCancel;rec=A/stored|OK>ret=LookupOK;rec=A/stored|Cancel>ret=LookupCancel;rec=A/stored|', Out, 'Document_S0_none_none_ModOut');
    end;

    [Test]
    [HandlerFunctions('H56')]
    procedure Document_VL_none_none_ModOut()
    begin
        Initialize();
        State := 'ModOut';
        Out := One56('VL', '');
        Out += One56('VL', 'OK');
        Out += One56('VL', 'Cancel');
        Assert.AreEqual('has=OK,Cancel,;ret=LookupCancel;get=A/stored|OK>ret=LookupOK;get=A/stored|Cancel>ret=LookupCancel;get=/|', Out, 'Document_VL_none_none_ModOut');
    end;

    [Test]
    [HandlerFunctions('H57')]
    procedure Document_SR_none_none_FindF()
    begin
        Initialize();
        State := 'FindF';
        Out := One57('SR', '');
        Out += One57('SR', 'Cancel');
        Assert.AreEqual('has=Cancel,;ret=LookupCancel;rec=A/stored|Cancel>ret=LookupCancel;rec=A/stored|', Out, 'Document_SR_none_none_FindF');
    end;

    [Test]
    [HandlerFunctions('H57')]
    procedure Document_S0_none_none_FindF()
    begin
        Initialize();
        State := 'FindF';
        Out := One57('S0', '');
        Out += One57('S0', 'Cancel');
        Assert.AreEqual('has=Cancel,;ret=LookupCancel;rec=A/stored|Cancel>ret=LookupCancel;rec=A/stored|', Out, 'Document_S0_none_none_FindF');
    end;

    [Test]
    [HandlerFunctions('H57')]
    procedure Document_VL_none_none_FindF()
    begin
        Initialize();
        State := 'FindF';
        Out := One57('VL', '');
        Out += One57('VL', 'Cancel');
        Assert.AreEqual('has=Cancel,;ret=LookupCancel;get=/|Cancel>ret=LookupCancel;get=/|', Out, 'Document_VL_none_none_FindF');
    end;

    [Test]
    [HandlerFunctions('H58')]
    procedure Document_V_true_none_Row()
    begin
        Initialize();
        State := 'Row';
        Out := One58('V', '');
        Out += One58('V', 'OK');
        Assert.AreEqual('has=OK,;ret=OK;get=A/stored|OK>ret=OK;get=A/stored|', Out, 'Document_V_true_none_Row');
    end;

    [Test]
    [HandlerFunctions('H58')]
    procedure Document_SStmt_true_none_ModOut()
    begin
        Initialize();
        State := 'ModOut';
        Out := One58('SStmt', '');
        Out += One58('SStmt', 'OK');
        Assert.AreEqual('has=OK,;|OK>|', Out, 'Document_SStmt_true_none_ModOut');
    end;

    local procedure One55(Form: Text; DoAct: Text) Result: Text
    var
        Row: Record "BA T55";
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
        Act := DoAct;
        Got := '';
        if Act <> '' then
            Result := Act + '>';
        case Form of
            'S':
                begin
                    Ret := Page.RunModal(Page::"BA P55");
                    Got += 'ret=' + Format(Ret);
                end;
            'TR':
                begin
                    Host.DeleteAll();
                    Host.Insert();
                    Commit();
                    HostPage.OpenEdit();
                    HostPage.R55.Lookup();
                    Got += 'field=' + HostPage.R55.Value();
                    HostPage.Close();
                end;
        end;
        Result += Got + '|';
    end;

    [ModalPageHandler]
    procedure H55(var P: TestPage "BA P55")
    var
        I: Integer;
        E: Boolean;
        V: Boolean;
    begin
        ChangeRow(Database::"BA T55");
        if State in ['NewE', 'NewR'] then
            if TryNew55(P) then
                Got += 'new=ok;'
            else
                Got += 'new=!' + GetLastErrorCode() + ';';
        if Act = '' then begin
            Got += 'has=';
            for I := 1 to 4 do
                if TryRead55(P, I, E, V) then
                    AddFound(I, E, V)
                else
                    AddMissing(I);
            Got += ';';
        end else
            if not TryInvoke55(P, Act) then
                Got += 'invoke=!' + GetLastErrorCode() + ';';
    end;

    [TryFunction]
    local procedure TryNew55(var P: TestPage "BA P55")
    begin
        P.New();
    end;

    [TryFunction]
    local procedure TryRead55(var P: TestPage "BA P55"; I: Integer; var E: Boolean; var V: Boolean)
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
    local procedure TryInvoke55(var P: TestPage "BA P55"; Which: Text)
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

    local procedure One56(Form: Text; DoAct: Text) Result: Text
    var
        Row: Record "BA T56";
        Got2: Record "BA T56";
        Pg: Page "BA P56";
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
                    Ret := Page.RunModal(Page::"BA P56");
                    Got += 'ret=' + Format(Ret);
                end;
            'SR':
                begin
                    Ret := Page.RunModal(Page::"BA P56", Row);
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
                    Page.RunModal(Page::"BA P56");
                end;
            'SRStmt':
                begin
                    Page.RunModal(Page::"BA P56", Row);
                    Got += 'rec=' + Row."Code" + '/' + Row.Name;
                end;
        end;
        Result += Got + '|';
    end;

    [ModalPageHandler]
    procedure H56(var P: TestPage "BA P56")
    var
        I: Integer;
        E: Boolean;
        V: Boolean;
    begin
        ChangeRow(Database::"BA T56");
        if State in ['NewE', 'NewR'] then
            if TryNew56(P) then
                Got += 'new=ok;'
            else
                Got += 'new=!' + GetLastErrorCode() + ';';
        if Act = '' then begin
            Got += 'has=';
            for I := 1 to 4 do
                if TryRead56(P, I, E, V) then
                    AddFound(I, E, V)
                else
                    AddMissing(I);
            Got += ';';
        end else
            if not TryInvoke56(P, Act) then
                Got += 'invoke=!' + GetLastErrorCode() + ';';
    end;

    [TryFunction]
    local procedure TryNew56(var P: TestPage "BA P56")
    begin
        P.New();
    end;

    [TryFunction]
    local procedure TryRead56(var P: TestPage "BA P56"; I: Integer; var E: Boolean; var V: Boolean)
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
    local procedure TryInvoke56(var P: TestPage "BA P56"; Which: Text)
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

    local procedure One57(Form: Text; DoAct: Text) Result: Text
    var
        Row: Record "BA T57";
        Got2: Record "BA T57";
        Pg: Page "BA P57";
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
                    Ret := Page.RunModal(Page::"BA P57", Row);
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
    procedure H57(var P: TestPage "BA P57")
    var
        I: Integer;
        E: Boolean;
        V: Boolean;
    begin
        if Act = '' then begin
            Got += 'has=';
            for I := 1 to 4 do
                if TryRead57(P, I, E, V) then
                    AddFound(I, E, V)
                else
                    AddMissing(I);
            Got += ';';
        end else
            if not TryInvoke57(P, Act) then
                Got += 'invoke=!' + GetLastErrorCode() + ';';
    end;

    [TryFunction]
    local procedure TryRead57(var P: TestPage "BA P57"; I: Integer; var E: Boolean; var V: Boolean)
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
    local procedure TryInvoke57(var P: TestPage "BA P57"; Which: Text)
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

    local procedure One58(Form: Text; DoAct: Text) Result: Text
    var
        Row: Record "BA Row";
        Got2: Record "BA Row";
        Pg: Page "BA P58";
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
            'SStmt':
                begin
                    Page.RunModal(Page::"BA P58");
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
    procedure H58(var P: TestPage "BA P58")
    var
        I: Integer;
        E: Boolean;
        V: Boolean;
    begin
        ChangeRow(Database::"BA Row");
        if Act = '' then begin
            Got += 'has=';
            for I := 1 to 4 do
                if TryRead58(P, I, E, V) then
                    AddFound(I, E, V)
                else
                    AddMissing(I);
            Got += ';';
        end else
            if not TryInvoke58(P, Act) then
                Got += 'invoke=!' + GetLastErrorCode() + ';';
    end;

    [TryFunction]
    local procedure TryRead58(var P: TestPage "BA P58"; I: Integer; var E: Boolean; var V: Boolean)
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
    local procedure TryInvoke58(var P: TestPage "BA P58"; Which: Text)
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
