// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testaction/testaction-enabled-method
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/page/page-runmodal--method
// Scope: in-scope (Cloud). TestPage in a ModalPageHandler.
// Fixtures used: own tables, pages and test codeunit of this file, the shared row table of
//   LookupActionsGrpCommon.al, Library Assert.
// Probe (values observed on BC 28.5; not observed on BC 27 or 29). Area: which of the built-in OK, Cancel, Yes and No
//   actions a modal page with PageType Worksheet has, what Invoke() of each returns, and what the caller's record holds.
// A record is printed as Code/Name/Grp/f=<GetFilter(Grp)>. Before the run the caller's record holds Grp C; the
//   stored row has Grp A and, after ModOut, Grp B. The page's view is Grp A.
// Test name = cell: <page type>_<run form>_<CurrPage.LookupMode in OnOpenPage>_<repeater>_<row state>.
//   Run form: S Page.RunModal(Page::X), SR with a record, S0 Page.RunModal(0, Rec), VL page variable with LookupMode(true),
//   V page variable without it.
//   Repeater: none, plain, group (in a group), nocap (ShowCaption = false), noedit (Editable = false),
//   invis (Visible = false), part (only in a part page).
//   Row state: Row one row, Empty no row, NewE and NewR New() on an empty and a filled table, Del and ModOut the handler
//   deletes the row or moves it out of the page's view, FindF OnFindRecord returns false.
// Expected string: has= lists the actions whose Enabled() and Visible() are true. Every other one of the four
//   raises TestActionNotFound. Then one segment per listed action after Invoke(): returned Action, record or field value.
// local object: the page shapes are what the tests check
// BC versions: 27, 28, 29

page 76547 "BG P12"
{
    PageType = Worksheet;
    SourceTable = "BG Row";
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

page 76548 "BG P13"
{
    PageType = Worksheet;
    SourceTable = "BG Row";
    SourceTableView = where(Grp = const('A'));
    ApplicationArea = All;
    layout
    {
        area(Content)
        {
            repeater(Rows) { field("Code"; Rec."Code") { ApplicationArea = All; } field(Name; Rec.Name) { ApplicationArea = All; } }
        }
    }
}

table 76387 "BG T14"
{
    DataClassification = SystemMetadata;
    LookupPageId = "BG P14";
    fields
    {
        field(1; "Code"; Code[10]) { }
        field(2; Name; Text[30]) { }
        field(3; Grp; Code[10]) { }
    }
    keys { key(PK; "Code") { Clustered = true; } }
}

page 76549 "BG P14"
{
    PageType = Worksheet;
    SourceTable = "BG T14";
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

codeunit 76619 "BG Worksheet Actions 1"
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
    [HandlerFunctions('H12')]
    procedure Worksheet_SR_none_none_ModOut()
    begin
        Initialize();
        State := 'ModOut';
        Out := One12('SR', '');
        Out += One12('SR', 'OK');
        Out += One12('SR', 'Cancel');
        Assert.AreEqual('has=OK,Cancel,;ret=LookupCancel;rec=A/stored/A/f=|OK>ret=LookupOK;rec=A/stored/A/f=|Cancel>ret=LookupCancel;rec=//A/f=|', Out, 'Worksheet_SR_none_none_ModOut');
    end;

    [Test]
    [HandlerFunctions('H13')]
    procedure Worksheet_SR_none_plain_ModOut()
    begin
        Initialize();
        State := 'ModOut';
        Out := One13('SR', '');
        Out += One13('SR', 'OK');
        Out += One13('SR', 'Cancel');
        Assert.AreEqual('has=OK,Cancel,;ret=LookupCancel;rec=A/stored/A/f=|OK>ret=LookupOK;rec=A/stored/A/f=|Cancel>ret=LookupCancel;rec=///f=|', Out, 'Worksheet_SR_none_plain_ModOut');
    end;

    [Test]
    [HandlerFunctions('H14')]
    procedure Worksheet_S_none_nocap_Empty()
    begin
        Initialize();
        State := 'Empty';
        Out := One14('S', '');
        Out += One14('S', 'OK');
        Out += One14('S', 'Cancel');
        Assert.AreEqual('has=OK,Cancel,;ret=LookupCancel|OK>ret=LookupOK|Cancel>ret=LookupCancel|', Out, 'Worksheet_S_none_nocap_Empty');
    end;

    [Test]
    [HandlerFunctions('H14')]
    procedure Worksheet_SR_none_nocap_Empty()
    begin
        Initialize();
        State := 'Empty';
        Out := One14('SR', '');
        Out += One14('SR', 'OK');
        Out += One14('SR', 'Cancel');
        Assert.AreEqual('has=OK,Cancel,;ret=LookupCancel;rec=///f=|OK>ret=LookupOK;rec=///f=|Cancel>ret=LookupCancel;rec=///f=|', Out, 'Worksheet_SR_none_nocap_Empty');
    end;

    [Test]
    [HandlerFunctions('H14')]
    procedure Worksheet_S0_none_nocap_Empty()
    begin
        Initialize();
        State := 'Empty';
        Out := One14('S0', '');
        Out += One14('S0', 'OK');
        Out += One14('S0', 'Cancel');
        Assert.AreEqual('has=OK,Cancel,;ret=LookupCancel;rec=///f=|OK>ret=LookupOK;rec=///f=|Cancel>ret=LookupCancel;rec=///f=|', Out, 'Worksheet_S0_none_nocap_Empty');
    end;

    [Test]
    [HandlerFunctions('H14')]
    procedure Worksheet_VL_none_nocap_Empty()
    begin
        Initialize();
        State := 'Empty';
        Out := One14('VL', '');
        Out += One14('VL', 'OK');
        Out += One14('VL', 'Cancel');
        Assert.AreEqual('has=OK,Cancel,;ret=LookupCancel;get=///f=|OK>ret=LookupOK;get=///f=|Cancel>ret=LookupCancel;get=///f=|', Out, 'Worksheet_VL_none_nocap_Empty');
    end;

    local procedure One12(Form: Text; DoAct: Text) Result: Text
    var
        Row: Record "BG Row";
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
        Row.Grp := 'C';
        Act := DoAct;
        Got := '';
        if Act <> '' then
            Result := Act + '>';
        Ret := Page.RunModal(Page::"BG P12", Row);
        Got += 'ret=' + Format(Ret) + ';rec=' + Row."Code" + '/' + Row.Name + '/' + Row.Grp + '/f=' + Row.GetFilter(Grp);
        Result += Got + '|';
    end;

    [ModalPageHandler]
    procedure H12(var P: TestPage "BG P12")
    var
        I: Integer;
        E: Boolean;
        V: Boolean;
    begin
        ChangeRow(Database::"BG Row");
        if Act = '' then begin
            Got += 'has=';
            for I := 1 to 4 do
                if TryRead12(P, I, E, V) then
                    AddFound(I, E, V)
                else
                    AddMissing(I);
            Got += ';';
        end else
            if not TryInvoke12(P, Act) then
                Got += 'invoke=!' + GetLastErrorCode() + ';';
    end;

    [TryFunction]
    local procedure TryRead12(var P: TestPage "BG P12"; I: Integer; var E: Boolean; var V: Boolean)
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
    local procedure TryInvoke12(var P: TestPage "BG P12"; Which: Text)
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

    local procedure One13(Form: Text; DoAct: Text) Result: Text
    var
        Row: Record "BG Row";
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
        Row.Grp := 'C';
        Act := DoAct;
        Got := '';
        if Act <> '' then
            Result := Act + '>';
        Ret := Page.RunModal(Page::"BG P13", Row);
        Got += 'ret=' + Format(Ret) + ';rec=' + Row."Code" + '/' + Row.Name + '/' + Row.Grp + '/f=' + Row.GetFilter(Grp);
        Result += Got + '|';
    end;

    [ModalPageHandler]
    procedure H13(var P: TestPage "BG P13")
    var
        I: Integer;
        E: Boolean;
        V: Boolean;
    begin
        ChangeRow(Database::"BG Row");
        if Act = '' then begin
            Got += 'has=';
            for I := 1 to 4 do
                if TryRead13(P, I, E, V) then
                    AddFound(I, E, V)
                else
                    AddMissing(I);
            Got += ';';
        end else
            if not TryInvoke13(P, Act) then
                Got += 'invoke=!' + GetLastErrorCode() + ';';
    end;

    [TryFunction]
    local procedure TryRead13(var P: TestPage "BG P13"; I: Integer; var E: Boolean; var V: Boolean)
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
    local procedure TryInvoke13(var P: TestPage "BG P13"; Which: Text)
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

    local procedure One14(Form: Text; DoAct: Text) Result: Text
    var
        Row: Record "BG T14";
        Got2: Record "BG T14";
        Pg: Page "BG P14";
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
        Row.Grp := 'C';
        Got2."Code" := 'PRE';
        Got2.Name := 'caller';
        Got2.Grp := 'C';
        Act := DoAct;
        Got := '';
        if Act <> '' then
            Result := Act + '>';
        case Form of
            'S':
                begin
                    Ret := Page.RunModal(Page::"BG P14");
                    Got += 'ret=' + Format(Ret);
                end;
            'SR':
                begin
                    Ret := Page.RunModal(Page::"BG P14", Row);
                    Got += 'ret=' + Format(Ret) + ';rec=' + Row."Code" + '/' + Row.Name + '/' + Row.Grp + '/f=' + Row.GetFilter(Grp);
                end;
            'S0':
                begin
                    Ret := Page.RunModal(0, Row);
                    Got += 'ret=' + Format(Ret) + ';rec=' + Row."Code" + '/' + Row.Name + '/' + Row.Grp + '/f=' + Row.GetFilter(Grp);
                end;
            'VL':
                begin
                    Pg.LookupMode(true);
                    Ret := Pg.RunModal();
                    Pg.GetRecord(Got2);
                    Got += 'ret=' + Format(Ret) + ';get=' + Got2."Code" + '/' + Got2.Name + '/' + Got2.Grp + '/f=' + Got2.GetFilter(Grp);
                end;
        end;
        Result += Got + '|';
    end;

    [ModalPageHandler]
    procedure H14(var P: TestPage "BG P14")
    var
        I: Integer;
        E: Boolean;
        V: Boolean;
    begin
        if Act = '' then begin
            Got += 'has=';
            for I := 1 to 4 do
                if TryRead14(P, I, E, V) then
                    AddFound(I, E, V)
                else
                    AddMissing(I);
            Got += ';';
        end else
            if not TryInvoke14(P, Act) then
                Got += 'invoke=!' + GetLastErrorCode() + ';';
    end;

    [TryFunction]
    local procedure TryRead14(var P: TestPage "BG P14"; I: Integer; var E: Boolean; var V: Boolean)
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
    local procedure TryInvoke14(var P: TestPage "BG P14"; Which: Text)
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
