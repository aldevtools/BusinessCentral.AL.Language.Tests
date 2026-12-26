// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testaction/testaction-enabled-method
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/page/page-lookupmode-method
// Scope: in-scope (Cloud). TestPage in a ModalPageHandler.
// Fixtures used: own tables, pages and test codeunits of this file (Library Assert).
// Probe (values observed on BC 28.5). Area: when a lookup run of a page with PageType not set has a built-in OK,
//   and what OK().Enabled(), OK().Visible(), OK().Invoke() and the returned Action answer then.
// The pages differ in the layout and in one property.
// The tests vary: where the repeater is (alone, beside a field, in a group, none), OnFindRecord on a page
//   with no repeater, and InsertAllowed, ModifyAllowed or Editable set to false on the page;
//   and on one page the handler changes the row or sets a filter before it reads OK.
// Related: pages/run-modal/BuiltinActionEnabled.al.
// local object: the page shapes are what the tests check
// BC versions: 27, 28, 29

table 75054 "PLQ N Rep Row"
{
    DataClassification = SystemMetadata;
    LookupPageId = "PLQ N Rep";
    fields
    {
        field(1; "Code"; Code[10]) { }
        field(2; Name; Text[30]) { }
    }
    keys { key(PK; "Code") { Clustered = true; } }
}

page 75197 "PLQ N Rep"
{
    SourceTable = "PLQ N Rep Row";
    ApplicationArea = All;
    layout { area(Content) { repeater(Rows) { field("Code"; Rec."Code") { ApplicationArea = All; } field(Name; Rec.Name) { ApplicationArea = All; } } } }
}

table 75055 "PLQ N NoRep Row"
{
    DataClassification = SystemMetadata;
    LookupPageId = "PLQ N NoRep";
    fields
    {
        field(1; "Code"; Code[10]) { }
        field(2; Name; Text[30]) { }
    }
    keys { key(PK; "Code") { Clustered = true; } }
}

page 75198 "PLQ N NoRep"
{
    SourceTable = "PLQ N NoRep Row";
    ApplicationArea = All;
    layout { area(Content) { field("Code"; Rec."Code") { ApplicationArea = All; } field(Name; Rec.Name) { ApplicationArea = All; } } }
}

table 75056 "PLQ N Mix Row"
{
    DataClassification = SystemMetadata;
    LookupPageId = "PLQ N Mix";
    fields
    {
        field(1; "Code"; Code[10]) { }
        field(2; Name; Text[30]) { }
    }
    keys { key(PK; "Code") { Clustered = true; } }
}

page 75200 "PLQ N Mix"
{
    SourceTable = "PLQ N Mix Row";
    ApplicationArea = All;
    layout { area(Content) { field(Head; Rec."Code") { ApplicationArea = All; } repeater(Rows) { field("Code"; Rec."Code") { ApplicationArea = All; } field(Name; Rec.Name) { ApplicationArea = All; } } } }
}

table 75057 "PLQ N Grp Row"
{
    DataClassification = SystemMetadata;
    LookupPageId = "PLQ N Grp";
    fields
    {
        field(1; "Code"; Code[10]) { }
        field(2; Name; Text[30]) { }
    }
    keys { key(PK; "Code") { Clustered = true; } }
}

page 75201 "PLQ N Grp"
{
    SourceTable = "PLQ N Grp Row";
    ApplicationArea = All;
    layout { area(Content) { group(G) { repeater(Rows) { field("Code"; Rec."Code") { ApplicationArea = All; } field(Name; Rec.Name) { ApplicationArea = All; } } } } }
}

table 75058 "PLQ N FindNoRep Row"
{
    DataClassification = SystemMetadata;
    LookupPageId = "PLQ N FindNoRep";
    fields
    {
        field(1; "Code"; Code[10]) { }
        field(2; Name; Text[30]) { }
    }
    keys { key(PK; "Code") { Clustered = true; } }
}

page 75202 "PLQ N FindNoRep"
{
    SourceTable = "PLQ N FindNoRep Row";
    ApplicationArea = All;
    layout { area(Content) { field("Code"; Rec."Code") { ApplicationArea = All; } field(Name; Rec.Name) { ApplicationArea = All; } } }
    trigger OnFindRecord(Which: Text): Boolean
    begin
        exit(false);
    end;
}

table 75059 "PLQ N NoIns Row"
{
    DataClassification = SystemMetadata;
    LookupPageId = "PLQ N NoIns";
    fields
    {
        field(1; "Code"; Code[10]) { }
        field(2; Name; Text[30]) { }
    }
    keys { key(PK; "Code") { Clustered = true; } }
}

page 75203 "PLQ N NoIns"
{
    SourceTable = "PLQ N NoIns Row";
    ApplicationArea = All;
    InsertAllowed = false;
    layout { area(Content) { repeater(Rows) { field("Code"; Rec."Code") { ApplicationArea = All; } field(Name; Rec.Name) { ApplicationArea = All; } } } }
}

table 75060 "PLQ N NoEd Row"
{
    DataClassification = SystemMetadata;
    LookupPageId = "PLQ N NoEd";
    fields
    {
        field(1; "Code"; Code[10]) { }
        field(2; Name; Text[30]) { }
    }
    keys { key(PK; "Code") { Clustered = true; } }
}

page 75204 "PLQ N NoEd"
{
    SourceTable = "PLQ N NoEd Row";
    ApplicationArea = All;
    Editable = false;
    layout { area(Content) { repeater(Rows) { field("Code"; Rec."Code") { ApplicationArea = All; } field(Name; Rec.Name) { ApplicationArea = All; } } } }
}

table 75061 "PLQ N NoMod Row"
{
    DataClassification = SystemMetadata;
    LookupPageId = "PLQ N NoMod";
    fields
    {
        field(1; "Code"; Code[10]) { }
        field(2; Name; Text[30]) { }
    }
    keys { key(PK; "Code") { Clustered = true; } }
}

page 75205 "PLQ N NoMod"
{
    SourceTable = "PLQ N NoMod Row";
    ApplicationArea = All;
    ModifyAllowed = false;
    layout { area(Content) { repeater(Rows) { field("Code"; Rec."Code") { ApplicationArea = All; } field(Name; Rec.Name) { ApplicationArea = All; } } } }
}

table 75062 "PLQ N Md Row"
{
    DataClassification = SystemMetadata;
    LookupPageId = "PLQ N Md";
    fields
    {
        field(1; "Code"; Code[10]) { }
        field(2; Name; Text[30]) { }
    }
    keys { key(PK; "Code") { Clustered = true; } }
}

page 75207 "PLQ N Md"
{
    SourceTable = "PLQ N Md Row";
    ApplicationArea = All;
    layout { area(Content) { field("Code"; Rec."Code") { ApplicationArea = All; } field(Name; Rec.Name) { ApplicationArea = All; } } }
}

codeunit 75030 "PLQ N Lookup OK"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Out: Text;

    local procedure Initialize()
    var
        RepRow: Record "PLQ N Rep Row";
        NoRepRow: Record "PLQ N NoRep Row";
        MixRow: Record "PLQ N Mix Row";
        GrpRow: Record "PLQ N Grp Row";
        FindNoRepRow: Record "PLQ N FindNoRep Row";
        NoInsRow: Record "PLQ N NoIns Row";
        NoEdRow: Record "PLQ N NoEd Row";
        NoModRow: Record "PLQ N NoMod Row";
        MdRow: Record "PLQ N Md Row";
    begin
        RepRow.DeleteAll();
        NoRepRow.DeleteAll();
        MixRow.DeleteAll();
        GrpRow.DeleteAll();
        FindNoRepRow.DeleteAll();
        NoInsRow.DeleteAll();
        NoEdRow.DeleteAll();
        NoModRow.DeleteAll();
        MdRow.DeleteAll();
    end;

    [Test]
    [HandlerFunctions('H_Rep')]
    procedure Rep_S_0()
    var
        Row: Record "PLQ N Rep Row";
        Pg: Page "PLQ N Rep";
        A: Action;
    begin
        Initialize();
        Commit();
        Out := '';
        Clear(Row);
        A := Page.RunModal(Page::"PLQ N Rep", Row);
        Assert.AreEqual('E=Yes;V=Yes;I=ok;A=LookupOK', Out + 'A=' + Format(A), 'OK of the page');
    end;

    [Test]
    [HandlerFunctions('H_Rep')]
    procedure Rep_VL_0()
    var
        Row: Record "PLQ N Rep Row";
        Pg: Page "PLQ N Rep";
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
        Row: Record "PLQ N Rep Row";
        Pg: Page "PLQ N Rep";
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
        Row: Record "PLQ N Rep Row";
        Pg: Page "PLQ N Rep";
        A: Action;
    begin
        Initialize();
        Row.Code := 'A'; Row.Insert();
        Row.Code := 'B'; Row.Insert();
        Commit();
        Out := '';
        Row.Get('A');
        A := Page.RunModal(Page::"PLQ N Rep", Row);
        Assert.AreEqual('E=Yes;V=Yes;I=ok;A=LookupOK', Out + 'A=' + Format(A), 'OK of the page');
    end;

    [Test]
    [HandlerFunctions('H_RepFilt')]
    procedure RepFilt_VL_2()
    var
        Row: Record "PLQ N Rep Row";
        Pg: Page "PLQ N Rep";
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
        Row: Record "PLQ N NoRep Row";
        Pg: Page "PLQ N NoRep";
        A: Action;
    begin
        Initialize();
        Commit();
        Out := '';
        Clear(Row);
        A := Page.RunModal(Page::"PLQ N NoRep", Row);
        Assert.AreEqual('E=!TestActionNotFound;V=!TestActionNotFound;I=!TestActionNotFound;A=LookupCancel', Out + 'A=' + Format(A), 'OK of the page');
    end;

    [Test]
    [HandlerFunctions('H_NoRep')]
    procedure NoRep_VL_0()
    var
        Row: Record "PLQ N NoRep Row";
        Pg: Page "PLQ N NoRep";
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
        Row: Record "PLQ N NoRep Row";
        Pg: Page "PLQ N NoRep";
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
        Row: Record "PLQ N NoRep Row";
        Pg: Page "PLQ N NoRep";
        A: Action;
    begin
        Initialize();
        Row.Code := 'A'; Row.Insert();
        Row.Code := 'B'; Row.Insert();
        Commit();
        Out := '';
        Row.Get('A');
        A := Page.RunModal(Page::"PLQ N NoRep", Row);
        Assert.AreEqual('E=!TestActionNotFound;V=!TestActionNotFound;I=!TestActionNotFound;A=LookupCancel', Out + 'A=' + Format(A), 'OK of the page');
    end;

    [Test]
    [HandlerFunctions('H_NoRepFilt')]
    procedure NoRepFilt_VL_2()
    var
        Row: Record "PLQ N NoRep Row";
        Pg: Page "PLQ N NoRep";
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
        Row: Record "PLQ N Mix Row";
        Pg: Page "PLQ N Mix";
        A: Action;
    begin
        Initialize();
        Commit();
        Out := '';
        Clear(Row);
        A := Page.RunModal(Page::"PLQ N Mix", Row);
        Assert.AreEqual('E=Yes;V=Yes;I=ok;A=LookupOK', Out + 'A=' + Format(A), 'OK of the page');
    end;

    [Test]
    [HandlerFunctions('H_Mix')]
    procedure Mix_VL_0()
    var
        Row: Record "PLQ N Mix Row";
        Pg: Page "PLQ N Mix";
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
        Row: Record "PLQ N Mix Row";
        Pg: Page "PLQ N Mix";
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
        Row: Record "PLQ N Mix Row";
        Pg: Page "PLQ N Mix";
        A: Action;
    begin
        Initialize();
        Row.Code := 'A'; Row.Insert();
        Row.Code := 'B'; Row.Insert();
        Commit();
        Out := '';
        Row.Get('A');
        A := Page.RunModal(Page::"PLQ N Mix", Row);
        Assert.AreEqual('E=Yes;V=Yes;I=ok;A=LookupOK', Out + 'A=' + Format(A), 'OK of the page');
    end;

    [Test]
    [HandlerFunctions('H_MixFilt')]
    procedure MixFilt_VL_2()
    var
        Row: Record "PLQ N Mix Row";
        Pg: Page "PLQ N Mix";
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
        Row: Record "PLQ N Grp Row";
        Pg: Page "PLQ N Grp";
        A: Action;
    begin
        Initialize();
        Commit();
        Out := '';
        Clear(Row);
        A := Page.RunModal(Page::"PLQ N Grp", Row);
        Assert.AreEqual('E=Yes;V=Yes;I=ok;A=LookupOK', Out + 'A=' + Format(A), 'OK of the page');
    end;

    [Test]
    [HandlerFunctions('H_Grp')]
    procedure Grp_VL_0()
    var
        Row: Record "PLQ N Grp Row";
        Pg: Page "PLQ N Grp";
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
        Row: Record "PLQ N Grp Row";
        Pg: Page "PLQ N Grp";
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
        Row: Record "PLQ N Grp Row";
        Pg: Page "PLQ N Grp";
        A: Action;
    begin
        Initialize();
        Row.Code := 'A'; Row.Insert();
        Row.Code := 'B'; Row.Insert();
        Commit();
        Out := '';
        Row.Get('A');
        A := Page.RunModal(Page::"PLQ N Grp", Row);
        Assert.AreEqual('E=Yes;V=Yes;I=ok;A=LookupOK', Out + 'A=' + Format(A), 'OK of the page');
    end;

    [Test]
    [HandlerFunctions('H_GrpFilt')]
    procedure GrpFilt_VL_2()
    var
        Row: Record "PLQ N Grp Row";
        Pg: Page "PLQ N Grp";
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
        Row: Record "PLQ N FindNoRep Row";
        Pg: Page "PLQ N FindNoRep";
        A: Action;
    begin
        Initialize();
        Row.Code := 'A'; Row.Insert();
        Row.Code := 'B'; Row.Insert();
        Commit();
        Out := '';
        Row.Get('A');
        A := Page.RunModal(Page::"PLQ N FindNoRep", Row);
        Assert.AreEqual('E=!TestActionNotFound;V=!TestActionNotFound;I=!TestActionNotFound;A=LookupCancel', Out + 'A=' + Format(A), 'OK of the page');
    end;

    [Test]
    [HandlerFunctions('H_FindNoRep')]
    procedure FindNoRep_VL_2()
    var
        Row: Record "PLQ N FindNoRep Row";
        Pg: Page "PLQ N FindNoRep";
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
        Row: Record "PLQ N FindNoRep Row";
        Pg: Page "PLQ N FindNoRep";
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
        Row: Record "PLQ N NoIns Row";
        Pg: Page "PLQ N NoIns";
        A: Action;
    begin
        Initialize();
        Commit();
        Out := '';
        Clear(Row);
        A := Page.RunModal(Page::"PLQ N NoIns", Row);
        Assert.AreEqual('E=!TestActionNotFound;V=!TestActionNotFound;I=!TestActionNotFound;A=LookupCancel', Out + 'A=' + Format(A), 'OK of the page');
    end;

    [Test]
    [HandlerFunctions('H_NoIns')]
    procedure NoIns_VL_0()
    var
        Row: Record "PLQ N NoIns Row";
        Pg: Page "PLQ N NoIns";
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
        Row: Record "PLQ N NoEd Row";
        Pg: Page "PLQ N NoEd";
        A: Action;
    begin
        Initialize();
        Commit();
        Out := '';
        Clear(Row);
        A := Page.RunModal(Page::"PLQ N NoEd", Row);
        Assert.AreEqual('E=!TestActionNotFound;V=!TestActionNotFound;I=!TestActionNotFound;A=LookupCancel', Out + 'A=' + Format(A), 'OK of the page');
    end;

    [Test]
    [HandlerFunctions('H_NoEd')]
    procedure NoEd_VL_0()
    var
        Row: Record "PLQ N NoEd Row";
        Pg: Page "PLQ N NoEd";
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
        Row: Record "PLQ N NoMod Row";
        Pg: Page "PLQ N NoMod";
        A: Action;
    begin
        Initialize();
        Commit();
        Out := '';
        Clear(Row);
        A := Page.RunModal(Page::"PLQ N NoMod", Row);
        Assert.AreEqual('E=Yes;V=Yes;I=ok;A=LookupOK', Out + 'A=' + Format(A), 'OK of the page');
    end;

    [Test]
    [HandlerFunctions('H_NoMod')]
    procedure NoMod_VL_0()
    var
        Row: Record "PLQ N NoMod Row";
        Pg: Page "PLQ N NoMod";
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
    [HandlerFunctions('H_MdGMod')]
    procedure MdGMod_S_1()
    var
        Row: Record "PLQ N Md Row";
        Pg: Page "PLQ N Md";
        A: Action;
    begin
        Initialize();
        Row.Code := 'A'; Row.Insert();
        Commit();
        Out := '';
        Row.Get('A');
        Row.SetRange(Name, '');
        A := Page.RunModal(Page::"PLQ N Md", Row);
        Assert.AreEqual('E=Yes;V=Yes;I=ok;A=LookupOK', Out + 'A=' + Format(A), 'OK of the page');
    end;

    [Test]
    [HandlerFunctions('H_MdGMod')]
    procedure MdGMod_VL_1()
    var
        Row: Record "PLQ N Md Row";
        Pg: Page "PLQ N Md";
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
        Row: Record "PLQ N Md Row";
        Pg: Page "PLQ N Md";
        A: Action;
    begin
        Initialize();
        Row.Code := 'A'; Row.Insert();
        Commit();
        Out := '';
        Row.Get('A');
        Row.SetRange(Name, '');
        A := Page.RunModal(Page::"PLQ N Md", Row);
        Assert.AreEqual('E=!TestActionNotFound;V=!TestActionNotFound;I=!TestActionNotFound;A=LookupCancel', Out + 'A=' + Format(A), 'OK of the page');
    end;

    [Test]
    [HandlerFunctions('H_MdGFil')]
    procedure MdGFil_VL_1()
    var
        Row: Record "PLQ N Md Row";
        Pg: Page "PLQ N Md";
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
    procedure H_Rep(var P: TestPage "PLQ N Rep")
    var
        B: Boolean;
    begin
        if TryEnabled_Rep(P, B) then Out += 'E=' + Format(B) + ';' else Out += 'E=!' + GetLastErrorCode() + ';';
        if TryVisible_Rep(P, B) then Out += 'V=' + Format(B) + ';' else Out += 'V=!' + GetLastErrorCode() + ';';
        if TryInvoke_Rep(P) then Out += 'I=ok;' else Out += 'I=!' + GetLastErrorCode() + ';';
    end;

    [ModalPageHandler]
    procedure H_RepFilt(var P: TestPage "PLQ N Rep")
    var
        B: Boolean;
    begin
        P.Filter.SetFilter("Code", 'NOPE');
        if TryEnabled_Rep(P, B) then Out += 'E=' + Format(B) + ';' else Out += 'E=!' + GetLastErrorCode() + ';';
        if TryVisible_Rep(P, B) then Out += 'V=' + Format(B) + ';' else Out += 'V=!' + GetLastErrorCode() + ';';
        if TryInvoke_Rep(P) then Out += 'I=ok;' else Out += 'I=!' + GetLastErrorCode() + ';';
    end;

    [TryFunction]
    local procedure TryEnabled_Rep(var P: TestPage "PLQ N Rep"; var B: Boolean)
    begin
        B := P.OK().Enabled();
    end;

    [TryFunction]
    local procedure TryVisible_Rep(var P: TestPage "PLQ N Rep"; var B: Boolean)
    begin
        B := P.OK().Visible();
    end;

    [TryFunction]
    local procedure TryInvoke_Rep(var P: TestPage "PLQ N Rep")
    begin
        P.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure H_NoRep(var P: TestPage "PLQ N NoRep")
    var
        B: Boolean;
    begin
        if TryEnabled_NoRep(P, B) then Out += 'E=' + Format(B) + ';' else Out += 'E=!' + GetLastErrorCode() + ';';
        if TryVisible_NoRep(P, B) then Out += 'V=' + Format(B) + ';' else Out += 'V=!' + GetLastErrorCode() + ';';
        if TryInvoke_NoRep(P) then Out += 'I=ok;' else Out += 'I=!' + GetLastErrorCode() + ';';
    end;

    [ModalPageHandler]
    procedure H_NoRepFilt(var P: TestPage "PLQ N NoRep")
    var
        B: Boolean;
    begin
        P.Filter.SetFilter("Code", 'NOPE');
        if TryEnabled_NoRep(P, B) then Out += 'E=' + Format(B) + ';' else Out += 'E=!' + GetLastErrorCode() + ';';
        if TryVisible_NoRep(P, B) then Out += 'V=' + Format(B) + ';' else Out += 'V=!' + GetLastErrorCode() + ';';
        if TryInvoke_NoRep(P) then Out += 'I=ok;' else Out += 'I=!' + GetLastErrorCode() + ';';
    end;

    [TryFunction]
    local procedure TryEnabled_NoRep(var P: TestPage "PLQ N NoRep"; var B: Boolean)
    begin
        B := P.OK().Enabled();
    end;

    [TryFunction]
    local procedure TryVisible_NoRep(var P: TestPage "PLQ N NoRep"; var B: Boolean)
    begin
        B := P.OK().Visible();
    end;

    [TryFunction]
    local procedure TryInvoke_NoRep(var P: TestPage "PLQ N NoRep")
    begin
        P.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure H_Mix(var P: TestPage "PLQ N Mix")
    var
        B: Boolean;
    begin
        if TryEnabled_Mix(P, B) then Out += 'E=' + Format(B) + ';' else Out += 'E=!' + GetLastErrorCode() + ';';
        if TryVisible_Mix(P, B) then Out += 'V=' + Format(B) + ';' else Out += 'V=!' + GetLastErrorCode() + ';';
        if TryInvoke_Mix(P) then Out += 'I=ok;' else Out += 'I=!' + GetLastErrorCode() + ';';
    end;

    [ModalPageHandler]
    procedure H_MixFilt(var P: TestPage "PLQ N Mix")
    var
        B: Boolean;
    begin
        P.Filter.SetFilter("Code", 'NOPE');
        if TryEnabled_Mix(P, B) then Out += 'E=' + Format(B) + ';' else Out += 'E=!' + GetLastErrorCode() + ';';
        if TryVisible_Mix(P, B) then Out += 'V=' + Format(B) + ';' else Out += 'V=!' + GetLastErrorCode() + ';';
        if TryInvoke_Mix(P) then Out += 'I=ok;' else Out += 'I=!' + GetLastErrorCode() + ';';
    end;

    [TryFunction]
    local procedure TryEnabled_Mix(var P: TestPage "PLQ N Mix"; var B: Boolean)
    begin
        B := P.OK().Enabled();
    end;

    [TryFunction]
    local procedure TryVisible_Mix(var P: TestPage "PLQ N Mix"; var B: Boolean)
    begin
        B := P.OK().Visible();
    end;

    [TryFunction]
    local procedure TryInvoke_Mix(var P: TestPage "PLQ N Mix")
    begin
        P.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure H_Grp(var P: TestPage "PLQ N Grp")
    var
        B: Boolean;
    begin
        if TryEnabled_Grp(P, B) then Out += 'E=' + Format(B) + ';' else Out += 'E=!' + GetLastErrorCode() + ';';
        if TryVisible_Grp(P, B) then Out += 'V=' + Format(B) + ';' else Out += 'V=!' + GetLastErrorCode() + ';';
        if TryInvoke_Grp(P) then Out += 'I=ok;' else Out += 'I=!' + GetLastErrorCode() + ';';
    end;

    [ModalPageHandler]
    procedure H_GrpFilt(var P: TestPage "PLQ N Grp")
    var
        B: Boolean;
    begin
        P.Filter.SetFilter("Code", 'NOPE');
        if TryEnabled_Grp(P, B) then Out += 'E=' + Format(B) + ';' else Out += 'E=!' + GetLastErrorCode() + ';';
        if TryVisible_Grp(P, B) then Out += 'V=' + Format(B) + ';' else Out += 'V=!' + GetLastErrorCode() + ';';
        if TryInvoke_Grp(P) then Out += 'I=ok;' else Out += 'I=!' + GetLastErrorCode() + ';';
    end;

    [TryFunction]
    local procedure TryEnabled_Grp(var P: TestPage "PLQ N Grp"; var B: Boolean)
    begin
        B := P.OK().Enabled();
    end;

    [TryFunction]
    local procedure TryVisible_Grp(var P: TestPage "PLQ N Grp"; var B: Boolean)
    begin
        B := P.OK().Visible();
    end;

    [TryFunction]
    local procedure TryInvoke_Grp(var P: TestPage "PLQ N Grp")
    begin
        P.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure H_FindNoRep(var P: TestPage "PLQ N FindNoRep")
    var
        B: Boolean;
    begin
        if TryEnabled_FindNoRep(P, B) then Out += 'E=' + Format(B) + ';' else Out += 'E=!' + GetLastErrorCode() + ';';
        if TryVisible_FindNoRep(P, B) then Out += 'V=' + Format(B) + ';' else Out += 'V=!' + GetLastErrorCode() + ';';
        if TryInvoke_FindNoRep(P) then Out += 'I=ok;' else Out += 'I=!' + GetLastErrorCode() + ';';
    end;

    [TryFunction]
    local procedure TryEnabled_FindNoRep(var P: TestPage "PLQ N FindNoRep"; var B: Boolean)
    begin
        B := P.OK().Enabled();
    end;

    [TryFunction]
    local procedure TryVisible_FindNoRep(var P: TestPage "PLQ N FindNoRep"; var B: Boolean)
    begin
        B := P.OK().Visible();
    end;

    [TryFunction]
    local procedure TryInvoke_FindNoRep(var P: TestPage "PLQ N FindNoRep")
    begin
        P.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure H_NoIns(var P: TestPage "PLQ N NoIns")
    var
        B: Boolean;
    begin
        if TryEnabled_NoIns(P, B) then Out += 'E=' + Format(B) + ';' else Out += 'E=!' + GetLastErrorCode() + ';';
        if TryVisible_NoIns(P, B) then Out += 'V=' + Format(B) + ';' else Out += 'V=!' + GetLastErrorCode() + ';';
        if TryInvoke_NoIns(P) then Out += 'I=ok;' else Out += 'I=!' + GetLastErrorCode() + ';';
    end;

    [TryFunction]
    local procedure TryEnabled_NoIns(var P: TestPage "PLQ N NoIns"; var B: Boolean)
    begin
        B := P.OK().Enabled();
    end;

    [TryFunction]
    local procedure TryVisible_NoIns(var P: TestPage "PLQ N NoIns"; var B: Boolean)
    begin
        B := P.OK().Visible();
    end;

    [TryFunction]
    local procedure TryInvoke_NoIns(var P: TestPage "PLQ N NoIns")
    begin
        P.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure H_NoEd(var P: TestPage "PLQ N NoEd")
    var
        B: Boolean;
    begin
        if TryEnabled_NoEd(P, B) then Out += 'E=' + Format(B) + ';' else Out += 'E=!' + GetLastErrorCode() + ';';
        if TryVisible_NoEd(P, B) then Out += 'V=' + Format(B) + ';' else Out += 'V=!' + GetLastErrorCode() + ';';
        if TryInvoke_NoEd(P) then Out += 'I=ok;' else Out += 'I=!' + GetLastErrorCode() + ';';
    end;

    [TryFunction]
    local procedure TryEnabled_NoEd(var P: TestPage "PLQ N NoEd"; var B: Boolean)
    begin
        B := P.OK().Enabled();
    end;

    [TryFunction]
    local procedure TryVisible_NoEd(var P: TestPage "PLQ N NoEd"; var B: Boolean)
    begin
        B := P.OK().Visible();
    end;

    [TryFunction]
    local procedure TryInvoke_NoEd(var P: TestPage "PLQ N NoEd")
    begin
        P.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure H_NoMod(var P: TestPage "PLQ N NoMod")
    var
        B: Boolean;
    begin
        if TryEnabled_NoMod(P, B) then Out += 'E=' + Format(B) + ';' else Out += 'E=!' + GetLastErrorCode() + ';';
        if TryVisible_NoMod(P, B) then Out += 'V=' + Format(B) + ';' else Out += 'V=!' + GetLastErrorCode() + ';';
        if TryInvoke_NoMod(P) then Out += 'I=ok;' else Out += 'I=!' + GetLastErrorCode() + ';';
    end;

    [TryFunction]
    local procedure TryEnabled_NoMod(var P: TestPage "PLQ N NoMod"; var B: Boolean)
    begin
        B := P.OK().Enabled();
    end;

    [TryFunction]
    local procedure TryVisible_NoMod(var P: TestPage "PLQ N NoMod"; var B: Boolean)
    begin
        B := P.OK().Visible();
    end;

    [TryFunction]
    local procedure TryInvoke_NoMod(var P: TestPage "PLQ N NoMod")
    begin
        P.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure H_MdGFil(var P: TestPage "PLQ N Md")
    var
        B: Boolean;
    begin
        P.Filter.SetFilter(Name, 'z');
        if TryEnabled_Md(P, B) then Out += 'E=' + Format(B) + ';' else Out += 'E=!' + GetLastErrorCode() + ';';
        if TryVisible_Md(P, B) then Out += 'V=' + Format(B) + ';' else Out += 'V=!' + GetLastErrorCode() + ';';
        if TryInvoke_Md(P) then Out += 'I=ok;' else Out += 'I=!' + GetLastErrorCode() + ';';
    end;

    [ModalPageHandler]
    procedure H_MdGMod(var P: TestPage "PLQ N Md")
    var
        Other: Record "PLQ N Md Row";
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
    local procedure TryEnabled_Md(var P: TestPage "PLQ N Md"; var B: Boolean)
    begin
        B := P.OK().Enabled();
    end;

    [TryFunction]
    local procedure TryVisible_Md(var P: TestPage "PLQ N Md"; var B: Boolean)
    begin
        B := P.OK().Visible();
    end;

    [TryFunction]
    local procedure TryInvoke_Md(var P: TestPage "PLQ N Md")
    begin
        P.OK().Invoke();
    end;

}
