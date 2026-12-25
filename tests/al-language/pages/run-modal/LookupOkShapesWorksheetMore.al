// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testaction/testaction-enabled-method
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/page/page-lookupmode-method
// Scope: in-scope (Cloud). TestPage in a ModalPageHandler.
// Fixtures used: own tables, pages and test codeunits of this file (Library Assert).
// Probe (values observed on BC 28.5). Area: when a lookup run of a page with PageType Worksheet has a built-in OK,
//   and what OK().Enabled(), OK().Visible(), OK().Invoke() and the returned Action answer then.
// The pages differ in the layout and in one property.
// The tests vary: where the repeater is (alone, beside a field, in a group, none), OnFindRecord on a page
//   with no repeater, and InsertAllowed, ModifyAllowed or Editable set to false on the page.
// Related: pages/run-modal/BuiltinActionEnabled.al.
// local object: the page shapes are what the tests check
// BC versions: 27, 28, 29

table 75040 "PLQ W Rep Row"
{
    DataClassification = SystemMetadata;
    LookupPageId = "PLQ W Rep";
    fields
    {
        field(1; "Code"; Code[10]) { }
        field(2; Name; Text[30]) { }
    }
    keys { key(PK; "Code") { Clustered = true; } }
}

page 75185 "PLQ W Rep"
{
    PageType = Worksheet;
    SourceTable = "PLQ W Rep Row";
    ApplicationArea = All;
    layout { area(Content) { repeater(Rows) { field("Code"; Rec."Code") { ApplicationArea = All; } field(Name; Rec.Name) { ApplicationArea = All; } } } }
}

table 75041 "PLQ W NoRep Row"
{
    DataClassification = SystemMetadata;
    LookupPageId = "PLQ W NoRep";
    fields
    {
        field(1; "Code"; Code[10]) { }
        field(2; Name; Text[30]) { }
    }
    keys { key(PK; "Code") { Clustered = true; } }
}

page 75186 "PLQ W NoRep"
{
    PageType = Worksheet;
    SourceTable = "PLQ W NoRep Row";
    ApplicationArea = All;
    layout { area(Content) { field("Code"; Rec."Code") { ApplicationArea = All; } field(Name; Rec.Name) { ApplicationArea = All; } } }
}

table 75043 "PLQ W Mix Row"
{
    DataClassification = SystemMetadata;
    LookupPageId = "PLQ W Mix";
    fields
    {
        field(1; "Code"; Code[10]) { }
        field(2; Name; Text[30]) { }
    }
    keys { key(PK; "Code") { Clustered = true; } }
}

page 75187 "PLQ W Mix"
{
    PageType = Worksheet;
    SourceTable = "PLQ W Mix Row";
    ApplicationArea = All;
    layout { area(Content) { field(Head; Rec."Code") { ApplicationArea = All; } repeater(Rows) { field("Code"; Rec."Code") { ApplicationArea = All; } field(Name; Rec.Name) { ApplicationArea = All; } } } }
}

table 75044 "PLQ W Grp Row"
{
    DataClassification = SystemMetadata;
    LookupPageId = "PLQ W Grp";
    fields
    {
        field(1; "Code"; Code[10]) { }
        field(2; Name; Text[30]) { }
    }
    keys { key(PK; "Code") { Clustered = true; } }
}

page 75188 "PLQ W Grp"
{
    PageType = Worksheet;
    SourceTable = "PLQ W Grp Row";
    ApplicationArea = All;
    layout { area(Content) { group(G) { repeater(Rows) { field("Code"; Rec."Code") { ApplicationArea = All; } field(Name; Rec.Name) { ApplicationArea = All; } } } } }
}

table 75045 "PLQ W FindNoRep Row"
{
    DataClassification = SystemMetadata;
    LookupPageId = "PLQ W FindNoRep";
    fields
    {
        field(1; "Code"; Code[10]) { }
        field(2; Name; Text[30]) { }
    }
    keys { key(PK; "Code") { Clustered = true; } }
}

page 75189 "PLQ W FindNoRep"
{
    PageType = Worksheet;
    SourceTable = "PLQ W FindNoRep Row";
    ApplicationArea = All;
    layout { area(Content) { field("Code"; Rec."Code") { ApplicationArea = All; } field(Name; Rec.Name) { ApplicationArea = All; } } }
    trigger OnFindRecord(Which: Text): Boolean
    begin
        exit(false);
    end;
}

table 75046 "PLQ W NoIns Row"
{
    DataClassification = SystemMetadata;
    LookupPageId = "PLQ W NoIns";
    fields
    {
        field(1; "Code"; Code[10]) { }
        field(2; Name; Text[30]) { }
    }
    keys { key(PK; "Code") { Clustered = true; } }
}

page 75190 "PLQ W NoIns"
{
    PageType = Worksheet;
    SourceTable = "PLQ W NoIns Row";
    ApplicationArea = All;
    InsertAllowed = false;
    layout { area(Content) { repeater(Rows) { field("Code"; Rec."Code") { ApplicationArea = All; } field(Name; Rec.Name) { ApplicationArea = All; } } } }
}

table 75047 "PLQ W NoEd Row"
{
    DataClassification = SystemMetadata;
    LookupPageId = "PLQ W NoEd";
    fields
    {
        field(1; "Code"; Code[10]) { }
        field(2; Name; Text[30]) { }
    }
    keys { key(PK; "Code") { Clustered = true; } }
}

page 75191 "PLQ W NoEd"
{
    PageType = Worksheet;
    SourceTable = "PLQ W NoEd Row";
    ApplicationArea = All;
    Editable = false;
    layout { area(Content) { repeater(Rows) { field("Code"; Rec."Code") { ApplicationArea = All; } field(Name; Rec.Name) { ApplicationArea = All; } } } }
}

table 75048 "PLQ W NoMod Row"
{
    DataClassification = SystemMetadata;
    LookupPageId = "PLQ W NoMod";
    fields
    {
        field(1; "Code"; Code[10]) { }
        field(2; Name; Text[30]) { }
    }
    keys { key(PK; "Code") { Clustered = true; } }
}

page 75192 "PLQ W NoMod"
{
    PageType = Worksheet;
    SourceTable = "PLQ W NoMod Row";
    ApplicationArea = All;
    ModifyAllowed = false;
    layout { area(Content) { repeater(Rows) { field("Code"; Rec."Code") { ApplicationArea = All; } field(Name; Rec.Name) { ApplicationArea = All; } } } }
}

codeunit 75027 "PLQ W Lookup OK"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Out: Text;

    local procedure Initialize()
    var
        RepRow: Record "PLQ W Rep Row";
        NoRepRow: Record "PLQ W NoRep Row";
        MixRow: Record "PLQ W Mix Row";
        GrpRow: Record "PLQ W Grp Row";
        FindNoRepRow: Record "PLQ W FindNoRep Row";
        NoInsRow: Record "PLQ W NoIns Row";
        NoEdRow: Record "PLQ W NoEd Row";
        NoModRow: Record "PLQ W NoMod Row";
    begin
        RepRow.DeleteAll();
        NoRepRow.DeleteAll();
        MixRow.DeleteAll();
        GrpRow.DeleteAll();
        FindNoRepRow.DeleteAll();
        NoInsRow.DeleteAll();
        NoEdRow.DeleteAll();
        NoModRow.DeleteAll();
    end;

    [Test]
    [HandlerFunctions('H_Rep')]
    procedure Rep_S_0()
    var
        Row: Record "PLQ W Rep Row";
        Pg: Page "PLQ W Rep";
        A: Action;
    begin
        Initialize();
        Commit();
        Out := '';
        Clear(Row);
        A := Page.RunModal(Page::"PLQ W Rep", Row);
        Assert.AreEqual('E=Yes;V=Yes;I=ok;A=LookupOK', Out + 'A=' + Format(A), 'OK of the page');
    end;

    [Test]
    [HandlerFunctions('H_Rep')]
    procedure Rep_VL_0()
    var
        Row: Record "PLQ W Rep Row";
        Pg: Page "PLQ W Rep";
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
        Row: Record "PLQ W Rep Row";
        Pg: Page "PLQ W Rep";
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
    [HandlerFunctions('H_RepFilt')]
    procedure RepFilt_S_2()
    var
        Row: Record "PLQ W Rep Row";
        Pg: Page "PLQ W Rep";
        A: Action;
    begin
        Initialize();
        Row.Code := 'A'; Row.Insert();
        Row.Code := 'B'; Row.Insert();
        Commit();
        Out := '';
        Row.Get('A');
        A := Page.RunModal(Page::"PLQ W Rep", Row);
        Assert.AreEqual('E=Yes;V=Yes;I=ok;A=LookupOK', Out + 'A=' + Format(A), 'OK of the page');
    end;

    [Test]
    [HandlerFunctions('H_RepFilt')]
    procedure RepFilt_VL_2()
    var
        Row: Record "PLQ W Rep Row";
        Pg: Page "PLQ W Rep";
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
    [HandlerFunctions('H_NoRep')]
    procedure NoRep_S_0()
    var
        Row: Record "PLQ W NoRep Row";
        Pg: Page "PLQ W NoRep";
        A: Action;
    begin
        Initialize();
        Commit();
        Out := '';
        Clear(Row);
        A := Page.RunModal(Page::"PLQ W NoRep", Row);
        Assert.AreEqual('E=!TestActionNotFound;V=!TestActionNotFound;I=!TestActionNotFound;A=LookupCancel', Out + 'A=' + Format(A), 'OK of the page');
    end;

    [Test]
    [HandlerFunctions('H_NoRep')]
    procedure NoRep_VL_0()
    var
        Row: Record "PLQ W NoRep Row";
        Pg: Page "PLQ W NoRep";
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
    [HandlerFunctions('H_NoRep')]
    procedure NoRep_Z0_0()
    var
        Row: Record "PLQ W NoRep Row";
        Pg: Page "PLQ W NoRep";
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
    [HandlerFunctions('H_NoRepFilt')]
    procedure NoRepFilt_S_2()
    var
        Row: Record "PLQ W NoRep Row";
        Pg: Page "PLQ W NoRep";
        A: Action;
    begin
        Initialize();
        Row.Code := 'A'; Row.Insert();
        Row.Code := 'B'; Row.Insert();
        Commit();
        Out := '';
        Row.Get('A');
        A := Page.RunModal(Page::"PLQ W NoRep", Row);
        Assert.AreEqual('E=!TestActionNotFound;V=!TestActionNotFound;I=!TestActionNotFound;A=LookupCancel', Out + 'A=' + Format(A), 'OK of the page');
    end;

    [Test]
    [HandlerFunctions('H_NoRepFilt')]
    procedure NoRepFilt_VL_2()
    var
        Row: Record "PLQ W NoRep Row";
        Pg: Page "PLQ W NoRep";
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
    [HandlerFunctions('H_Mix')]
    procedure Mix_S_0()
    var
        Row: Record "PLQ W Mix Row";
        Pg: Page "PLQ W Mix";
        A: Action;
    begin
        Initialize();
        Commit();
        Out := '';
        Clear(Row);
        A := Page.RunModal(Page::"PLQ W Mix", Row);
        Assert.AreEqual('E=Yes;V=Yes;I=ok;A=LookupOK', Out + 'A=' + Format(A), 'OK of the page');
    end;

    [Test]
    [HandlerFunctions('H_Mix')]
    procedure Mix_VL_0()
    var
        Row: Record "PLQ W Mix Row";
        Pg: Page "PLQ W Mix";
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
    [HandlerFunctions('H_Mix')]
    procedure Mix_Z0_0()
    var
        Row: Record "PLQ W Mix Row";
        Pg: Page "PLQ W Mix";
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
    [HandlerFunctions('H_MixFilt')]
    procedure MixFilt_S_2()
    var
        Row: Record "PLQ W Mix Row";
        Pg: Page "PLQ W Mix";
        A: Action;
    begin
        Initialize();
        Row.Code := 'A'; Row.Insert();
        Row.Code := 'B'; Row.Insert();
        Commit();
        Out := '';
        Row.Get('A');
        A := Page.RunModal(Page::"PLQ W Mix", Row);
        Assert.AreEqual('E=Yes;V=Yes;I=ok;A=LookupOK', Out + 'A=' + Format(A), 'OK of the page');
    end;

    [Test]
    [HandlerFunctions('H_MixFilt')]
    procedure MixFilt_VL_2()
    var
        Row: Record "PLQ W Mix Row";
        Pg: Page "PLQ W Mix";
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
    [HandlerFunctions('H_Grp')]
    procedure Grp_S_0()
    var
        Row: Record "PLQ W Grp Row";
        Pg: Page "PLQ W Grp";
        A: Action;
    begin
        Initialize();
        Commit();
        Out := '';
        Clear(Row);
        A := Page.RunModal(Page::"PLQ W Grp", Row);
        Assert.AreEqual('E=Yes;V=Yes;I=ok;A=LookupOK', Out + 'A=' + Format(A), 'OK of the page');
    end;

    [Test]
    [HandlerFunctions('H_Grp')]
    procedure Grp_VL_0()
    var
        Row: Record "PLQ W Grp Row";
        Pg: Page "PLQ W Grp";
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
    [HandlerFunctions('H_Grp')]
    procedure Grp_Z0_0()
    var
        Row: Record "PLQ W Grp Row";
        Pg: Page "PLQ W Grp";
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
    [HandlerFunctions('H_GrpFilt')]
    procedure GrpFilt_S_2()
    var
        Row: Record "PLQ W Grp Row";
        Pg: Page "PLQ W Grp";
        A: Action;
    begin
        Initialize();
        Row.Code := 'A'; Row.Insert();
        Row.Code := 'B'; Row.Insert();
        Commit();
        Out := '';
        Row.Get('A');
        A := Page.RunModal(Page::"PLQ W Grp", Row);
        Assert.AreEqual('E=Yes;V=Yes;I=ok;A=LookupOK', Out + 'A=' + Format(A), 'OK of the page');
    end;

    [Test]
    [HandlerFunctions('H_GrpFilt')]
    procedure GrpFilt_VL_2()
    var
        Row: Record "PLQ W Grp Row";
        Pg: Page "PLQ W Grp";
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
    [HandlerFunctions('H_FindNoRep')]
    procedure FindNoRep_S_2()
    var
        Row: Record "PLQ W FindNoRep Row";
        Pg: Page "PLQ W FindNoRep";
        A: Action;
    begin
        Initialize();
        Row.Code := 'A'; Row.Insert();
        Row.Code := 'B'; Row.Insert();
        Commit();
        Out := '';
        Row.Get('A');
        A := Page.RunModal(Page::"PLQ W FindNoRep", Row);
        Assert.AreEqual('E=!TestActionNotFound;V=!TestActionNotFound;I=!TestActionNotFound;A=LookupCancel', Out + 'A=' + Format(A), 'OK of the page');
    end;

    [Test]
    [HandlerFunctions('H_FindNoRep')]
    procedure FindNoRep_VL_2()
    var
        Row: Record "PLQ W FindNoRep Row";
        Pg: Page "PLQ W FindNoRep";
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
    [HandlerFunctions('H_FindNoRep')]
    procedure FindNoRep_Z1_2()
    var
        Row: Record "PLQ W FindNoRep Row";
        Pg: Page "PLQ W FindNoRep";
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
    [HandlerFunctions('H_NoIns')]
    procedure NoIns_S_0()
    var
        Row: Record "PLQ W NoIns Row";
        Pg: Page "PLQ W NoIns";
        A: Action;
    begin
        Initialize();
        Commit();
        Out := '';
        Clear(Row);
        A := Page.RunModal(Page::"PLQ W NoIns", Row);
        Assert.AreEqual('E=!TestActionNotFound;V=!TestActionNotFound;I=!TestActionNotFound;A=LookupCancel', Out + 'A=' + Format(A), 'OK of the page');
    end;

    [Test]
    [HandlerFunctions('H_NoIns')]
    procedure NoIns_VL_0()
    var
        Row: Record "PLQ W NoIns Row";
        Pg: Page "PLQ W NoIns";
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
    [HandlerFunctions('H_NoEd')]
    procedure NoEd_S_0()
    var
        Row: Record "PLQ W NoEd Row";
        Pg: Page "PLQ W NoEd";
        A: Action;
    begin
        Initialize();
        Commit();
        Out := '';
        Clear(Row);
        A := Page.RunModal(Page::"PLQ W NoEd", Row);
        Assert.AreEqual('E=!TestActionNotFound;V=!TestActionNotFound;I=!TestActionNotFound;A=LookupCancel', Out + 'A=' + Format(A), 'OK of the page');
    end;

    [Test]
    [HandlerFunctions('H_NoEd')]
    procedure NoEd_VL_0()
    var
        Row: Record "PLQ W NoEd Row";
        Pg: Page "PLQ W NoEd";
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
    [HandlerFunctions('H_NoMod')]
    procedure NoMod_S_0()
    var
        Row: Record "PLQ W NoMod Row";
        Pg: Page "PLQ W NoMod";
        A: Action;
    begin
        Initialize();
        Commit();
        Out := '';
        Clear(Row);
        A := Page.RunModal(Page::"PLQ W NoMod", Row);
        Assert.AreEqual('E=Yes;V=Yes;I=ok;A=LookupOK', Out + 'A=' + Format(A), 'OK of the page');
    end;

    [Test]
    [HandlerFunctions('H_NoMod')]
    procedure NoMod_VL_0()
    var
        Row: Record "PLQ W NoMod Row";
        Pg: Page "PLQ W NoMod";
        A: Action;
    begin
        Initialize();
        Commit();
        Out := '';
        Pg.LookupMode(true);
        A := Pg.RunModal();
        Assert.AreEqual('E=Yes;V=Yes;I=ok;A=LookupOK', Out + 'A=' + Format(A), 'OK of the page');
    end;

    [ModalPageHandler]
    procedure H_Rep(var P: TestPage "PLQ W Rep")
    var
        B: Boolean;
    begin
        if TryEnabled_Rep(P, B) then Out += 'E=' + Format(B) + ';' else Out += 'E=!' + GetLastErrorCode() + ';';
        if TryVisible_Rep(P, B) then Out += 'V=' + Format(B) + ';' else Out += 'V=!' + GetLastErrorCode() + ';';
        if TryInvoke_Rep(P) then Out += 'I=ok;' else Out += 'I=!' + GetLastErrorCode() + ';';
    end;

    [ModalPageHandler]
    procedure H_RepFilt(var P: TestPage "PLQ W Rep")
    var
        B: Boolean;
    begin
        P.Filter.SetFilter("Code", 'NOPE');
        if TryEnabled_Rep(P, B) then Out += 'E=' + Format(B) + ';' else Out += 'E=!' + GetLastErrorCode() + ';';
        if TryVisible_Rep(P, B) then Out += 'V=' + Format(B) + ';' else Out += 'V=!' + GetLastErrorCode() + ';';
        if TryInvoke_Rep(P) then Out += 'I=ok;' else Out += 'I=!' + GetLastErrorCode() + ';';
    end;

    [TryFunction]
    local procedure TryEnabled_Rep(var P: TestPage "PLQ W Rep"; var B: Boolean)
    begin
        B := P.OK().Enabled();
    end;

    [TryFunction]
    local procedure TryVisible_Rep(var P: TestPage "PLQ W Rep"; var B: Boolean)
    begin
        B := P.OK().Visible();
    end;

    [TryFunction]
    local procedure TryInvoke_Rep(var P: TestPage "PLQ W Rep")
    begin
        P.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure H_NoRep(var P: TestPage "PLQ W NoRep")
    var
        B: Boolean;
    begin
        if TryEnabled_NoRep(P, B) then Out += 'E=' + Format(B) + ';' else Out += 'E=!' + GetLastErrorCode() + ';';
        if TryVisible_NoRep(P, B) then Out += 'V=' + Format(B) + ';' else Out += 'V=!' + GetLastErrorCode() + ';';
        if TryInvoke_NoRep(P) then Out += 'I=ok;' else Out += 'I=!' + GetLastErrorCode() + ';';
    end;

    [ModalPageHandler]
    procedure H_NoRepFilt(var P: TestPage "PLQ W NoRep")
    var
        B: Boolean;
    begin
        P.Filter.SetFilter("Code", 'NOPE');
        if TryEnabled_NoRep(P, B) then Out += 'E=' + Format(B) + ';' else Out += 'E=!' + GetLastErrorCode() + ';';
        if TryVisible_NoRep(P, B) then Out += 'V=' + Format(B) + ';' else Out += 'V=!' + GetLastErrorCode() + ';';
        if TryInvoke_NoRep(P) then Out += 'I=ok;' else Out += 'I=!' + GetLastErrorCode() + ';';
    end;

    [TryFunction]
    local procedure TryEnabled_NoRep(var P: TestPage "PLQ W NoRep"; var B: Boolean)
    begin
        B := P.OK().Enabled();
    end;

    [TryFunction]
    local procedure TryVisible_NoRep(var P: TestPage "PLQ W NoRep"; var B: Boolean)
    begin
        B := P.OK().Visible();
    end;

    [TryFunction]
    local procedure TryInvoke_NoRep(var P: TestPage "PLQ W NoRep")
    begin
        P.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure H_Mix(var P: TestPage "PLQ W Mix")
    var
        B: Boolean;
    begin
        if TryEnabled_Mix(P, B) then Out += 'E=' + Format(B) + ';' else Out += 'E=!' + GetLastErrorCode() + ';';
        if TryVisible_Mix(P, B) then Out += 'V=' + Format(B) + ';' else Out += 'V=!' + GetLastErrorCode() + ';';
        if TryInvoke_Mix(P) then Out += 'I=ok;' else Out += 'I=!' + GetLastErrorCode() + ';';
    end;

    [ModalPageHandler]
    procedure H_MixFilt(var P: TestPage "PLQ W Mix")
    var
        B: Boolean;
    begin
        P.Filter.SetFilter("Code", 'NOPE');
        if TryEnabled_Mix(P, B) then Out += 'E=' + Format(B) + ';' else Out += 'E=!' + GetLastErrorCode() + ';';
        if TryVisible_Mix(P, B) then Out += 'V=' + Format(B) + ';' else Out += 'V=!' + GetLastErrorCode() + ';';
        if TryInvoke_Mix(P) then Out += 'I=ok;' else Out += 'I=!' + GetLastErrorCode() + ';';
    end;

    [TryFunction]
    local procedure TryEnabled_Mix(var P: TestPage "PLQ W Mix"; var B: Boolean)
    begin
        B := P.OK().Enabled();
    end;

    [TryFunction]
    local procedure TryVisible_Mix(var P: TestPage "PLQ W Mix"; var B: Boolean)
    begin
        B := P.OK().Visible();
    end;

    [TryFunction]
    local procedure TryInvoke_Mix(var P: TestPage "PLQ W Mix")
    begin
        P.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure H_Grp(var P: TestPage "PLQ W Grp")
    var
        B: Boolean;
    begin
        if TryEnabled_Grp(P, B) then Out += 'E=' + Format(B) + ';' else Out += 'E=!' + GetLastErrorCode() + ';';
        if TryVisible_Grp(P, B) then Out += 'V=' + Format(B) + ';' else Out += 'V=!' + GetLastErrorCode() + ';';
        if TryInvoke_Grp(P) then Out += 'I=ok;' else Out += 'I=!' + GetLastErrorCode() + ';';
    end;

    [ModalPageHandler]
    procedure H_GrpFilt(var P: TestPage "PLQ W Grp")
    var
        B: Boolean;
    begin
        P.Filter.SetFilter("Code", 'NOPE');
        if TryEnabled_Grp(P, B) then Out += 'E=' + Format(B) + ';' else Out += 'E=!' + GetLastErrorCode() + ';';
        if TryVisible_Grp(P, B) then Out += 'V=' + Format(B) + ';' else Out += 'V=!' + GetLastErrorCode() + ';';
        if TryInvoke_Grp(P) then Out += 'I=ok;' else Out += 'I=!' + GetLastErrorCode() + ';';
    end;

    [TryFunction]
    local procedure TryEnabled_Grp(var P: TestPage "PLQ W Grp"; var B: Boolean)
    begin
        B := P.OK().Enabled();
    end;

    [TryFunction]
    local procedure TryVisible_Grp(var P: TestPage "PLQ W Grp"; var B: Boolean)
    begin
        B := P.OK().Visible();
    end;

    [TryFunction]
    local procedure TryInvoke_Grp(var P: TestPage "PLQ W Grp")
    begin
        P.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure H_FindNoRep(var P: TestPage "PLQ W FindNoRep")
    var
        B: Boolean;
    begin
        if TryEnabled_FindNoRep(P, B) then Out += 'E=' + Format(B) + ';' else Out += 'E=!' + GetLastErrorCode() + ';';
        if TryVisible_FindNoRep(P, B) then Out += 'V=' + Format(B) + ';' else Out += 'V=!' + GetLastErrorCode() + ';';
        if TryInvoke_FindNoRep(P) then Out += 'I=ok;' else Out += 'I=!' + GetLastErrorCode() + ';';
    end;

    [TryFunction]
    local procedure TryEnabled_FindNoRep(var P: TestPage "PLQ W FindNoRep"; var B: Boolean)
    begin
        B := P.OK().Enabled();
    end;

    [TryFunction]
    local procedure TryVisible_FindNoRep(var P: TestPage "PLQ W FindNoRep"; var B: Boolean)
    begin
        B := P.OK().Visible();
    end;

    [TryFunction]
    local procedure TryInvoke_FindNoRep(var P: TestPage "PLQ W FindNoRep")
    begin
        P.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure H_NoIns(var P: TestPage "PLQ W NoIns")
    var
        B: Boolean;
    begin
        if TryEnabled_NoIns(P, B) then Out += 'E=' + Format(B) + ';' else Out += 'E=!' + GetLastErrorCode() + ';';
        if TryVisible_NoIns(P, B) then Out += 'V=' + Format(B) + ';' else Out += 'V=!' + GetLastErrorCode() + ';';
        if TryInvoke_NoIns(P) then Out += 'I=ok;' else Out += 'I=!' + GetLastErrorCode() + ';';
    end;

    [TryFunction]
    local procedure TryEnabled_NoIns(var P: TestPage "PLQ W NoIns"; var B: Boolean)
    begin
        B := P.OK().Enabled();
    end;

    [TryFunction]
    local procedure TryVisible_NoIns(var P: TestPage "PLQ W NoIns"; var B: Boolean)
    begin
        B := P.OK().Visible();
    end;

    [TryFunction]
    local procedure TryInvoke_NoIns(var P: TestPage "PLQ W NoIns")
    begin
        P.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure H_NoEd(var P: TestPage "PLQ W NoEd")
    var
        B: Boolean;
    begin
        if TryEnabled_NoEd(P, B) then Out += 'E=' + Format(B) + ';' else Out += 'E=!' + GetLastErrorCode() + ';';
        if TryVisible_NoEd(P, B) then Out += 'V=' + Format(B) + ';' else Out += 'V=!' + GetLastErrorCode() + ';';
        if TryInvoke_NoEd(P) then Out += 'I=ok;' else Out += 'I=!' + GetLastErrorCode() + ';';
    end;

    [TryFunction]
    local procedure TryEnabled_NoEd(var P: TestPage "PLQ W NoEd"; var B: Boolean)
    begin
        B := P.OK().Enabled();
    end;

    [TryFunction]
    local procedure TryVisible_NoEd(var P: TestPage "PLQ W NoEd"; var B: Boolean)
    begin
        B := P.OK().Visible();
    end;

    [TryFunction]
    local procedure TryInvoke_NoEd(var P: TestPage "PLQ W NoEd")
    begin
        P.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure H_NoMod(var P: TestPage "PLQ W NoMod")
    var
        B: Boolean;
    begin
        if TryEnabled_NoMod(P, B) then Out += 'E=' + Format(B) + ';' else Out += 'E=!' + GetLastErrorCode() + ';';
        if TryVisible_NoMod(P, B) then Out += 'V=' + Format(B) + ';' else Out += 'V=!' + GetLastErrorCode() + ';';
        if TryInvoke_NoMod(P) then Out += 'I=ok;' else Out += 'I=!' + GetLastErrorCode() + ';';
    end;

    [TryFunction]
    local procedure TryEnabled_NoMod(var P: TestPage "PLQ W NoMod"; var B: Boolean)
    begin
        B := P.OK().Enabled();
    end;

    [TryFunction]
    local procedure TryVisible_NoMod(var P: TestPage "PLQ W NoMod"; var B: Boolean)
    begin
        B := P.OK().Visible();
    end;

    [TryFunction]
    local procedure TryInvoke_NoMod(var P: TestPage "PLQ W NoMod")
    begin
        P.OK().Invoke();
    end;

}
