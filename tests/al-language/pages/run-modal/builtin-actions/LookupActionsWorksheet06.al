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

table 76288 "BA T128"
{
    DataClassification = SystemMetadata;
    LookupPageId = "BA P128";
    fields
    {
        field(1; "Code"; Code[10]) { }
        field(2; Name; Text[30]) { }
        field(3; Grp; Code[10]) { }
    }
    keys { key(PK; "Code") { Clustered = true; } }
}

page 76354 "BA P128"
{
    PageType = Worksheet;
    SourceTable = "BA T128";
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

table 76289 "BA T129"
{
    DataClassification = SystemMetadata;
    LookupPageId = "BA P129";
    fields
    {
        field(1; "Code"; Code[10]) { }
        field(2; Name; Text[30]) { }
        field(3; Grp; Code[10]) { }
    }
    keys { key(PK; "Code") { Clustered = true; } }
}

page 76355 "BA P129"
{
    PageType = Worksheet;
    SourceTable = "BA T129";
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

page 76356 "BA P130"
{
    PageType = Worksheet;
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

page 76519 "BA Part131"
{
    PageType = ListPart;
    SourceTable = "BA T131";
    ApplicationArea = All;
    layout { area(Content) { repeater(Rows) { field("Code"; Rec."Code") { ApplicationArea = All; } field(Name; Rec.Name) { ApplicationArea = All; } } } }
}

table 76290 "BA T131"
{
    DataClassification = SystemMetadata;
    LookupPageId = "BA P131";
    fields
    {
        field(1; "Code"; Code[10]) { }
        field(2; Name; Text[30]) { }
        field(3; Grp; Code[10]) { }
    }
    keys { key(PK; "Code") { Clustered = true; } }
}

page 76357 "BA P131"
{
    PageType = Worksheet;
    SourceTable = "BA T131";
    SourceTableView = where(Grp = const('A'));
    ApplicationArea = All;
    layout
    {
        area(Content)
        {
            group(G) { field("Code"; Rec."Code") { ApplicationArea = All; } field(Name; Rec.Name) { ApplicationArea = All; } } part(Lines; "BA Part131") { ApplicationArea = All; }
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

codeunit 76390 "BA Worksheet Actions 6"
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
    [HandlerFunctions('H128')]
    procedure Worksheet_S0_none_invis_Empty()
    begin
        Initialize();
        State := 'Empty';
        Out := One128('S0', '');
        Out += One128('S0', 'OK');
        Out += One128('S0', 'Cancel');
        Assert.AreEqual('has=OK,Cancel,;ret=LookupCancel;rec=/|OK>ret=LookupOK;rec=/|Cancel>ret=LookupCancel;rec=/|', Out, 'Worksheet_S0_none_invis_Empty');
    end;

    [Test]
    [HandlerFunctions('H128')]
    procedure Worksheet_SRStmt_none_invis_Empty()
    begin
        Initialize();
        State := 'Empty';
        Out := One128('SRStmt', '');
        Out += One128('SRStmt', 'OK');
        Assert.AreEqual('has=OK,;rec=PRE/caller|OK>rec=PRE/caller|', Out, 'Worksheet_SRStmt_none_invis_Empty');
    end;

    [Test]
    [HandlerFunctions('H128')]
    procedure Worksheet_VL_none_invis_NewE()
    begin
        Initialize();
        State := 'NewE';
        Out := One128('VL', '');
        Out += One128('VL', 'OK');
        Out += One128('VL', 'Cancel');
        Assert.AreEqual('new=ok;has=OK,Cancel,;ret=LookupCancel;get=/|OK>new=ok;ret=LookupOK;get=/|Cancel>new=ok;ret=LookupCancel;get=/|', Out, 'Worksheet_VL_none_invis_NewE');
    end;

    [Test]
    [HandlerFunctions('H128')]
    procedure Worksheet_SStmt_none_invis_NewE()
    begin
        Initialize();
        State := 'NewE';
        Out := One128('SStmt', '');
        Out += One128('SStmt', 'OK');
        Assert.AreEqual('new=ok;has=OK,;|OK>new=ok;|', Out, 'Worksheet_SStmt_none_invis_NewE');
    end;

    [Test]
    [HandlerFunctions('H128')]
    procedure Worksheet_S0_none_invis_NewR()
    begin
        Initialize();
        State := 'NewR';
        Out := One128('S0', '');
        Out += One128('S0', 'OK');
        Out += One128('S0', 'Cancel');
        Assert.AreEqual('new=ok;has=OK,Cancel,;ret=LookupCancel;rec=/|OK>new=ok;ret=LookupOK;rec=/|Cancel>new=ok;ret=LookupCancel;rec=/|', Out, 'Worksheet_S0_none_invis_NewR');
    end;

    [Test]
    [HandlerFunctions('H128')]
    procedure Worksheet_SR_none_invis_Del()
    begin
        Initialize();
        State := 'Del';
        Out := One128('SR', '');
        Out += One128('SR', 'OK');
        Out += One128('SR', 'Cancel');
        Assert.AreEqual('has=OK,Cancel,;ret=LookupCancel;rec=A/stored|OK>ret=LookupOK;rec=A/stored|Cancel>ret=LookupCancel;rec=/|', Out, 'Worksheet_SR_none_invis_Del');
    end;

    [Test]
    [HandlerFunctions('H128')]
    procedure Worksheet_S0_none_invis_Del()
    begin
        Initialize();
        State := 'Del';
        Out := One128('S0', '');
        Out += One128('S0', 'OK');
        Out += One128('S0', 'Cancel');
        Assert.AreEqual('has=OK,Cancel,;ret=LookupCancel;rec=A/stored|OK>ret=LookupOK;rec=A/stored|Cancel>ret=LookupCancel;rec=/|', Out, 'Worksheet_S0_none_invis_Del');
    end;

    [Test]
    [HandlerFunctions('H128')]
    procedure Worksheet_VL_none_invis_Del()
    begin
        Initialize();
        State := 'Del';
        Out := One128('VL', '');
        Out += One128('VL', 'OK');
        Out += One128('VL', 'Cancel');
        Assert.AreEqual('has=OK,Cancel,;ret=LookupCancel;get=A/stored|OK>ret=LookupOK;get=A/stored|Cancel>ret=LookupCancel;get=/|', Out, 'Worksheet_VL_none_invis_Del');
    end;

    [Test]
    [HandlerFunctions('H128')]
    procedure Worksheet_SR_none_invis_ModOut()
    begin
        Initialize();
        State := 'ModOut';
        Out := One128('SR', '');
        Out += One128('SR', 'OK');
        Out += One128('SR', 'Cancel');
        Assert.AreEqual('has=OK,Cancel,;ret=LookupCancel;rec=A/stored|OK>ret=LookupOK;rec=A/stored|Cancel>ret=LookupCancel;rec=/|', Out, 'Worksheet_SR_none_invis_ModOut');
    end;

    [Test]
    [HandlerFunctions('H128')]
    procedure Worksheet_S0_none_invis_ModOut()
    begin
        Initialize();
        State := 'ModOut';
        Out := One128('S0', '');
        Out += One128('S0', 'OK');
        Out += One128('S0', 'Cancel');
        Assert.AreEqual('has=OK,Cancel,;ret=LookupCancel;rec=A/stored|OK>ret=LookupOK;rec=A/stored|Cancel>ret=LookupCancel;rec=/|', Out, 'Worksheet_S0_none_invis_ModOut');
    end;

    [Test]
    [HandlerFunctions('H128')]
    procedure Worksheet_VL_none_invis_ModOut()
    begin
        Initialize();
        State := 'ModOut';
        Out := One128('VL', '');
        Out += One128('VL', 'OK');
        Out += One128('VL', 'Cancel');
        Assert.AreEqual('has=OK,Cancel,;ret=LookupCancel;get=A/stored|OK>ret=LookupOK;get=A/stored|Cancel>ret=LookupCancel;get=/|', Out, 'Worksheet_VL_none_invis_ModOut');
    end;

    [Test]
    [HandlerFunctions('H129')]
    procedure Worksheet_SR_none_invis_FindF()
    begin
        Initialize();
        State := 'FindF';
        Out := One129('SR', '');
        Out += One129('SR', 'OK');
        Out += One129('SR', 'Cancel');
        Assert.AreEqual('has=OK,Cancel,;ret=LookupCancel;rec=/|OK>ret=LookupOK;rec=/|Cancel>ret=LookupCancel;rec=/|', Out, 'Worksheet_SR_none_invis_FindF');
    end;

    [Test]
    [HandlerFunctions('H129')]
    procedure Worksheet_S0_none_invis_FindF()
    begin
        Initialize();
        State := 'FindF';
        Out := One129('S0', '');
        Out += One129('S0', 'OK');
        Out += One129('S0', 'Cancel');
        Assert.AreEqual('has=OK,Cancel,;ret=LookupCancel;rec=/|OK>ret=LookupOK;rec=/|Cancel>ret=LookupCancel;rec=/|', Out, 'Worksheet_S0_none_invis_FindF');
    end;

    [Test]
    [HandlerFunctions('H129')]
    procedure Worksheet_VL_none_invis_FindF()
    begin
        Initialize();
        State := 'FindF';
        Out := One129('VL', '');
        Out += One129('VL', 'OK');
        Out += One129('VL', 'Cancel');
        Assert.AreEqual('has=OK,Cancel,;ret=LookupCancel;get=/|OK>ret=LookupOK;get=/|Cancel>ret=LookupCancel;get=/|', Out, 'Worksheet_VL_none_invis_FindF');
    end;

    [Test]
    [HandlerFunctions('H130')]
    procedure Worksheet_VL_true_invis_FindF()
    begin
        Initialize();
        State := 'FindF';
        Out := One130('VL', '');
        Out += One130('VL', 'OK');
        Out += One130('VL', 'Cancel');
        Assert.AreEqual('has=OK,Cancel,;ret=LookupCancel;get=/|OK>ret=LookupOK;get=/|Cancel>ret=LookupCancel;get=/|', Out, 'Worksheet_VL_true_invis_FindF');
    end;

    [Test]
    [HandlerFunctions('H130')]
    procedure Worksheet_SStmt_true_invis_FindF()
    begin
        Initialize();
        State := 'FindF';
        Out := One130('SStmt', '');
        Out += One130('SStmt', 'OK');
        Assert.AreEqual('has=OK,;|OK>|', Out, 'Worksheet_SStmt_true_invis_FindF');
    end;

    [Test]
    [HandlerFunctions('H131')]
    procedure Worksheet_TR_false_part_FindF()
    begin
        Initialize();
        State := 'FindF';
        Out := One131('TR', '');
        Out += One131('TR', 'Cancel');
        Assert.AreEqual('has=Cancel,;field=|Cancel>field=|', Out, 'Worksheet_TR_false_part_FindF');
    end;

    local procedure One128(Form: Text; DoAct: Text) Result: Text
    var
        Row: Record "BA T128";
        Got2: Record "BA T128";
        Pg: Page "BA P128";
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
                    Ret := Page.RunModal(Page::"BA P128", Row);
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
                    Page.RunModal(Page::"BA P128");
                end;
            'SRStmt':
                begin
                    Page.RunModal(Page::"BA P128", Row);
                    Got += 'rec=' + Row."Code" + '/' + Row.Name;
                end;
        end;
        Result += Got + '|';
    end;

    [ModalPageHandler]
    procedure H128(var P: TestPage "BA P128")
    var
        I: Integer;
        E: Boolean;
        V: Boolean;
    begin
        ChangeRow(Database::"BA T128");
        if State in ['NewE', 'NewR'] then
            if TryNew128(P) then
                Got += 'new=ok;'
            else
                Got += 'new=!' + GetLastErrorCode() + ';';
        if Act = '' then begin
            Got += 'has=';
            for I := 1 to 4 do
                if TryRead128(P, I, E, V) then
                    AddFound(I, E, V)
                else
                    AddMissing(I);
            Got += ';';
        end else
            if not TryInvoke128(P, Act) then
                Got += 'invoke=!' + GetLastErrorCode() + ';';
    end;

    [TryFunction]
    local procedure TryNew128(var P: TestPage "BA P128")
    begin
        P.New();
    end;

    [TryFunction]
    local procedure TryRead128(var P: TestPage "BA P128"; I: Integer; var E: Boolean; var V: Boolean)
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
    local procedure TryInvoke128(var P: TestPage "BA P128"; Which: Text)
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

    local procedure One129(Form: Text; DoAct: Text) Result: Text
    var
        Row: Record "BA T129";
        Got2: Record "BA T129";
        Pg: Page "BA P129";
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
                    Ret := Page.RunModal(Page::"BA P129", Row);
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
    procedure H129(var P: TestPage "BA P129")
    var
        I: Integer;
        E: Boolean;
        V: Boolean;
    begin
        if Act = '' then begin
            Got += 'has=';
            for I := 1 to 4 do
                if TryRead129(P, I, E, V) then
                    AddFound(I, E, V)
                else
                    AddMissing(I);
            Got += ';';
        end else
            if not TryInvoke129(P, Act) then
                Got += 'invoke=!' + GetLastErrorCode() + ';';
    end;

    [TryFunction]
    local procedure TryRead129(var P: TestPage "BA P129"; I: Integer; var E: Boolean; var V: Boolean)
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
    local procedure TryInvoke129(var P: TestPage "BA P129"; Which: Text)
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

    local procedure One130(Form: Text; DoAct: Text) Result: Text
    var
        Row: Record "BA Row";
        Got2: Record "BA Row";
        Pg: Page "BA P130";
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
            'VL':
                begin
                    Pg.LookupMode(true);
                    Ret := Pg.RunModal();
                    Pg.GetRecord(Got2);
                    Got += 'ret=' + Format(Ret) + ';get=' + Got2."Code" + '/' + Got2.Name;
                end;
            'SStmt':
                begin
                    Page.RunModal(Page::"BA P130");
                end;
        end;
        Result += Got + '|';
    end;

    [ModalPageHandler]
    procedure H130(var P: TestPage "BA P130")
    var
        I: Integer;
        E: Boolean;
        V: Boolean;
    begin
        if Act = '' then begin
            Got += 'has=';
            for I := 1 to 4 do
                if TryRead130(P, I, E, V) then
                    AddFound(I, E, V)
                else
                    AddMissing(I);
            Got += ';';
        end else
            if not TryInvoke130(P, Act) then
                Got += 'invoke=!' + GetLastErrorCode() + ';';
    end;

    [TryFunction]
    local procedure TryRead130(var P: TestPage "BA P130"; I: Integer; var E: Boolean; var V: Boolean)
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
    local procedure TryInvoke130(var P: TestPage "BA P130"; Which: Text)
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

    local procedure One131(Form: Text; DoAct: Text) Result: Text
    var
        Row: Record "BA T131";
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
        HostPage.R131.Lookup();
        Got += 'field=' + HostPage.R131.Value();
        HostPage.Close();
        Result += Got + '|';
    end;

    [ModalPageHandler]
    procedure H131(var P: TestPage "BA P131")
    var
        I: Integer;
        E: Boolean;
        V: Boolean;
    begin
        if Act = '' then begin
            Got += 'has=';
            for I := 1 to 4 do
                if TryRead131(P, I, E, V) then
                    AddFound(I, E, V)
                else
                    AddMissing(I);
            Got += ';';
        end else
            if not TryInvoke131(P, Act) then
                Got += 'invoke=!' + GetLastErrorCode() + ';';
    end;

    [TryFunction]
    local procedure TryRead131(var P: TestPage "BA P131"; I: Integer; var E: Boolean; var V: Boolean)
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
    local procedure TryInvoke131(var P: TestPage "BA P131"; Which: Text)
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
