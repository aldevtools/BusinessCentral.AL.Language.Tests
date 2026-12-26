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

page 76438 "BA P191"
{
    PageType = StandardDialog;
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

table 76349 "BA T192"
{
    DataClassification = SystemMetadata;
    LookupPageId = "BA P192";
    fields
    {
        field(1; "Code"; Code[10]) { }
        field(2; Name; Text[30]) { }
        field(3; Grp; Code[10]) { }
    }
    keys { key(PK; "Code") { Clustered = true; } }
}

page 76439 "BA P192"
{
    PageType = StandardDialog;
    SourceTable = "BA T192";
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

table 76350 "BA T193"
{
    DataClassification = SystemMetadata;
    LookupPageId = "BA P193";
    fields
    {
        field(1; "Code"; Code[10]) { }
        field(2; Name; Text[30]) { }
        field(3; Grp; Code[10]) { }
    }
    keys { key(PK; "Code") { Clustered = true; } }
}

page 76440 "BA P193"
{
    PageType = StandardDialog;
    SourceTable = "BA T193";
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

page 76441 "BA P194"
{
    PageType = StandardDialog;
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

page 76442 "BA P195"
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
        CurrPage.LookupMode(false);
    end;
}

codeunit 76504 "BA StandardDialog Actions 1"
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
    [HandlerFunctions('H191')]
    procedure StandardDialog_SR_false_none_Empty()
    begin
        Initialize();
        State := 'Empty';
        Out := One191('SR', '');
        Out += One191('SR', 'Cancel');
        Assert.AreEqual('has=Cancel,;ret=LookupCancel;rec=/|Cancel>ret=LookupCancel;rec=/|', Out, 'StandardDialog_SR_false_none_Empty');
    end;

    [Test]
    [HandlerFunctions('H192')]
    procedure StandardDialog_VL_none_none_Row()
    begin
        Initialize();
        State := 'Row';
        Out := One192('VL', '');
        Out += One192('VL', 'OK');
        Out += One192('VL', 'Cancel');
        Assert.AreEqual('has=OK,Cancel,;ret=LookupCancel;get=A/stored|OK>ret=LookupOK;get=A/stored|Cancel>ret=LookupCancel;get=A/stored|', Out, 'StandardDialog_VL_none_none_Row');
    end;

    [Test]
    [HandlerFunctions('H192')]
    procedure StandardDialog_S_none_none_Empty()
    begin
        Initialize();
        State := 'Empty';
        Out := One192('S', '');
        Out += One192('S', 'Cancel');
        Assert.AreEqual('has=Cancel,;ret=LookupCancel|Cancel>ret=LookupCancel|', Out, 'StandardDialog_S_none_none_Empty');
    end;

    [Test]
    [HandlerFunctions('H192')]
    procedure StandardDialog_SStmt_none_none_Empty()
    begin
        Initialize();
        State := 'Empty';
        Out := One192('SStmt', '');
        Out += One192('SStmt', 'OK');
        Out += One192('SStmt', 'Cancel');
        Assert.AreEqual('has=OK,Cancel,;|OK>|Cancel>|', Out, 'StandardDialog_SStmt_none_none_Empty');
    end;

    [Test]
    [HandlerFunctions('H192')]
    procedure StandardDialog_SR_none_none_NewE()
    begin
        Initialize();
        State := 'NewE';
        Out := One192('SR', '');
        Out += One192('SR', 'OK');
        Out += One192('SR', 'Cancel');
        Assert.AreEqual('new=ok;has=OK,Cancel,;ret=LookupCancel;rec=/|OK>new=ok;ret=LookupOK;rec=/|Cancel>new=ok;ret=LookupCancel;rec=/|', Out, 'StandardDialog_SR_none_none_NewE');
    end;

    [Test]
    [HandlerFunctions('H192')]
    procedure StandardDialog_SRStmt_none_none_NewE()
    begin
        Initialize();
        State := 'NewE';
        Out := One192('SRStmt', '');
        Out += One192('SRStmt', 'OK');
        Out += One192('SRStmt', 'Cancel');
        Assert.AreEqual('new=ok;has=OK,Cancel,;rec=PRE/caller|OK>new=ok;rec=PRE/caller|Cancel>new=ok;rec=PRE/caller|', Out, 'StandardDialog_SRStmt_none_none_NewE');
    end;

    [Test]
    [HandlerFunctions('H192')]
    procedure StandardDialog_SR_none_none_Del()
    begin
        Initialize();
        State := 'Del';
        Out := One192('SR', '');
        Out += One192('SR', 'OK');
        Out += One192('SR', 'Cancel');
        Assert.AreEqual('has=OK,Cancel,;ret=LookupCancel;rec=A/stored|OK>ret=LookupOK;rec=A/stored|Cancel>ret=LookupCancel;rec=/|', Out, 'StandardDialog_SR_none_none_Del');
    end;

    [Test]
    [HandlerFunctions('H192')]
    procedure StandardDialog_S0_none_none_Del()
    begin
        Initialize();
        State := 'Del';
        Out := One192('S0', '');
        Out += One192('S0', 'OK');
        Out += One192('S0', 'Cancel');
        Assert.AreEqual('has=OK,Cancel,;ret=LookupCancel;rec=A/stored|OK>ret=LookupOK;rec=A/stored|Cancel>ret=LookupCancel;rec=/|', Out, 'StandardDialog_S0_none_none_Del');
    end;

    [Test]
    [HandlerFunctions('H192')]
    procedure StandardDialog_VL_none_none_Del()
    begin
        Initialize();
        State := 'Del';
        Out := One192('VL', '');
        Out += One192('VL', 'OK');
        Out += One192('VL', 'Cancel');
        Assert.AreEqual('has=OK,Cancel,;ret=LookupCancel;get=A/stored|OK>ret=LookupOK;get=A/stored|Cancel>ret=LookupCancel;get=/|', Out, 'StandardDialog_VL_none_none_Del');
    end;

    [Test]
    [HandlerFunctions('H192')]
    procedure StandardDialog_SR_none_none_ModOut()
    begin
        Initialize();
        State := 'ModOut';
        Out := One192('SR', '');
        Out += One192('SR', 'OK');
        Out += One192('SR', 'Cancel');
        Assert.AreEqual('has=OK,Cancel,;ret=LookupCancel;rec=A/stored|OK>ret=LookupOK;rec=A/stored|Cancel>ret=LookupCancel;rec=/|', Out, 'StandardDialog_SR_none_none_ModOut');
    end;

    [Test]
    [HandlerFunctions('H192')]
    procedure StandardDialog_S0_none_none_ModOut()
    begin
        Initialize();
        State := 'ModOut';
        Out := One192('S0', '');
        Out += One192('S0', 'OK');
        Out += One192('S0', 'Cancel');
        Assert.AreEqual('has=OK,Cancel,;ret=LookupCancel;rec=A/stored|OK>ret=LookupOK;rec=A/stored|Cancel>ret=LookupCancel;rec=/|', Out, 'StandardDialog_S0_none_none_ModOut');
    end;

    [Test]
    [HandlerFunctions('H192')]
    procedure StandardDialog_VL_none_none_ModOut()
    begin
        Initialize();
        State := 'ModOut';
        Out := One192('VL', '');
        Out += One192('VL', 'OK');
        Out += One192('VL', 'Cancel');
        Assert.AreEqual('has=OK,Cancel,;ret=LookupCancel;get=A/stored|OK>ret=LookupOK;get=A/stored|Cancel>ret=LookupCancel;get=/|', Out, 'StandardDialog_VL_none_none_ModOut');
    end;

    [Test]
    [HandlerFunctions('H192')]
    procedure StandardDialog_SStmt_none_none_ModOut()
    begin
        Initialize();
        State := 'ModOut';
        Out := One192('SStmt', '');
        Out += One192('SStmt', 'OK');
        Out += One192('SStmt', 'Cancel');
        Assert.AreEqual('has=OK,Cancel,;|OK>|Cancel>|', Out, 'StandardDialog_SStmt_none_none_ModOut');
    end;

    [Test]
    [HandlerFunctions('H193')]
    procedure StandardDialog_SR_none_none_FindF()
    begin
        Initialize();
        State := 'FindF';
        Out := One193('SR', '');
        Out += One193('SR', 'Cancel');
        Assert.AreEqual('has=Cancel,;ret=LookupCancel;rec=/|Cancel>ret=LookupCancel;rec=/|', Out, 'StandardDialog_SR_none_none_FindF');
    end;

    [Test]
    [HandlerFunctions('H193')]
    procedure StandardDialog_S0_none_none_FindF()
    begin
        Initialize();
        State := 'FindF';
        Out := One193('S0', '');
        Out += One193('S0', 'Cancel');
        Assert.AreEqual('has=Cancel,;ret=LookupCancel;rec=/|Cancel>ret=LookupCancel;rec=/|', Out, 'StandardDialog_S0_none_none_FindF');
    end;

    [Test]
    [HandlerFunctions('H193')]
    procedure StandardDialog_VL_none_none_FindF()
    begin
        Initialize();
        State := 'FindF';
        Out := One193('VL', '');
        Out += One193('VL', 'Cancel');
        Assert.AreEqual('has=Cancel,;ret=LookupCancel;get=/|Cancel>ret=LookupCancel;get=/|', Out, 'StandardDialog_VL_none_none_FindF');
    end;

    [Test]
    [HandlerFunctions('H194')]
    procedure StandardDialog_SStmt_true_none_NewR()
    begin
        Initialize();
        State := 'NewR';
        Out := One194('SStmt', '');
        Out += One194('SStmt', 'OK');
        Out += One194('SStmt', 'Cancel');
        Assert.AreEqual('new=ok;has=OK,Cancel,;|OK>new=ok;|Cancel>new=ok;|', Out, 'StandardDialog_SStmt_true_none_NewR');
    end;

    [Test]
    [HandlerFunctions('H195')]
    procedure StandardDialog_S_false_plain_NewR()
    begin
        Initialize();
        State := 'NewR';
        Out := One195('S', '');
        Out += One195('S', 'OK');
        Out += One195('S', 'Cancel');
        Assert.AreEqual('new=ok;has=OK,Cancel,;ret=LookupCancel|OK>new=ok;ret=LookupOK|Cancel>new=ok;ret=LookupCancel|', Out, 'StandardDialog_S_false_plain_NewR');
    end;

    local procedure One191(Form: Text; DoAct: Text) Result: Text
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
        Ret := Page.RunModal(Page::"BA P191", Row);
        Got += 'ret=' + Format(Ret) + ';rec=' + Row."Code" + '/' + Row.Name;
        Result += Got + '|';
    end;

    [ModalPageHandler]
    procedure H191(var P: TestPage "BA P191")
    var
        I: Integer;
        E: Boolean;
        V: Boolean;
    begin
        if Act = '' then begin
            Got += 'has=';
            for I := 1 to 4 do
                if TryRead191(P, I, E, V) then
                    AddFound(I, E, V)
                else
                    AddMissing(I);
            Got += ';';
        end else
            if not TryInvoke191(P, Act) then
                Got += 'invoke=!' + GetLastErrorCode() + ';';
    end;

    [TryFunction]
    local procedure TryRead191(var P: TestPage "BA P191"; I: Integer; var E: Boolean; var V: Boolean)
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
    local procedure TryInvoke191(var P: TestPage "BA P191"; Which: Text)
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

    local procedure One192(Form: Text; DoAct: Text) Result: Text
    var
        Row: Record "BA T192";
        Got2: Record "BA T192";
        Pg: Page "BA P192";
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
                    Ret := Page.RunModal(Page::"BA P192");
                    Got += 'ret=' + Format(Ret);
                end;
            'SR':
                begin
                    Ret := Page.RunModal(Page::"BA P192", Row);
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
                    Page.RunModal(Page::"BA P192");
                end;
            'SRStmt':
                begin
                    Page.RunModal(Page::"BA P192", Row);
                    Got += 'rec=' + Row."Code" + '/' + Row.Name;
                end;
        end;
        Result += Got + '|';
    end;

    [ModalPageHandler]
    procedure H192(var P: TestPage "BA P192")
    var
        I: Integer;
        E: Boolean;
        V: Boolean;
    begin
        ChangeRow(Database::"BA T192");
        if State in ['NewE', 'NewR'] then
            if TryNew192(P) then
                Got += 'new=ok;'
            else
                Got += 'new=!' + GetLastErrorCode() + ';';
        if Act = '' then begin
            Got += 'has=';
            for I := 1 to 4 do
                if TryRead192(P, I, E, V) then
                    AddFound(I, E, V)
                else
                    AddMissing(I);
            Got += ';';
        end else
            if not TryInvoke192(P, Act) then
                Got += 'invoke=!' + GetLastErrorCode() + ';';
    end;

    [TryFunction]
    local procedure TryNew192(var P: TestPage "BA P192")
    begin
        P.New();
    end;

    [TryFunction]
    local procedure TryRead192(var P: TestPage "BA P192"; I: Integer; var E: Boolean; var V: Boolean)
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
    local procedure TryInvoke192(var P: TestPage "BA P192"; Which: Text)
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

    local procedure One193(Form: Text; DoAct: Text) Result: Text
    var
        Row: Record "BA T193";
        Got2: Record "BA T193";
        Pg: Page "BA P193";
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
                    Ret := Page.RunModal(Page::"BA P193", Row);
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
    procedure H193(var P: TestPage "BA P193")
    var
        I: Integer;
        E: Boolean;
        V: Boolean;
    begin
        if Act = '' then begin
            Got += 'has=';
            for I := 1 to 4 do
                if TryRead193(P, I, E, V) then
                    AddFound(I, E, V)
                else
                    AddMissing(I);
            Got += ';';
        end else
            if not TryInvoke193(P, Act) then
                Got += 'invoke=!' + GetLastErrorCode() + ';';
    end;

    [TryFunction]
    local procedure TryRead193(var P: TestPage "BA P193"; I: Integer; var E: Boolean; var V: Boolean)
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
    local procedure TryInvoke193(var P: TestPage "BA P193"; Which: Text)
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

    local procedure One194(Form: Text; DoAct: Text) Result: Text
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
        Page.RunModal(Page::"BA P194");
        Result += Got + '|';
    end;

    [ModalPageHandler]
    procedure H194(var P: TestPage "BA P194")
    var
        I: Integer;
        E: Boolean;
        V: Boolean;
    begin
        if State in ['NewE', 'NewR'] then
            if TryNew194(P) then
                Got += 'new=ok;'
            else
                Got += 'new=!' + GetLastErrorCode() + ';';
        if Act = '' then begin
            Got += 'has=';
            for I := 1 to 4 do
                if TryRead194(P, I, E, V) then
                    AddFound(I, E, V)
                else
                    AddMissing(I);
            Got += ';';
        end else
            if not TryInvoke194(P, Act) then
                Got += 'invoke=!' + GetLastErrorCode() + ';';
    end;

    [TryFunction]
    local procedure TryNew194(var P: TestPage "BA P194")
    begin
        P.New();
    end;

    [TryFunction]
    local procedure TryRead194(var P: TestPage "BA P194"; I: Integer; var E: Boolean; var V: Boolean)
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
    local procedure TryInvoke194(var P: TestPage "BA P194"; Which: Text)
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

    local procedure One195(Form: Text; DoAct: Text) Result: Text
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
        Ret := Page.RunModal(Page::"BA P195");
        Got += 'ret=' + Format(Ret);
        Result += Got + '|';
    end;

    [ModalPageHandler]
    procedure H195(var P: TestPage "BA P195")
    var
        I: Integer;
        E: Boolean;
        V: Boolean;
    begin
        if State in ['NewE', 'NewR'] then
            if TryNew195(P) then
                Got += 'new=ok;'
            else
                Got += 'new=!' + GetLastErrorCode() + ';';
        if Act = '' then begin
            Got += 'has=';
            for I := 1 to 4 do
                if TryRead195(P, I, E, V) then
                    AddFound(I, E, V)
                else
                    AddMissing(I);
            Got += ';';
        end else
            if not TryInvoke195(P, Act) then
                Got += 'invoke=!' + GetLastErrorCode() + ';';
    end;

    [TryFunction]
    local procedure TryNew195(var P: TestPage "BA P195")
    begin
        P.New();
    end;

    [TryFunction]
    local procedure TryRead195(var P: TestPage "BA P195"; I: Integer; var E: Boolean; var V: Boolean)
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
    local procedure TryInvoke195(var P: TestPage "BA P195"; Which: Text)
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
