// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testaction/testaction-enabled-method
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/page/page-lookupmode-method
// Scope: in-scope (Cloud). TestPage in a ModalPageHandler.
// Fixtures used: own tables, pages and test codeunits of this file (Library Assert).
// Probe (values observed on BC 28.5). Area: when a lookup run of a page with PageType Card has a built-in OK,
//   and what OK().Enabled(), OK().Visible(), OK().Invoke() and the returned Action answer then.
// One page has two fields and no repeater, one has a repeater.
// The tests vary: run mode and rows on the page with a repeater; the handler changes the row or sets a filter before it reads OK
//   on the page without one.
// With a repeater OK exists on an empty table (Rep_*_0). The pages of LookupOkShapesCard.al have
//   no repeater and no OK there (Plain_*_0). So the page type alone does not decide this.
// Related: pages/run-modal/BuiltinActionEnabled.al.
// local object: the page shapes are what the tests check
// BC versions: 27, 28, 29

table 75063 "PLQ C Rep Row"
{
    DataClassification = SystemMetadata;
    LookupPageId = "PLQ C Rep";
    fields
    {
        field(1; "Code"; Code[10]) { }
        field(2; Name; Text[30]) { }
    }
    keys { key(PK; "Code") { Clustered = true; } }
}

page 75208 "PLQ C Rep"
{
    PageType = Card;
    SourceTable = "PLQ C Rep Row";
    ApplicationArea = All;
    layout { area(Content) { repeater(Rows) { field("Code"; Rec."Code") { ApplicationArea = All; } field(Name; Rec.Name) { ApplicationArea = All; } } } }
}

table 75021 "PLQ C Md Row"
{
    DataClassification = SystemMetadata;
    LookupPageId = "PLQ C Md";
    fields
    {
        field(1; "Code"; Code[10]) { }
        field(2; Name; Text[30]) { }
    }
    keys { key(PK; "Code") { Clustered = true; } }
}

page 75153 "PLQ C Md"
{
    PageType = Card;
    SourceTable = "PLQ C Md Row";
    ApplicationArea = All;
    layout { area(Content) { field("Code"; Rec."Code") { ApplicationArea = All; } field(Name; Rec.Name) { ApplicationArea = All; } } }
}

codeunit 75007 "PLQ C Lookup OK"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Out: Text;

    local procedure Initialize()
    var
        RepRow: Record "PLQ C Rep Row";
        MdRow: Record "PLQ C Md Row";
    begin
        RepRow.DeleteAll();
        MdRow.DeleteAll();
    end;

    [Test]
    [HandlerFunctions('H_MdGMod')]
    procedure MdGMod_S_1()
    var
        Row: Record "PLQ C Md Row";
        Pg: Page "PLQ C Md";
        A: Action;
    begin
        Initialize();
        Row.Code := 'A'; Row.Insert();
        Commit();
        Out := '';
        Row.Get('A');
        Row.SetRange(Name, '');
        A := Page.RunModal(Page::"PLQ C Md", Row);
        Assert.AreEqual('E=Yes;V=Yes;I=ok;A=LookupOK', Out + 'A=' + Format(A), 'OK of the page');
    end;

    [Test]
    [HandlerFunctions('H_MdGMod')]
    procedure MdGMod_VL_1()
    var
        Row: Record "PLQ C Md Row";
        Pg: Page "PLQ C Md";
        A: Action;
    begin
        Initialize();
        Row.Code := 'A'; Row.Insert();
        Commit();
        Out := '';
        Row.SetRange(Name, '');
        Pg.SetTableView(Row);
        Pg.LookupMode(true);
        A := Pg.RunModal();
        Assert.AreEqual('E=Yes;V=Yes;I=ok;A=LookupOK', Out + 'A=' + Format(A), 'OK of the page');
    end;

    [Test]
    [HandlerFunctions('H_MdGFil')]
    procedure MdGFil_S_1()
    var
        Row: Record "PLQ C Md Row";
        Pg: Page "PLQ C Md";
        A: Action;
    begin
        Initialize();
        Row.Code := 'A'; Row.Insert();
        Commit();
        Out := '';
        Row.Get('A');
        Row.SetRange(Name, '');
        A := Page.RunModal(Page::"PLQ C Md", Row);
        Assert.AreEqual('E=!TestActionNotFound;V=!TestActionNotFound;I=!TestActionNotFound;A=LookupCancel', Out + 'A=' + Format(A), 'OK of the page');
    end;

    [Test]
    [HandlerFunctions('H_MdGFil')]
    procedure MdGFil_VL_1()
    var
        Row: Record "PLQ C Md Row";
        Pg: Page "PLQ C Md";
        A: Action;
    begin
        Initialize();
        Row.Code := 'A'; Row.Insert();
        Commit();
        Out := '';
        Row.SetRange(Name, '');
        Pg.SetTableView(Row);
        Pg.LookupMode(true);
        A := Pg.RunModal();
        Assert.AreEqual('E=!TestActionNotFound;V=!TestActionNotFound;I=!TestActionNotFound;A=LookupCancel', Out + 'A=' + Format(A), 'OK of the page');
    end;

    [ModalPageHandler]
    procedure H_MdGFil(var P: TestPage "PLQ C Md")
    var
        B: Boolean;
    begin
        P.Filter.SetFilter(Name, 'z');
        if TryEnabled_Md(P, B) then Out += 'E=' + Format(B) + ';' else Out += 'E=!' + GetLastErrorCode() + ';';
        if TryVisible_Md(P, B) then Out += 'V=' + Format(B) + ';' else Out += 'V=!' + GetLastErrorCode() + ';';
        if TryInvoke_Md(P) then Out += 'I=ok;' else Out += 'I=!' + GetLastErrorCode() + ';';
    end;

    [ModalPageHandler]
    procedure H_MdGMod(var P: TestPage "PLQ C Md")
    var
        Other: Record "PLQ C Md Row";
        B: Boolean;
    begin
        Other.Get('A');
        Other.Name := 'z';
        Other.Modify();
        if TryEnabled_Md(P, B) then Out += 'E=' + Format(B) + ';' else Out += 'E=!' + GetLastErrorCode() + ';';
        if TryVisible_Md(P, B) then Out += 'V=' + Format(B) + ';' else Out += 'V=!' + GetLastErrorCode() + ';';
        if TryInvoke_Md(P) then Out += 'I=ok;' else Out += 'I=!' + GetLastErrorCode() + ';';
    end;

    [TryFunction]
    local procedure TryEnabled_Md(var P: TestPage "PLQ C Md"; var B: Boolean)
    begin
        B := P.OK().Enabled();
    end;

    [TryFunction]
    local procedure TryVisible_Md(var P: TestPage "PLQ C Md"; var B: Boolean)
    begin
        B := P.OK().Visible();
    end;

    [TryFunction]
    local procedure TryInvoke_Md(var P: TestPage "PLQ C Md")
    begin
        P.OK().Invoke();
    end;

    [Test]
    [HandlerFunctions('H_Rep')]
    procedure Rep_S_2()
    var
        Row: Record "PLQ C Rep Row";
        Pg: Page "PLQ C Rep";
        A: Action;
    begin
        Initialize();
        Row.Code := 'A'; Row.Insert();
        Row.Code := 'B'; Row.Insert();
        Commit();
        Out := '';
        Row.Get('A');
        A := Page.RunModal(Page::"PLQ C Rep", Row);
        Assert.AreEqual('E=Yes;V=Yes;I=ok;A=LookupOK', Out + 'A=' + Format(A), 'OK of the page');
    end;

    [Test]
    [HandlerFunctions('H_Rep')]
    procedure Rep_S_0()
    var
        Row: Record "PLQ C Rep Row";
        Pg: Page "PLQ C Rep";
        A: Action;
    begin
        Initialize();
        Commit();
        Out := '';
        Clear(Row);
        A := Page.RunModal(Page::"PLQ C Rep", Row);
        Assert.AreEqual('E=Yes;V=Yes;I=ok;A=LookupOK', Out + 'A=' + Format(A), 'OK of the page');
    end;

    [Test]
    [HandlerFunctions('H_Rep')]
    procedure Rep_VL_2()
    var
        Row: Record "PLQ C Rep Row";
        Pg: Page "PLQ C Rep";
        A: Action;
    begin
        Initialize();
        Row.Code := 'A'; Row.Insert();
        Row.Code := 'B'; Row.Insert();
        Commit();
        Out := '';
        Pg.LookupMode(true);
        A := Pg.RunModal();
        Assert.AreEqual('E=Yes;V=Yes;I=ok;A=LookupOK', Out + 'A=' + Format(A), 'OK of the page');
    end;

    [Test]
    [HandlerFunctions('H_Rep')]
    procedure Rep_VL_0()
    var
        Row: Record "PLQ C Rep Row";
        Pg: Page "PLQ C Rep";
        A: Action;
    begin
        Initialize();
        Commit();
        Out := '';
        Pg.LookupMode(true);
        A := Pg.RunModal();
        Assert.AreEqual('E=Yes;V=Yes;I=ok;A=LookupOK', Out + 'A=' + Format(A), 'OK of the page');
    end;

    [Test]
    [HandlerFunctions('H_Rep')]
    procedure Rep_Z0_0()
    var
        Row: Record "PLQ C Rep Row";
        Pg: Page "PLQ C Rep";
        A: Action;
    begin
        Initialize();
        Commit();
        Out := '';
        Clear(Row);
        A := Page.RunModal(0, Row);
        Assert.AreEqual('E=Yes;V=Yes;I=ok;A=LookupOK', Out + 'A=' + Format(A), 'OK of the page');
    end;

    [ModalPageHandler]
    procedure H_Rep(var P: TestPage "PLQ C Rep")
    var
        B: Boolean;
    begin
        if TryEnabled_Rep(P, B) then Out += 'E=' + Format(B) + ';' else Out += 'E=!' + GetLastErrorCode() + ';';
        if TryVisible_Rep(P, B) then Out += 'V=' + Format(B) + ';' else Out += 'V=!' + GetLastErrorCode() + ';';
        if TryInvoke_Rep(P) then Out += 'I=ok;' else Out += 'I=!' + GetLastErrorCode() + ';';
    end;

    [TryFunction]
    local procedure TryEnabled_Rep(var P: TestPage "PLQ C Rep"; var B: Boolean)
    begin
        B := P.OK().Enabled();
    end;

    [TryFunction]
    local procedure TryVisible_Rep(var P: TestPage "PLQ C Rep"; var B: Boolean)
    begin
        B := P.OK().Visible();
    end;

    [TryFunction]
    local procedure TryInvoke_Rep(var P: TestPage "PLQ C Rep")
    begin
        P.OK().Invoke();
    end;
}
