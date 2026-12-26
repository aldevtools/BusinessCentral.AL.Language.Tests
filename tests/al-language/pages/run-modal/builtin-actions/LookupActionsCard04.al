// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testaction/testaction-enabled-method
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/page/page-runmodal--method
// Scope: in-scope (Cloud). TestPage in a ModalPageHandler.
// Fixtures used: own tables, pages and test codeunit of this file, the shared row table and host page of
//   LookupActionsCommon.al, Library Assert.
// Probe (values observed on BC 28.5; not observed on BC 27 or 29). Area: which of the built-in OK, Cancel, Yes and No
//   actions a modal page with PageType Card has, what Invoke() of each returns, and what the caller's record holds.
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

table 76225 "BA T42"
{
    DataClassification = SystemMetadata;
    LookupPageId = "BA P42";
    fields
    {
        field(1; "Code"; Code[10]) { }
        field(2; Name; Text[30]) { }
        field(3; Grp; Code[10]) { }
    }
    keys { key(PK; "Code") { Clustered = true; } }
}

page 76255 "BA P42"
{
    PageType = Card;
    SourceTable = "BA T42";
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

page 76256 "BA P43"
{
    PageType = Card;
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

page 76257 "BA P44"
{
    PageType = Card;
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
    trigger OnFindRecord(Which: Text): Boolean
    begin
        exit(false);
    end;
}

table 76226 "BA T45"
{
    DataClassification = SystemMetadata;
    LookupPageId = "BA P45";
    fields
    {
        field(1; "Code"; Code[10]) { }
        field(2; Name; Text[30]) { }
        field(3; Grp; Code[10]) { }
    }
    keys { key(PK; "Code") { Clustered = true; } }
}

page 76258 "BA P45"
{
    PageType = Card;
    SourceTable = "BA T45";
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

table 76227 "BA T46"
{
    DataClassification = SystemMetadata;
    LookupPageId = "BA P46";
    fields
    {
        field(1; "Code"; Code[10]) { }
        field(2; Name; Text[30]) { }
        field(3; Grp; Code[10]) { }
    }
    keys { key(PK; "Code") { Clustered = true; } }
}

page 76259 "BA P46"
{
    PageType = Card;
    SourceTable = "BA T46";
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

codeunit 76210 "BA Card Actions 4"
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
    [HandlerFunctions('H42')]
    procedure Card_SR_none_nocap_FindF()
    begin
        Initialize();
        State := 'FindF';
        Out := One42('SR', '');
        Out += One42('SR', 'OK');
        Out += One42('SR', 'Cancel');
        Assert.AreEqual('has=OK,Cancel,;ret=LookupCancel;rec=/|OK>ret=LookupOK;rec=/|Cancel>ret=LookupCancel;rec=/|', Out, 'Card_SR_none_nocap_FindF');
    end;

    [Test]
    [HandlerFunctions('H42')]
    procedure Card_S0_none_nocap_FindF()
    begin
        Initialize();
        State := 'FindF';
        Out := One42('S0', '');
        Out += One42('S0', 'OK');
        Out += One42('S0', 'Cancel');
        Assert.AreEqual('has=OK,Cancel,;ret=LookupCancel;rec=/|OK>ret=LookupOK;rec=/|Cancel>ret=LookupCancel;rec=/|', Out, 'Card_S0_none_nocap_FindF');
    end;

    [Test]
    [HandlerFunctions('H42')]
    procedure Card_VL_none_nocap_FindF()
    begin
        Initialize();
        State := 'FindF';
        Out := One42('VL', '');
        Out += One42('VL', 'OK');
        Out += One42('VL', 'Cancel');
        Assert.AreEqual('has=OK,Cancel,;ret=LookupCancel;get=/|OK>ret=LookupOK;get=/|Cancel>ret=LookupCancel;get=/|', Out, 'Card_VL_none_nocap_FindF');
    end;

    [Test]
    [HandlerFunctions('H42')]
    procedure Card_SStmt_none_nocap_FindF()
    begin
        Initialize();
        State := 'FindF';
        Out := One42('SStmt', '');
        Out += One42('SStmt', 'OK');
        Assert.AreEqual('has=OK,;|OK>|', Out, 'Card_SStmt_none_nocap_FindF');
    end;

    [Test]
    [HandlerFunctions('H43')]
    procedure Card_V_true_nocap_Empty()
    begin
        Initialize();
        State := 'Empty';
        Out := One43('V', '');
        Out += One43('V', 'OK');
        Assert.AreEqual('has=OK,;ret=OK;get=/|OK>ret=OK;get=/|', Out, 'Card_V_true_nocap_Empty');
    end;

    [Test]
    [HandlerFunctions('H44')]
    procedure Card_SR_false_noedit_FindF()
    begin
        Initialize();
        State := 'FindF';
        Out := One44('SR', '');
        Out += One44('SR', 'Cancel');
        Assert.AreEqual('has=Cancel,;ret=LookupCancel;rec=A/stored|Cancel>ret=LookupCancel;rec=A/stored|', Out, 'Card_SR_false_noedit_FindF');
    end;

    [Test]
    [HandlerFunctions('H45')]
    procedure Card_TR_none_noedit_Row()
    begin
        Initialize();
        State := 'Row';
        Out := One45('TR', '');
        Out += One45('TR', 'OK');
        Out += One45('TR', 'Cancel');
        Assert.AreEqual('has=OK,Cancel,;field=A|OK>field=A|Cancel>field=|', Out, 'Card_TR_none_noedit_Row');
    end;

    [Test]
    [HandlerFunctions('H45')]
    procedure Card_S_none_noedit_Empty()
    begin
        Initialize();
        State := 'Empty';
        Out := One45('S', '');
        Out += One45('S', 'Cancel');
        Assert.AreEqual('has=Cancel,;ret=LookupCancel|Cancel>ret=LookupCancel|', Out, 'Card_S_none_noedit_Empty');
    end;

    [Test]
    [HandlerFunctions('H45')]
    procedure Card_SStmt_none_noedit_Empty()
    begin
        Initialize();
        State := 'Empty';
        Out := One45('SStmt', '');
        Out += One45('SStmt', 'OK');
        Assert.AreEqual('has=OK,;|OK>|', Out, 'Card_SStmt_none_noedit_Empty');
    end;

    [Test]
    [HandlerFunctions('H45')]
    procedure Card_SR_none_noedit_NewE()
    begin
        Initialize();
        State := 'NewE';
        Out := One45('SR', '');
        Out += One45('SR', 'OK');
        Out += One45('SR', 'Cancel');
        Assert.AreEqual('new=ok;has=OK,Cancel,;ret=LookupCancel;rec=/|OK>new=ok;ret=LookupOK;rec=/|Cancel>new=ok;ret=LookupCancel;rec=/|', Out, 'Card_SR_none_noedit_NewE');
    end;

    [Test]
    [HandlerFunctions('H45')]
    procedure Card_SRStmt_none_noedit_NewE()
    begin
        Initialize();
        State := 'NewE';
        Out := One45('SRStmt', '');
        Out += One45('SRStmt', 'OK');
        Assert.AreEqual('new=ok;has=OK,;rec=PRE/caller|OK>new=ok;rec=PRE/caller|', Out, 'Card_SRStmt_none_noedit_NewE');
    end;

    [Test]
    [HandlerFunctions('H45')]
    procedure Card_SR_none_noedit_Del()
    begin
        Initialize();
        State := 'Del';
        Out := One45('SR', '');
        Out += One45('SR', 'OK');
        Out += One45('SR', 'Cancel');
        Assert.AreEqual('has=OK,Cancel,;ret=LookupCancel;rec=A/stored|OK>ret=LookupOK;rec=A/stored|Cancel>ret=LookupCancel;rec=/|', Out, 'Card_SR_none_noedit_Del');
    end;

    [Test]
    [HandlerFunctions('H45')]
    procedure Card_S0_none_noedit_Del()
    begin
        Initialize();
        State := 'Del';
        Out := One45('S0', '');
        Out += One45('S0', 'OK');
        Out += One45('S0', 'Cancel');
        Assert.AreEqual('has=OK,Cancel,;ret=LookupCancel;rec=A/stored|OK>ret=LookupOK;rec=A/stored|Cancel>ret=LookupCancel;rec=/|', Out, 'Card_S0_none_noedit_Del');
    end;

    [Test]
    [HandlerFunctions('H45')]
    procedure Card_VL_none_noedit_Del()
    begin
        Initialize();
        State := 'Del';
        Out := One45('VL', '');
        Out += One45('VL', 'OK');
        Out += One45('VL', 'Cancel');
        Assert.AreEqual('has=OK,Cancel,;ret=LookupCancel;get=A/stored|OK>ret=LookupOK;get=A/stored|Cancel>ret=LookupCancel;get=/|', Out, 'Card_VL_none_noedit_Del');
    end;

    [Test]
    [HandlerFunctions('H45')]
    procedure Card_SR_none_noedit_ModOut()
    begin
        Initialize();
        State := 'ModOut';
        Out := One45('SR', '');
        Out += One45('SR', 'OK');
        Out += One45('SR', 'Cancel');
        Assert.AreEqual('has=OK,Cancel,;ret=LookupCancel;rec=A/stored|OK>ret=LookupOK;rec=A/stored|Cancel>ret=LookupCancel;rec=A/stored|', Out, 'Card_SR_none_noedit_ModOut');
    end;

    [Test]
    [HandlerFunctions('H45')]
    procedure Card_S0_none_noedit_ModOut()
    begin
        Initialize();
        State := 'ModOut';
        Out := One45('S0', '');
        Out += One45('S0', 'OK');
        Out += One45('S0', 'Cancel');
        Assert.AreEqual('has=OK,Cancel,;ret=LookupCancel;rec=A/stored|OK>ret=LookupOK;rec=A/stored|Cancel>ret=LookupCancel;rec=A/stored|', Out, 'Card_S0_none_noedit_ModOut');
    end;

    [Test]
    [HandlerFunctions('H45')]
    procedure Card_VL_none_noedit_ModOut()
    begin
        Initialize();
        State := 'ModOut';
        Out := One45('VL', '');
        Out += One45('VL', 'OK');
        Out += One45('VL', 'Cancel');
        Assert.AreEqual('has=OK,Cancel,;ret=LookupCancel;get=A/stored|OK>ret=LookupOK;get=A/stored|Cancel>ret=LookupCancel;get=/|', Out, 'Card_VL_none_noedit_ModOut');
    end;

    [Test]
    [HandlerFunctions('H46')]
    procedure Card_SR_none_noedit_FindF()
    begin
        Initialize();
        State := 'FindF';
        Out := One46('SR', '');
        Out += One46('SR', 'Cancel');
        Assert.AreEqual('has=Cancel,;ret=LookupCancel;rec=A/stored|Cancel>ret=LookupCancel;rec=A/stored|', Out, 'Card_SR_none_noedit_FindF');
    end;

    [Test]
    [HandlerFunctions('H46')]
    procedure Card_S0_none_noedit_FindF()
    begin
        Initialize();
        State := 'FindF';
        Out := One46('S0', '');
        Out += One46('S0', 'Cancel');
        Assert.AreEqual('has=Cancel,;ret=LookupCancel;rec=A/stored|Cancel>ret=LookupCancel;rec=A/stored|', Out, 'Card_S0_none_noedit_FindF');
    end;

    [Test]
    [HandlerFunctions('H46')]
    procedure Card_VL_none_noedit_FindF()
    begin
        Initialize();
        State := 'FindF';
        Out := One46('VL', '');
        Out += One46('VL', 'Cancel');
        Assert.AreEqual('has=Cancel,;ret=LookupCancel;get=/|Cancel>ret=LookupCancel;get=/|', Out, 'Card_VL_none_noedit_FindF');
    end;

    local procedure One42(Form: Text; DoAct: Text) Result: Text
    var
        Row: Record "BA T42";
        Got2: Record "BA T42";
        Pg: Page "BA P42";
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
                    Ret := Page.RunModal(Page::"BA P42", Row);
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
                    Page.RunModal(Page::"BA P42");
                end;
        end;
        Result += Got + '|';
    end;

    [ModalPageHandler]
    procedure H42(var P: TestPage "BA P42")
    var
        I: Integer;
        E: Boolean;
        V: Boolean;
    begin
        if Act = '' then begin
            Got += 'has=';
            for I := 1 to 4 do
                if TryRead42(P, I, E, V) then
                    AddFound(I, E, V)
                else
                    AddMissing(I);
            Got += ';';
        end else
            if not TryInvoke42(P, Act) then
                Got += 'invoke=!' + GetLastErrorCode() + ';';
    end;

    [TryFunction]
    local procedure TryRead42(var P: TestPage "BA P42"; I: Integer; var E: Boolean; var V: Boolean)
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
    local procedure TryInvoke42(var P: TestPage "BA P42"; Which: Text)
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

    local procedure One43(Form: Text; DoAct: Text) Result: Text
    var
        Row: Record "BA Row";
        Got2: Record "BA Row";
        Pg: Page "BA P43";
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
    procedure H43(var P: TestPage "BA P43")
    var
        I: Integer;
        E: Boolean;
        V: Boolean;
    begin
        if Act = '' then begin
            Got += 'has=';
            for I := 1 to 4 do
                if TryRead43(P, I, E, V) then
                    AddFound(I, E, V)
                else
                    AddMissing(I);
            Got += ';';
        end else
            if not TryInvoke43(P, Act) then
                Got += 'invoke=!' + GetLastErrorCode() + ';';
    end;

    [TryFunction]
    local procedure TryRead43(var P: TestPage "BA P43"; I: Integer; var E: Boolean; var V: Boolean)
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
    local procedure TryInvoke43(var P: TestPage "BA P43"; Which: Text)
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

    local procedure One44(Form: Text; DoAct: Text) Result: Text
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
        Ret := Page.RunModal(Page::"BA P44", Row);
        Got += 'ret=' + Format(Ret) + ';rec=' + Row."Code" + '/' + Row.Name;
        Result += Got + '|';
    end;

    [ModalPageHandler]
    procedure H44(var P: TestPage "BA P44")
    var
        I: Integer;
        E: Boolean;
        V: Boolean;
    begin
        if Act = '' then begin
            Got += 'has=';
            for I := 1 to 4 do
                if TryRead44(P, I, E, V) then
                    AddFound(I, E, V)
                else
                    AddMissing(I);
            Got += ';';
        end else
            if not TryInvoke44(P, Act) then
                Got += 'invoke=!' + GetLastErrorCode() + ';';
    end;

    [TryFunction]
    local procedure TryRead44(var P: TestPage "BA P44"; I: Integer; var E: Boolean; var V: Boolean)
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
    local procedure TryInvoke44(var P: TestPage "BA P44"; Which: Text)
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

    local procedure One45(Form: Text; DoAct: Text) Result: Text
    var
        Row: Record "BA T45";
        Got2: Record "BA T45";
        Pg: Page "BA P45";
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
                    Ret := Page.RunModal(Page::"BA P45");
                    Got += 'ret=' + Format(Ret);
                end;
            'SR':
                begin
                    Ret := Page.RunModal(Page::"BA P45", Row);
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
                    HostPage.R45.Lookup();
                    Got += 'field=' + HostPage.R45.Value();
                    HostPage.Close();
                end;
            'SStmt':
                begin
                    Page.RunModal(Page::"BA P45");
                end;
            'SRStmt':
                begin
                    Page.RunModal(Page::"BA P45", Row);
                    Got += 'rec=' + Row."Code" + '/' + Row.Name;
                end;
        end;
        Result += Got + '|';
    end;

    [ModalPageHandler]
    procedure H45(var P: TestPage "BA P45")
    var
        I: Integer;
        E: Boolean;
        V: Boolean;
    begin
        ChangeRow(Database::"BA T45");
        if State in ['NewE', 'NewR'] then
            if TryNew45(P) then
                Got += 'new=ok;'
            else
                Got += 'new=!' + GetLastErrorCode() + ';';
        if Act = '' then begin
            Got += 'has=';
            for I := 1 to 4 do
                if TryRead45(P, I, E, V) then
                    AddFound(I, E, V)
                else
                    AddMissing(I);
            Got += ';';
        end else
            if not TryInvoke45(P, Act) then
                Got += 'invoke=!' + GetLastErrorCode() + ';';
    end;

    [TryFunction]
    local procedure TryNew45(var P: TestPage "BA P45")
    begin
        P.New();
    end;

    [TryFunction]
    local procedure TryRead45(var P: TestPage "BA P45"; I: Integer; var E: Boolean; var V: Boolean)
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
    local procedure TryInvoke45(var P: TestPage "BA P45"; Which: Text)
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

    local procedure One46(Form: Text; DoAct: Text) Result: Text
    var
        Row: Record "BA T46";
        Got2: Record "BA T46";
        Pg: Page "BA P46";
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
                    Ret := Page.RunModal(Page::"BA P46", Row);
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
    procedure H46(var P: TestPage "BA P46")
    var
        I: Integer;
        E: Boolean;
        V: Boolean;
    begin
        if Act = '' then begin
            Got += 'has=';
            for I := 1 to 4 do
                if TryRead46(P, I, E, V) then
                    AddFound(I, E, V)
                else
                    AddMissing(I);
            Got += ';';
        end else
            if not TryInvoke46(P, Act) then
                Got += 'invoke=!' + GetLastErrorCode() + ';';
    end;

    [TryFunction]
    local procedure TryRead46(var P: TestPage "BA P46"; I: Integer; var E: Boolean; var V: Boolean)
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
    local procedure TryInvoke46(var P: TestPage "BA P46"; Which: Text)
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
