// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testaction/testaction-enabled-method
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/page/page-lookupmode-method
// Scope: in-scope (Cloud). TestPage in a ModalPageHandler.
// Fixtures used: own tables, pages and test codeunits of this file (Library Assert).
// Probe (values observed on BC 28.5). Area: when a lookup run of a page with PageType ListPlus has a built-in OK,
//   and what OK().Enabled(), OK().Visible(), OK().Invoke() and the returned Action answer then.
// The pages have a repeater.
// The tests vary: how the page is run, the rows of the table, the record passed in, the OnFindRecord trigger
//   and Editable(false) on the page variable.
// Related: pages/run-modal/BuiltinActionEnabled.al.
// local object: the page shapes are what the tests check
// BC versions: 27, 28, 29

table 75024 "PLO P Find Row"
{
    DataClassification = SystemMetadata;
    LookupPageId = "PLO P Find";
    fields
    {
        field(1; "Code"; Code[10]) { }
        field(2; Name; Text[30]) { }
    }
    keys { key(PK; "Code") { Clustered = true; } }
}

page 75158 "PLO P Find"
{
    PageType = ListPlus;
    SourceTable = "PLO P Find Row";
    ApplicationArea = All;
    layout { area(Content) { repeater(Rows) { field("Code"; Rec."Code") { ApplicationArea = All; } field(Name; Rec.Name) { ApplicationArea = All; } } } }
    trigger OnFindRecord(Which: Text): Boolean
    begin
        exit(false);
    end;
}

table 75025 "PLO P Plain Row"
{
    DataClassification = SystemMetadata;
    LookupPageId = "PLO P Plain";
    fields
    {
        field(1; "Code"; Code[10]) { }
        field(2; Name; Text[30]) { }
    }
    keys { key(PK; "Code") { Clustered = true; } }
}

page 75160 "PLO P Plain"
{
    PageType = ListPlus;
    SourceTable = "PLO P Plain Row";
    ApplicationArea = All;
    layout { area(Content) { repeater(Rows) { field("Code"; Rec."Code") { ApplicationArea = All; } field(Name; Rec.Name) { ApplicationArea = All; } } } }
}

codeunit 75012 "PLO P Lookup OK"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Out: Text;

    local procedure Initialize()
    var
        FindRow: Record "PLO P Find Row";
        PlainRow: Record "PLO P Plain Row";
    begin
        FindRow.DeleteAll();
        PlainRow.DeleteAll();
    end;

    [Test]
    [HandlerFunctions('H_Find')]
    procedure Find_VL_2()
    var
        Row: Record "PLO P Find Row";
        Pg: Page "PLO P Find";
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
    [HandlerFunctions('H_Find')]
    procedure Find_VL_0()
    var
        Row: Record "PLO P Find Row";
        Pg: Page "PLO P Find";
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
    [HandlerFunctions('H_Find')]
    procedure Find_VE_2()
    var
        Row: Record "PLO P Find Row";
        Pg: Page "PLO P Find";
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
        Row: Record "PLO P Find Row";
        Pg: Page "PLO P Find";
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
        Row: Record "PLO P Find Row";
        Pg: Page "PLO P Find";
        A: Action;
    begin
        Initialize();
        Row.Code := 'A'; Row.Insert();
        Row.Code := 'B'; Row.Insert();
        Commit();
        Out := '';
        Row.Get('A');
        A := Page.RunModal(Page::"PLO P Find", Row);
        Assert.AreEqual('E=Yes;V=Yes;I=ok;A=LookupOK', Out + 'A=' + Format(A), 'OK of the page');
    end;

    [Test]
    [HandlerFunctions('H_Find')]
    procedure Find_S_0()
    var
        Row: Record "PLO P Find Row";
        Pg: Page "PLO P Find";
        A: Action;
    begin
        Initialize();
        Commit();
        Out := '';
        Clear(Row);
        A := Page.RunModal(Page::"PLO P Find", Row);
        Assert.AreEqual('E=Yes;V=Yes;I=ok;A=LookupOK', Out + 'A=' + Format(A), 'OK of the page');
    end;

    [Test]
    [HandlerFunctions('H_Find')]
    procedure Find_Z1_2()
    var
        Row: Record "PLO P Find Row";
        Pg: Page "PLO P Find";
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
    [HandlerFunctions('H_Find')]
    procedure Find_Z0_2()
    var
        Row: Record "PLO P Find Row";
        Pg: Page "PLO P Find";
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
    [HandlerFunctions('H_Find')]
    procedure Find_Z0_0()
    var
        Row: Record "PLO P Find Row";
        Pg: Page "PLO P Find";
        A: Action;
    begin
        Initialize();
        Commit();
        Out := '';
        Clear(Row);
        A := Page.RunModal(0, Row);
        Assert.AreEqual('E=Yes;V=Yes;I=ok;A=LookupOK', Out + 'A=' + Format(A), 'OK of the page');
    end;

    [Test]
    [HandlerFunctions('H_Plain')]
    procedure Plain_VL_2()
    var
        Row: Record "PLO P Plain Row";
        Pg: Page "PLO P Plain";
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
        Row: Record "PLO P Plain Row";
        Pg: Page "PLO P Plain";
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
    [HandlerFunctions('H_Plain')]
    procedure Plain_VE_2()
    var
        Row: Record "PLO P Plain Row";
        Pg: Page "PLO P Plain";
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
        Row: Record "PLO P Plain Row";
        Pg: Page "PLO P Plain";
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
        Row: Record "PLO P Plain Row";
        Pg: Page "PLO P Plain";
        A: Action;
    begin
        Initialize();
        Row.Code := 'A'; Row.Insert();
        Row.Code := 'B'; Row.Insert();
        Commit();
        Out := '';
        Row.Get('A');
        A := Page.RunModal(Page::"PLO P Plain", Row);
        Assert.AreEqual('E=Yes;V=Yes;I=ok;A=LookupOK', Out + 'A=' + Format(A), 'OK of the page');
    end;

    [Test]
    [HandlerFunctions('H_Plain')]
    procedure Plain_S_0()
    var
        Row: Record "PLO P Plain Row";
        Pg: Page "PLO P Plain";
        A: Action;
    begin
        Initialize();
        Commit();
        Out := '';
        Clear(Row);
        A := Page.RunModal(Page::"PLO P Plain", Row);
        Assert.AreEqual('E=Yes;V=Yes;I=ok;A=LookupOK', Out + 'A=' + Format(A), 'OK of the page');
    end;

    [Test]
    [HandlerFunctions('H_Plain')]
    procedure Plain_Z1_2()
    var
        Row: Record "PLO P Plain Row";
        Pg: Page "PLO P Plain";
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
        Row: Record "PLO P Plain Row";
        Pg: Page "PLO P Plain";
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
        Row: Record "PLO P Plain Row";
        Pg: Page "PLO P Plain";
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
    procedure H_Find(var P: TestPage "PLO P Find")
    var
        B: Boolean;
    begin
        if TryEnabled_Find(P, B) then Out += 'E=' + Format(B) + ';' else Out += 'E=!' + GetLastErrorCode() + ';';
        if TryVisible_Find(P, B) then Out += 'V=' + Format(B) + ';' else Out += 'V=!' + GetLastErrorCode() + ';';
        if TryInvoke_Find(P) then Out += 'I=ok;' else Out += 'I=!' + GetLastErrorCode() + ';';
    end;

    [TryFunction]
    local procedure TryEnabled_Find(var P: TestPage "PLO P Find"; var B: Boolean)
    begin
        B := P.OK().Enabled();
    end;

    [TryFunction]
    local procedure TryVisible_Find(var P: TestPage "PLO P Find"; var B: Boolean)
    begin
        B := P.OK().Visible();
    end;

    [TryFunction]
    local procedure TryInvoke_Find(var P: TestPage "PLO P Find")
    begin
        P.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure H_Plain(var P: TestPage "PLO P Plain")
    var
        B: Boolean;
    begin
        if TryEnabled_Plain(P, B) then Out += 'E=' + Format(B) + ';' else Out += 'E=!' + GetLastErrorCode() + ';';
        if TryVisible_Plain(P, B) then Out += 'V=' + Format(B) + ';' else Out += 'V=!' + GetLastErrorCode() + ';';
        if TryInvoke_Plain(P) then Out += 'I=ok;' else Out += 'I=!' + GetLastErrorCode() + ';';
    end;

    [TryFunction]
    local procedure TryEnabled_Plain(var P: TestPage "PLO P Plain"; var B: Boolean)
    begin
        B := P.OK().Enabled();
    end;

    [TryFunction]
    local procedure TryVisible_Plain(var P: TestPage "PLO P Plain"; var B: Boolean)
    begin
        B := P.OK().Visible();
    end;

    [TryFunction]
    local procedure TryInvoke_Plain(var P: TestPage "PLO P Plain")
    begin
        P.OK().Invoke();
    end;

}
