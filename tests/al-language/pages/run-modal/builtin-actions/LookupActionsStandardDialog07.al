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

page 76527 "BA Part216"
{
    PageType = ListPart;
    SourceTable = "BA T216";
    ApplicationArea = All;
    layout { area(Content) { repeater(Rows) { field("Code"; Rec."Code") { ApplicationArea = All; } field(Name; Rec.Name) { ApplicationArea = All; } } } }
}

table 76364 "BA T216"
{
    DataClassification = SystemMetadata;
    LookupPageId = "BA P216";
    fields
    {
        field(1; "Code"; Code[10]) { }
        field(2; Name; Text[30]) { }
        field(3; Grp; Code[10]) { }
    }
    keys { key(PK; "Code") { Clustered = true; } }
}

page 76464 "BA P216"
{
    PageType = StandardDialog;
    SourceTable = "BA T216";
    SourceTableView = where(Grp = const('A'));
    ApplicationArea = All;
    layout
    {
        area(Content)
        {
            group(G) { field("Code"; Rec."Code") { ApplicationArea = All; } field(Name; Rec.Name) { ApplicationArea = All; } } part(Lines; "BA Part216") { ApplicationArea = All; }
        }
    }
}

page 76528 "BA Part217"
{
    PageType = ListPart;
    SourceTable = "BA T217";
    ApplicationArea = All;
    layout { area(Content) { repeater(Rows) { field("Code"; Rec."Code") { ApplicationArea = All; } field(Name; Rec.Name) { ApplicationArea = All; } } } }
}

table 76365 "BA T217"
{
    DataClassification = SystemMetadata;
    LookupPageId = "BA P217";
    fields
    {
        field(1; "Code"; Code[10]) { }
        field(2; Name; Text[30]) { }
        field(3; Grp; Code[10]) { }
    }
    keys { key(PK; "Code") { Clustered = true; } }
}

page 76465 "BA P217"
{
    PageType = StandardDialog;
    SourceTable = "BA T217";
    SourceTableView = where(Grp = const('A'));
    ApplicationArea = All;
    layout
    {
        area(Content)
        {
            group(G) { field("Code"; Rec."Code") { ApplicationArea = All; } field(Name; Rec.Name) { ApplicationArea = All; } } part(Lines; "BA Part217") { ApplicationArea = All; }
        }
    }
    trigger OnFindRecord(Which: Text): Boolean
    begin
        exit(false);
    end;
}

page 76466 "BA P218"
{
    PageType = StandardDialog;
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

codeunit 76514 "BA StandardDialog Actions 7"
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
    [HandlerFunctions('H216')]
    procedure StandardDialog_S_none_part_Empty()
    begin
        Initialize();
        State := 'Empty';
        Out := One216('S', '');
        Out += One216('S', 'Cancel');
        Assert.AreEqual('has=Cancel,;ret=LookupCancel|Cancel>ret=LookupCancel|', Out, 'StandardDialog_S_none_part_Empty');
    end;

    [Test]
    [HandlerFunctions('H216')]
    procedure StandardDialog_SRStmt_none_part_Empty()
    begin
        Initialize();
        State := 'Empty';
        Out := One216('SRStmt', '');
        Out += One216('SRStmt', 'OK');
        Out += One216('SRStmt', 'Cancel');
        Assert.AreEqual('has=OK,Cancel,;rec=PRE/caller|OK>rec=PRE/caller|Cancel>rec=PRE/caller|', Out, 'StandardDialog_SRStmt_none_part_Empty');
    end;

    [Test]
    [HandlerFunctions('H216')]
    procedure StandardDialog_SR_none_part_NewE()
    begin
        Initialize();
        State := 'NewE';
        Out := One216('SR', '');
        Out += One216('SR', 'OK');
        Out += One216('SR', 'Cancel');
        Assert.AreEqual('new=ok;has=OK,Cancel,;ret=LookupCancel;rec=/|OK>new=ok;ret=LookupOK;rec=/|Cancel>new=ok;ret=LookupCancel;rec=/|', Out, 'StandardDialog_SR_none_part_NewE');
    end;

    [Test]
    [HandlerFunctions('H216')]
    procedure StandardDialog_V_none_part_NewE()
    begin
        Initialize();
        State := 'NewE';
        Out := One216('V', '');
        Out += One216('V', 'OK');
        Out += One216('V', 'Cancel');
        Assert.AreEqual('new=ok;has=OK,Cancel,;ret=Cancel;get=/|OK>new=ok;ret=OK;get=/|Cancel>new=ok;ret=Cancel;get=/|', Out, 'StandardDialog_V_none_part_NewE');
    end;

    [Test]
    [HandlerFunctions('H216')]
    procedure StandardDialog_V_none_part_NewR()
    begin
        Initialize();
        State := 'NewR';
        Out := One216('V', '');
        Out += One216('V', 'OK');
        Out += One216('V', 'Cancel');
        Assert.AreEqual('new=ok;has=OK,Cancel,;ret=Cancel;get=/|OK>new=ok;ret=OK;get=/|Cancel>new=ok;ret=Cancel;get=/|', Out, 'StandardDialog_V_none_part_NewR');
    end;

    [Test]
    [HandlerFunctions('H216')]
    procedure StandardDialog_SR_none_part_Del()
    begin
        Initialize();
        State := 'Del';
        Out := One216('SR', '');
        Out += One216('SR', 'OK');
        Out += One216('SR', 'Cancel');
        Assert.AreEqual('has=OK,Cancel,;ret=LookupCancel;rec=A/stored|OK>ret=LookupOK;rec=A/stored|Cancel>ret=LookupCancel;rec=/|', Out, 'StandardDialog_SR_none_part_Del');
    end;

    [Test]
    [HandlerFunctions('H216')]
    procedure StandardDialog_S0_none_part_Del()
    begin
        Initialize();
        State := 'Del';
        Out := One216('S0', '');
        Out += One216('S0', 'OK');
        Out += One216('S0', 'Cancel');
        Assert.AreEqual('has=OK,Cancel,;ret=LookupCancel;rec=A/stored|OK>ret=LookupOK;rec=A/stored|Cancel>ret=LookupCancel;rec=/|', Out, 'StandardDialog_S0_none_part_Del');
    end;

    [Test]
    [HandlerFunctions('H216')]
    procedure StandardDialog_VL_none_part_Del()
    begin
        Initialize();
        State := 'Del';
        Out := One216('VL', '');
        Out += One216('VL', 'OK');
        Out += One216('VL', 'Cancel');
        Assert.AreEqual('has=OK,Cancel,;ret=LookupCancel;get=A/stored|OK>ret=LookupOK;get=A/stored|Cancel>ret=LookupCancel;get=/|', Out, 'StandardDialog_VL_none_part_Del');
    end;

    [Test]
    [HandlerFunctions('H216')]
    procedure StandardDialog_SR_none_part_ModOut()
    begin
        Initialize();
        State := 'ModOut';
        Out := One216('SR', '');
        Out += One216('SR', 'OK');
        Out += One216('SR', 'Cancel');
        Assert.AreEqual('has=OK,Cancel,;ret=LookupCancel;rec=A/stored|OK>ret=LookupOK;rec=A/stored|Cancel>ret=LookupCancel;rec=/|', Out, 'StandardDialog_SR_none_part_ModOut');
    end;

    [Test]
    [HandlerFunctions('H216')]
    procedure StandardDialog_S0_none_part_ModOut()
    begin
        Initialize();
        State := 'ModOut';
        Out := One216('S0', '');
        Out += One216('S0', 'OK');
        Out += One216('S0', 'Cancel');
        Assert.AreEqual('has=OK,Cancel,;ret=LookupCancel;rec=A/stored|OK>ret=LookupOK;rec=A/stored|Cancel>ret=LookupCancel;rec=/|', Out, 'StandardDialog_S0_none_part_ModOut');
    end;

    [Test]
    [HandlerFunctions('H216')]
    procedure StandardDialog_VL_none_part_ModOut()
    begin
        Initialize();
        State := 'ModOut';
        Out := One216('VL', '');
        Out += One216('VL', 'OK');
        Out += One216('VL', 'Cancel');
        Assert.AreEqual('has=OK,Cancel,;ret=LookupCancel;get=A/stored|OK>ret=LookupOK;get=A/stored|Cancel>ret=LookupCancel;get=/|', Out, 'StandardDialog_VL_none_part_ModOut');
    end;

    [Test]
    [HandlerFunctions('H217')]
    procedure StandardDialog_SR_none_part_FindF()
    begin
        Initialize();
        State := 'FindF';
        Out := One217('SR', '');
        Out += One217('SR', 'Cancel');
        Assert.AreEqual('has=Cancel,;ret=LookupCancel;rec=/|Cancel>ret=LookupCancel;rec=/|', Out, 'StandardDialog_SR_none_part_FindF');
    end;

    [Test]
    [HandlerFunctions('H217')]
    procedure StandardDialog_S0_none_part_FindF()
    begin
        Initialize();
        State := 'FindF';
        Out := One217('S0', '');
        Out += One217('S0', 'Cancel');
        Assert.AreEqual('has=Cancel,;ret=LookupCancel;rec=/|Cancel>ret=LookupCancel;rec=/|', Out, 'StandardDialog_S0_none_part_FindF');
    end;

    [Test]
    [HandlerFunctions('H217')]
    procedure StandardDialog_VL_none_part_FindF()
    begin
        Initialize();
        State := 'FindF';
        Out := One217('VL', '');
        Out += One217('VL', 'Cancel');
        Assert.AreEqual('has=Cancel,;ret=LookupCancel;get=/|Cancel>ret=LookupCancel;get=/|', Out, 'StandardDialog_VL_none_part_FindF');
    end;

    [Test]
    [HandlerFunctions('H218')]
    procedure StandardDialog_V_true_part_Empty()
    begin
        Initialize();
        State := 'Empty';
        Out := One218('V', '');
        Out += One218('V', 'OK');
        Out += One218('V', 'Cancel');
        Assert.AreEqual('has=OK,Cancel,;ret=Cancel;get=/|OK>ret=OK;get=/|Cancel>ret=Cancel;get=/|', Out, 'StandardDialog_V_true_part_Empty');
    end;

    local procedure One216(Form: Text; DoAct: Text) Result: Text
    var
        Row: Record "BA T216";
        Got2: Record "BA T216";
        Pg: Page "BA P216";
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
                    Ret := Page.RunModal(Page::"BA P216");
                    Got += 'ret=' + Format(Ret);
                end;
            'SR':
                begin
                    Ret := Page.RunModal(Page::"BA P216", Row);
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
                    Page.RunModal(Page::"BA P216", Row);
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
    procedure H216(var P: TestPage "BA P216")
    var
        I: Integer;
        E: Boolean;
        V: Boolean;
    begin
        ChangeRow(Database::"BA T216");
        if State in ['NewE', 'NewR'] then
            if TryNew216(P) then
                Got += 'new=ok;'
            else
                Got += 'new=!' + GetLastErrorCode() + ';';
        if Act = '' then begin
            Got += 'has=';
            for I := 1 to 4 do
                if TryRead216(P, I, E, V) then
                    AddFound(I, E, V)
                else
                    AddMissing(I);
            Got += ';';
        end else
            if not TryInvoke216(P, Act) then
                Got += 'invoke=!' + GetLastErrorCode() + ';';
    end;

    [TryFunction]
    local procedure TryNew216(var P: TestPage "BA P216")
    begin
        P.New();
    end;

    [TryFunction]
    local procedure TryRead216(var P: TestPage "BA P216"; I: Integer; var E: Boolean; var V: Boolean)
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
    local procedure TryInvoke216(var P: TestPage "BA P216"; Which: Text)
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

    local procedure One217(Form: Text; DoAct: Text) Result: Text
    var
        Row: Record "BA T217";
        Got2: Record "BA T217";
        Pg: Page "BA P217";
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
                    Ret := Page.RunModal(Page::"BA P217", Row);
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
    procedure H217(var P: TestPage "BA P217")
    var
        I: Integer;
        E: Boolean;
        V: Boolean;
    begin
        if Act = '' then begin
            Got += 'has=';
            for I := 1 to 4 do
                if TryRead217(P, I, E, V) then
                    AddFound(I, E, V)
                else
                    AddMissing(I);
            Got += ';';
        end else
            if not TryInvoke217(P, Act) then
                Got += 'invoke=!' + GetLastErrorCode() + ';';
    end;

    [TryFunction]
    local procedure TryRead217(var P: TestPage "BA P217"; I: Integer; var E: Boolean; var V: Boolean)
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
    local procedure TryInvoke217(var P: TestPage "BA P217"; Which: Text)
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

    local procedure One218(Form: Text; DoAct: Text) Result: Text
    var
        Row: Record "BA Row";
        Got2: Record "BA Row";
        Pg: Page "BA P218";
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
    procedure H218(var P: TestPage "BA P218")
    var
        I: Integer;
        E: Boolean;
        V: Boolean;
    begin
        if Act = '' then begin
            Got += 'has=';
            for I := 1 to 4 do
                if TryRead218(P, I, E, V) then
                    AddFound(I, E, V)
                else
                    AddMissing(I);
            Got += ';';
        end else
            if not TryInvoke218(P, Act) then
                Got += 'invoke=!' + GetLastErrorCode() + ';';
    end;

    [TryFunction]
    local procedure TryRead218(var P: TestPage "BA P218"; I: Integer; var E: Boolean; var V: Boolean)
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
    local procedure TryInvoke218(var P: TestPage "BA P218"; Which: Text)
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
