// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testaction/testaction-enabled-method
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/page/page-lookupmode-method
// Scope: in-scope (Cloud). TestPage in a ModalPageHandler.
// Fixtures used: own tables, pages and test codeunits of this file (Library Assert).
// Probe (values observed on BC 28.5). Area: when a lookup run of a page with PageType Document has a built-in OK,
//   and what OK().Enabled(), OK().Visible(), OK().Invoke() and the returned Action answer then.
// The pages have two fields in a group and no repeater, except one page with a repeater.
// The tests vary: how the page is run, the rows of the table, the record passed in, the OnFindRecord trigger
//   and Editable(false) on the page variable, and the repeater.
// With a repeater OK exists on an empty table (Rep_*_0). Without one it does not (Plain_*_0).
//   So the page type alone does not decide this.
// Related: pages/run-modal/BuiltinActionEnabled.al.
// local object: the page shapes are what the tests check
// BC versions: 27, 28, 29

table 75022 "PLO D Find Row"
{
    DataClassification = SystemMetadata;
    LookupPageId = "PLO D Find";
    fields
    {
        field(1; "Code"; Code[10]) { }
        field(2; Name; Text[30]) { }
    }
    keys { key(PK; "Code") { Clustered = true; } }
}

page 75154 "PLO D Find"
{
    PageType = Document;
    SourceTable = "PLO D Find Row";
    ApplicationArea = All;
    layout { area(Content) { group(G) { field("Code"; Rec."Code") { ApplicationArea = All; } field(Name; Rec.Name) { ApplicationArea = All; } } } }
    trigger OnFindRecord(Which: Text): Boolean
    begin
        exit(false);
    end;
}

table 75023 "PLO D Plain Row"
{
    DataClassification = SystemMetadata;
    LookupPageId = "PLO D Plain";
    fields
    {
        field(1; "Code"; Code[10]) { }
        field(2; Name; Text[30]) { }
    }
    keys { key(PK; "Code") { Clustered = true; } }
}

page 75155 "PLO D Plain"
{
    PageType = Document;
    SourceTable = "PLO D Plain Row";
    ApplicationArea = All;
    layout { area(Content) { group(G) { field("Code"; Rec."Code") { ApplicationArea = All; } field(Name; Rec.Name) { ApplicationArea = All; } } } }
}

table 75064 "PLO D Rep Row"
{
    DataClassification = SystemMetadata;
    LookupPageId = "PLO D Rep";
    fields
    {
        field(1; "Code"; Code[10]) { }
        field(2; Name; Text[30]) { }
    }
    keys { key(PK; "Code") { Clustered = true; } }
}

page 75209 "PLO D Rep"
{
    PageType = Document;
    SourceTable = "PLO D Rep Row";
    ApplicationArea = All;
    layout { area(Content) { repeater(Rows) { field("Code"; Rec."Code") { ApplicationArea = All; } field(Name; Rec.Name) { ApplicationArea = All; } } } }
}

codeunit 75011 "PLO D Lookup OK"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Out: Text;

    local procedure Initialize()
    var
        FindRow: Record "PLO D Find Row";
        PlainRow: Record "PLO D Plain Row";
        RepRow: Record "PLO D Rep Row";
    begin
        FindRow.DeleteAll();
        PlainRow.DeleteAll();
        RepRow.DeleteAll();
    end;

    [Test]
    [HandlerFunctions('H_Find')]
    procedure Find_VL_2()
    var
        Row: Record "PLO D Find Row";
        Pg: Page "PLO D Find";
        A: Action;
    begin
        Initialize();
        Row.Code := 'A'; Row.Insert();
        Row.Code := 'B'; Row.Insert();
        Commit();
        Out := '';
        Pg.LookupMode(true);
        A := Pg.RunModal();
        Assert.AreEqual('E=!TestActionNotFound;V=!TestActionNotFound;I=!TestActionNotFound;A=LookupCancel', Out + 'A=' + Format(A), 'OK of the page');
    end;

    [Test]
    [HandlerFunctions('H_Find')]
    procedure Find_VL_0()
    var
        Row: Record "PLO D Find Row";
        Pg: Page "PLO D Find";
        A: Action;
    begin
        Initialize();
        Commit();
        Out := '';
        Pg.LookupMode(true);
        A := Pg.RunModal();
        Assert.AreEqual('E=!TestActionNotFound;V=!TestActionNotFound;I=!TestActionNotFound;A=LookupCancel', Out + 'A=' + Format(A), 'OK of the page');
    end;

    [Test]
    [HandlerFunctions('H_Find')]
    procedure Find_VE_2()
    var
        Row: Record "PLO D Find Row";
        Pg: Page "PLO D Find";
        A: Action;
    begin
        Initialize();
        Row.Code := 'A'; Row.Insert();
        Row.Code := 'B'; Row.Insert();
        Commit();
        Out := '';
        Pg.Editable(false);
        Pg.LookupMode(true);
        A := Pg.RunModal();
        Assert.AreEqual('E=!TestActionNotFound;V=!TestActionNotFound;I=!TestActionNotFound;A=LookupCancel', Out + 'A=' + Format(A), 'OK of the page');
    end;

    [Test]
    [HandlerFunctions('H_Find')]
    procedure Find_VE_0()
    var
        Row: Record "PLO D Find Row";
        Pg: Page "PLO D Find";
        A: Action;
    begin
        Initialize();
        Commit();
        Out := '';
        Pg.Editable(false);
        Pg.LookupMode(true);
        A := Pg.RunModal();
        Assert.AreEqual('E=!TestActionNotFound;V=!TestActionNotFound;I=!TestActionNotFound;A=LookupCancel', Out + 'A=' + Format(A), 'OK of the page');
    end;

    [Test]
    [HandlerFunctions('H_Find')]
    procedure Find_S_2()
    var
        Row: Record "PLO D Find Row";
        Pg: Page "PLO D Find";
        A: Action;
    begin
        Initialize();
        Row.Code := 'A'; Row.Insert();
        Row.Code := 'B'; Row.Insert();
        Commit();
        Out := '';
        Row.Get('A');
        A := Page.RunModal(Page::"PLO D Find", Row);
        Assert.AreEqual('E=!TestActionNotFound;V=!TestActionNotFound;I=!TestActionNotFound;A=LookupCancel', Out + 'A=' + Format(A), 'OK of the page');
    end;

    [Test]
    [HandlerFunctions('H_Find')]
    procedure Find_S_0()
    var
        Row: Record "PLO D Find Row";
        Pg: Page "PLO D Find";
        A: Action;
    begin
        Initialize();
        Commit();
        Out := '';
        Clear(Row);
        A := Page.RunModal(Page::"PLO D Find", Row);
        Assert.AreEqual('E=!TestActionNotFound;V=!TestActionNotFound;I=!TestActionNotFound;A=LookupCancel', Out + 'A=' + Format(A), 'OK of the page');
    end;

    [Test]
    [HandlerFunctions('H_Find')]
    procedure Find_Z1_2()
    var
        Row: Record "PLO D Find Row";
        Pg: Page "PLO D Find";
        A: Action;
    begin
        Initialize();
        Row.Code := 'A'; Row.Insert();
        Row.Code := 'B'; Row.Insert();
        Commit();
        Out := '';
        Row.Get('A');
        A := Page.RunModal(0, Row);
        Assert.AreEqual('E=!TestActionNotFound;V=!TestActionNotFound;I=!TestActionNotFound;A=LookupCancel', Out + 'A=' + Format(A), 'OK of the page');
    end;

    [Test]
    [HandlerFunctions('H_Find')]
    procedure Find_Z0_2()
    var
        Row: Record "PLO D Find Row";
        Pg: Page "PLO D Find";
        A: Action;
    begin
        Initialize();
        Row.Code := 'A'; Row.Insert();
        Row.Code := 'B'; Row.Insert();
        Commit();
        Out := '';
        Clear(Row);
        Row.Code := 'NOPE';
        A := Page.RunModal(0, Row);
        Assert.AreEqual('E=!TestActionNotFound;V=!TestActionNotFound;I=!TestActionNotFound;A=LookupCancel', Out + 'A=' + Format(A), 'OK of the page');
    end;

    [Test]
    [HandlerFunctions('H_Find')]
    procedure Find_Z0_0()
    var
        Row: Record "PLO D Find Row";
        Pg: Page "PLO D Find";
        A: Action;
    begin
        Initialize();
        Commit();
        Out := '';
        Clear(Row);
        A := Page.RunModal(0, Row);
        Assert.AreEqual('E=!TestActionNotFound;V=!TestActionNotFound;I=!TestActionNotFound;A=LookupCancel', Out + 'A=' + Format(A), 'OK of the page');
    end;

    [Test]
    [HandlerFunctions('H_Plain')]
    procedure Plain_VL_2()
    var
        Row: Record "PLO D Plain Row";
        Pg: Page "PLO D Plain";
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
    [HandlerFunctions('H_Plain')]
    procedure Plain_VL_0()
    var
        Row: Record "PLO D Plain Row";
        Pg: Page "PLO D Plain";
        A: Action;
    begin
        Initialize();
        Commit();
        Out := '';
        Pg.LookupMode(true);
        A := Pg.RunModal();
        Assert.AreEqual('E=!TestActionNotFound;V=!TestActionNotFound;I=!TestActionNotFound;A=LookupCancel', Out + 'A=' + Format(A), 'OK of the page');
    end;

    [Test]
    [HandlerFunctions('H_Plain')]
    procedure Plain_VE_2()
    var
        Row: Record "PLO D Plain Row";
        Pg: Page "PLO D Plain";
        A: Action;
    begin
        Initialize();
        Row.Code := 'A'; Row.Insert();
        Row.Code := 'B'; Row.Insert();
        Commit();
        Out := '';
        Pg.Editable(false);
        Pg.LookupMode(true);
        A := Pg.RunModal();
        Assert.AreEqual('E=Yes;V=Yes;I=ok;A=LookupOK', Out + 'A=' + Format(A), 'OK of the page');
    end;

    [Test]
    [HandlerFunctions('H_Plain')]
    procedure Plain_VE_0()
    var
        Row: Record "PLO D Plain Row";
        Pg: Page "PLO D Plain";
        A: Action;
    begin
        Initialize();
        Commit();
        Out := '';
        Pg.Editable(false);
        Pg.LookupMode(true);
        A := Pg.RunModal();
        Assert.AreEqual('E=!TestActionNotFound;V=!TestActionNotFound;I=!TestActionNotFound;A=LookupCancel', Out + 'A=' + Format(A), 'OK of the page');
    end;

    [Test]
    [HandlerFunctions('H_Plain')]
    procedure Plain_S_2()
    var
        Row: Record "PLO D Plain Row";
        Pg: Page "PLO D Plain";
        A: Action;
    begin
        Initialize();
        Row.Code := 'A'; Row.Insert();
        Row.Code := 'B'; Row.Insert();
        Commit();
        Out := '';
        Row.Get('A');
        A := Page.RunModal(Page::"PLO D Plain", Row);
        Assert.AreEqual('E=Yes;V=Yes;I=ok;A=LookupOK', Out + 'A=' + Format(A), 'OK of the page');
    end;

    [Test]
    [HandlerFunctions('H_Plain')]
    procedure Plain_S_0()
    var
        Row: Record "PLO D Plain Row";
        Pg: Page "PLO D Plain";
        A: Action;
    begin
        Initialize();
        Commit();
        Out := '';
        Clear(Row);
        A := Page.RunModal(Page::"PLO D Plain", Row);
        Assert.AreEqual('E=!TestActionNotFound;V=!TestActionNotFound;I=!TestActionNotFound;A=LookupCancel', Out + 'A=' + Format(A), 'OK of the page');
    end;

    [Test]
    [HandlerFunctions('H_Plain')]
    procedure Plain_Z1_2()
    var
        Row: Record "PLO D Plain Row";
        Pg: Page "PLO D Plain";
        A: Action;
    begin
        Initialize();
        Row.Code := 'A'; Row.Insert();
        Row.Code := 'B'; Row.Insert();
        Commit();
        Out := '';
        Row.Get('A');
        A := Page.RunModal(0, Row);
        Assert.AreEqual('E=Yes;V=Yes;I=ok;A=LookupOK', Out + 'A=' + Format(A), 'OK of the page');
    end;

    [Test]
    [HandlerFunctions('H_Plain')]
    procedure Plain_Z0_2()
    var
        Row: Record "PLO D Plain Row";
        Pg: Page "PLO D Plain";
        A: Action;
    begin
        Initialize();
        Row.Code := 'A'; Row.Insert();
        Row.Code := 'B'; Row.Insert();
        Commit();
        Out := '';
        Clear(Row);
        Row.Code := 'NOPE';
        A := Page.RunModal(0, Row);
        Assert.AreEqual('E=Yes;V=Yes;I=ok;A=LookupOK', Out + 'A=' + Format(A), 'OK of the page');
    end;

    [Test]
    [HandlerFunctions('H_Plain')]
    procedure Plain_Z0_0()
    var
        Row: Record "PLO D Plain Row";
        Pg: Page "PLO D Plain";
        A: Action;
    begin
        Initialize();
        Commit();
        Out := '';
        Clear(Row);
        A := Page.RunModal(0, Row);
        Assert.AreEqual('E=!TestActionNotFound;V=!TestActionNotFound;I=!TestActionNotFound;A=LookupCancel', Out + 'A=' + Format(A), 'OK of the page');
    end;

    [ModalPageHandler]
    procedure H_Find(var P: TestPage "PLO D Find")
    var
        B: Boolean;
    begin
        if TryEnabled_Find(P, B) then Out += 'E=' + Format(B) + ';' else Out += 'E=!' + GetLastErrorCode() + ';';
        if TryVisible_Find(P, B) then Out += 'V=' + Format(B) + ';' else Out += 'V=!' + GetLastErrorCode() + ';';
        if TryInvoke_Find(P) then Out += 'I=ok;' else Out += 'I=!' + GetLastErrorCode() + ';';
    end;

    [TryFunction]
    local procedure TryEnabled_Find(var P: TestPage "PLO D Find"; var B: Boolean)
    begin
        B := P.OK().Enabled();
    end;

    [TryFunction]
    local procedure TryVisible_Find(var P: TestPage "PLO D Find"; var B: Boolean)
    begin
        B := P.OK().Visible();
    end;

    [TryFunction]
    local procedure TryInvoke_Find(var P: TestPage "PLO D Find")
    begin
        P.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure H_Plain(var P: TestPage "PLO D Plain")
    var
        B: Boolean;
    begin
        if TryEnabled_Plain(P, B) then Out += 'E=' + Format(B) + ';' else Out += 'E=!' + GetLastErrorCode() + ';';
        if TryVisible_Plain(P, B) then Out += 'V=' + Format(B) + ';' else Out += 'V=!' + GetLastErrorCode() + ';';
        if TryInvoke_Plain(P) then Out += 'I=ok;' else Out += 'I=!' + GetLastErrorCode() + ';';
    end;

    [TryFunction]
    local procedure TryEnabled_Plain(var P: TestPage "PLO D Plain"; var B: Boolean)
    begin
        B := P.OK().Enabled();
    end;

    [TryFunction]
    local procedure TryVisible_Plain(var P: TestPage "PLO D Plain"; var B: Boolean)
    begin
        B := P.OK().Visible();
    end;

    [TryFunction]
    local procedure TryInvoke_Plain(var P: TestPage "PLO D Plain")
    begin
        P.OK().Invoke();
    end;

    [Test]
    [HandlerFunctions('H_Rep')]
    procedure Rep_S_2()
    var
        Row: Record "PLO D Rep Row";
        Pg: Page "PLO D Rep";
        A: Action;
    begin
        Initialize();
        Row.Code := 'A'; Row.Insert();
        Row.Code := 'B'; Row.Insert();
        Commit();
        Out := '';
        Row.Get('A');
        A := Page.RunModal(Page::"PLO D Rep", Row);
        Assert.AreEqual('E=Yes;V=Yes;I=ok;A=LookupOK', Out + 'A=' + Format(A), 'OK of the page');
    end;

    [Test]
    [HandlerFunctions('H_Rep')]
    procedure Rep_S_0()
    var
        Row: Record "PLO D Rep Row";
        Pg: Page "PLO D Rep";
        A: Action;
    begin
        Initialize();
        Commit();
        Out := '';
        Clear(Row);
        A := Page.RunModal(Page::"PLO D Rep", Row);
        Assert.AreEqual('E=Yes;V=Yes;I=ok;A=LookupOK', Out + 'A=' + Format(A), 'OK of the page');
    end;

    [Test]
    [HandlerFunctions('H_Rep')]
    procedure Rep_VL_2()
    var
        Row: Record "PLO D Rep Row";
        Pg: Page "PLO D Rep";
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
        Row: Record "PLO D Rep Row";
        Pg: Page "PLO D Rep";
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
        Row: Record "PLO D Rep Row";
        Pg: Page "PLO D Rep";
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
    procedure H_Rep(var P: TestPage "PLO D Rep")
    var
        B: Boolean;
    begin
        if TryEnabled_Rep(P, B) then Out += 'E=' + Format(B) + ';' else Out += 'E=!' + GetLastErrorCode() + ';';
        if TryVisible_Rep(P, B) then Out += 'V=' + Format(B) + ';' else Out += 'V=!' + GetLastErrorCode() + ';';
        if TryInvoke_Rep(P) then Out += 'I=ok;' else Out += 'I=!' + GetLastErrorCode() + ';';
    end;

    [TryFunction]
    local procedure TryEnabled_Rep(var P: TestPage "PLO D Rep"; var B: Boolean)
    begin
        B := P.OK().Enabled();
    end;

    [TryFunction]
    local procedure TryVisible_Rep(var P: TestPage "PLO D Rep"; var B: Boolean)
    begin
        B := P.OK().Visible();
    end;

    [TryFunction]
    local procedure TryInvoke_Rep(var P: TestPage "PLO D Rep")
    begin
        P.OK().Invoke();
    end;
}
