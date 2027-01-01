// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/page/page-run--method
// Scope: in-scope
// Fixtures used: Assert
//
// Probe: values measured on BC 28.5 with a standalone app. A generated matrix: one test per cell, each asserting the whole
// log of the cell.
// Topic: what the next use of a Page variable finds after a run: record, globals, row, page extension, setting, trapped TestPage.
// BC versions: 27, 28, 29
// local object: the pages, their triggers, the log and the subscribers are the thing under test (standing rule 2).
// singleinstance-shared-on-purpose: every test resets the fields of the log before it uses them.

table 96001 "PVC Row"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; Id; Integer) { }
        field(2; Txt; Text[30]) { }
    }
    keys
    {
        key(PK; Id) { Clustered = true; }
        key(ByTxt; Txt) { }
    }
}

table 96002 "PVC TRow"
{
    DataClassification = SystemMetadata;
    TableType = Temporary;
    fields
    {
        field(1; Id; Integer) { }
        field(2; Txt; Text[30]) { }
    }
    keys
    {
        key(PK; Id) { Clustered = true; }
        key(ByTxt; Txt) { }
    }
}

codeunit 96000 "PVC Log"
{
    SingleInstance = true;

    var
        T: Text;
        Refuse: Boolean;

    procedure Start(NewRefuse: Boolean)
    begin
        T := '';
        Refuse := NewRefuse;
    end;

    procedure Add(S: Text)
    begin
        T += S + ';';
    end;

    procedure Get(): Text
    begin
        exit(T);
    end;

    procedure MayClose(): Boolean
    begin
        exit(not Refuse);
    end;
}

page 96000 "PVC P1 C"
{
    PageType = Card;
    UsageCategory = None;
    ApplicationArea = All;
    Caption = 'Cap';
    SourceTable = "PVC Row";

    layout { area(Content) { field(IdCtl; Rec.Id) { ApplicationArea = All; } } }

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        Log: Codeunit "PVC Log";
    begin
        exit(Log.MayClose());
    end;
}

page 96001 "PVC P1 CI"
{
    PageType = Card;
    UsageCategory = None;
    ApplicationArea = All;
    Caption = 'Cap';
    SourceTable = "PVC Row";

    layout { area(Content) { field(IdCtl; Rec.Id) { ApplicationArea = All; } } }

    trigger OnInit()
    var
        Log: Codeunit "PVC Log";
    begin
        Log.Add('I');
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        Log: Codeunit "PVC Log";
    begin
        exit(Log.MayClose());
    end;
}

page 96002 "PVC P1 L"
{
    PageType = List;
    UsageCategory = None;
    ApplicationArea = All;
    Caption = 'Cap';
    SourceTable = "PVC Row";

    layout { area(Content) { repeater(R) { field(IdCtl; Rec.Id) { ApplicationArea = All; } } } }

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        Log: Codeunit "PVC Log";
    begin
        exit(Log.MayClose());
    end;
}

page 96003 "PVC P1 LI"
{
    PageType = List;
    UsageCategory = None;
    ApplicationArea = All;
    Caption = 'Cap';
    SourceTable = "PVC Row";

    layout { area(Content) { repeater(R) { field(IdCtl; Rec.Id) { ApplicationArea = All; } } } }

    trigger OnInit()
    var
        Log: Codeunit "PVC Log";
    begin
        Log.Add('I');
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        Log: Codeunit "PVC Log";
    begin
        exit(Log.MayClose());
    end;
}

codeunit 96016 "PVC P1"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Log: Codeunit "PVC Log";
        Assert: Codeunit Assert;

    local procedure Seed(Refuse: Boolean; Rows: Integer)
    var
        Row: Record "PVC Row";
        i: Integer;
    begin
        Row.DeleteAll();
        for i := 1 to Rows do begin
            Row.Id := i;
            Row.Txt := Format(10 - i);
            Row.Insert();
        end;
        Log.Start(Refuse);
        ClearLastError();
    end;

    local procedure Did(Ok: Boolean)
    begin
        Log.Add(StrSubstNo('%1/%2', Ok, GetLastErrorCode()));
        ClearLastError();
    end;

    [Test]
    [HandlerFunctions('HC')]
    procedure P1_Cn_1_r()
    var
        P: Page "PVC P1 C";
        F: Record "PVC Row";
    begin
        Seed(true, 1);
        Did(TryRun(P));
        Log.Add('sel');
        Did(TrySel(P, F));
        Log.Add(StrSubstNo('f=%1 v=%2 m=%3 n=%4', F.GetFilters(), F.GetView(false), F.MarkedOnly(), F.Count()));
        Assert.AreEqual('Yes/FormCloseNotAllowed;sel;Yes/;f=Id: 0 v=VERSION(1) SORTING(Field1) WHERE(Field1=1(0)) m=No n=0;', Log.Get(), 'P1_Cn_1_r');
    end;

    [Test]
    [HandlerFunctions('HC')]
    procedure P1_Cn_1_a()
    var
        P: Page "PVC P1 C";
        F: Record "PVC Row";
    begin
        Seed(false, 1);
        Did(TryRun(P));
        Log.Add('sel');
        Did(TrySel(P, F));
        Log.Add(StrSubstNo('f=%1 v=%2 m=%3 n=%4', F.GetFilters(), F.GetView(false), F.MarkedOnly(), F.Count()));
        Assert.AreEqual('Yes/;sel;Yes/;f=Id: 0 v=VERSION(1) SORTING(Field1) WHERE(Field1=1(0)) m=No n=0;', Log.Get(), 'P1_Cn_1_a');
    end;

    [Test]
    [HandlerFunctions('HC')]
    procedure P1_Cn_0_r()
    var
        P: Page "PVC P1 C";
        F: Record "PVC Row";
    begin
        Seed(true, 0);
        Did(TryRun(P));
        Log.Add('sel');
        Did(TrySel(P, F));
        Log.Add(StrSubstNo('f=%1 v=%2 m=%3 n=%4', F.GetFilters(), F.GetView(false), F.MarkedOnly(), F.Count()));
        Assert.AreEqual('Yes/FormCloseNotAllowed;sel;Yes/;f=Id: 0 v=VERSION(1) SORTING(Field1) WHERE(Field1=1(0)) m=No n=0;', Log.Get(), 'P1_Cn_0_r');
    end;

    [Test]
    [HandlerFunctions('HC')]
    procedure P1_Cn_0_a()
    var
        P: Page "PVC P1 C";
        F: Record "PVC Row";
    begin
        Seed(false, 0);
        Did(TryRun(P));
        Log.Add('sel');
        Did(TrySel(P, F));
        Log.Add(StrSubstNo('f=%1 v=%2 m=%3 n=%4', F.GetFilters(), F.GetView(false), F.MarkedOnly(), F.Count()));
        Assert.AreEqual('Yes/;sel;Yes/;f=Id: 0 v=VERSION(1) SORTING(Field1) WHERE(Field1=1(0)) m=No n=0;', Log.Get(), 'P1_Cn_0_a');
    end;

    [Test]
    [HandlerFunctions('HC')]
    procedure P1_Cn_3_r()
    var
        P: Page "PVC P1 C";
        F: Record "PVC Row";
    begin
        Seed(true, 3);
        Did(TryRun(P));
        Log.Add('sel');
        Did(TrySel(P, F));
        Log.Add(StrSubstNo('f=%1 v=%2 m=%3 n=%4', F.GetFilters(), F.GetView(false), F.MarkedOnly(), F.Count()));
        Assert.AreEqual('Yes/FormCloseNotAllowed;sel;Yes/;f=Id: 0 v=VERSION(1) SORTING(Field1) WHERE(Field1=1(0)) m=No n=0;', Log.Get(), 'P1_Cn_3_r');
    end;

    [Test]
    [HandlerFunctions('HC')]
    procedure P1_Cn_3_a()
    var
        P: Page "PVC P1 C";
        F: Record "PVC Row";
    begin
        Seed(false, 3);
        Did(TryRun(P));
        Log.Add('sel');
        Did(TrySel(P, F));
        Log.Add(StrSubstNo('f=%1 v=%2 m=%3 n=%4', F.GetFilters(), F.GetView(false), F.MarkedOnly(), F.Count()));
        Assert.AreEqual('Yes/;sel;Yes/;f=Id: 0 v=VERSION(1) SORTING(Field1) WHERE(Field1=1(0)) m=No n=0;', Log.Get(), 'P1_Cn_3_a');
    end;

    [Test]
    [HandlerFunctions('HCI')]
    procedure P1_CI_1_r()
    var
        P: Page "PVC P1 CI";
        F: Record "PVC Row";
    begin
        Seed(true, 1);
        Did(TryRun(P));
        Log.Add('sel');
        Did(TrySel(P, F));
        Log.Add(StrSubstNo('f=%1 v=%2 m=%3 n=%4', F.GetFilters(), F.GetView(false), F.MarkedOnly(), F.Count()));
        Assert.AreEqual('I;Yes/FormCloseNotAllowed;sel;I;Yes/;f=Id: 0 v=VERSION(1) SORTING(Field1) WHERE(Field1=1(0)) m=No n=0;', Log.Get(), 'P1_CI_1_r');
    end;

    [Test]
    [HandlerFunctions('HCI')]
    procedure P1_CI_1_a()
    var
        P: Page "PVC P1 CI";
        F: Record "PVC Row";
    begin
        Seed(false, 1);
        Did(TryRun(P));
        Log.Add('sel');
        Did(TrySel(P, F));
        Log.Add(StrSubstNo('f=%1 v=%2 m=%3 n=%4', F.GetFilters(), F.GetView(false), F.MarkedOnly(), F.Count()));
        Assert.AreEqual('I;Yes/;sel;I;Yes/;f=Id: 0 v=VERSION(1) SORTING(Field1) WHERE(Field1=1(0)) m=No n=0;', Log.Get(), 'P1_CI_1_a');
    end;

    [Test]
    [HandlerFunctions('HCI')]
    procedure P1_CI_0_r()
    var
        P: Page "PVC P1 CI";
        F: Record "PVC Row";
    begin
        Seed(true, 0);
        Did(TryRun(P));
        Log.Add('sel');
        Did(TrySel(P, F));
        Log.Add(StrSubstNo('f=%1 v=%2 m=%3 n=%4', F.GetFilters(), F.GetView(false), F.MarkedOnly(), F.Count()));
        Assert.AreEqual('I;Yes/FormCloseNotAllowed;sel;I;Yes/;f=Id: 0 v=VERSION(1) SORTING(Field1) WHERE(Field1=1(0)) m=No n=0;', Log.Get(), 'P1_CI_0_r');
    end;

    [Test]
    [HandlerFunctions('HCI')]
    procedure P1_CI_0_a()
    var
        P: Page "PVC P1 CI";
        F: Record "PVC Row";
    begin
        Seed(false, 0);
        Did(TryRun(P));
        Log.Add('sel');
        Did(TrySel(P, F));
        Log.Add(StrSubstNo('f=%1 v=%2 m=%3 n=%4', F.GetFilters(), F.GetView(false), F.MarkedOnly(), F.Count()));
        Assert.AreEqual('I;Yes/;sel;I;Yes/;f=Id: 0 v=VERSION(1) SORTING(Field1) WHERE(Field1=1(0)) m=No n=0;', Log.Get(), 'P1_CI_0_a');
    end;

    [Test]
    [HandlerFunctions('HCI')]
    procedure P1_CI_3_r()
    var
        P: Page "PVC P1 CI";
        F: Record "PVC Row";
    begin
        Seed(true, 3);
        Did(TryRun(P));
        Log.Add('sel');
        Did(TrySel(P, F));
        Log.Add(StrSubstNo('f=%1 v=%2 m=%3 n=%4', F.GetFilters(), F.GetView(false), F.MarkedOnly(), F.Count()));
        Assert.AreEqual('I;Yes/FormCloseNotAllowed;sel;I;Yes/;f=Id: 0 v=VERSION(1) SORTING(Field1) WHERE(Field1=1(0)) m=No n=0;', Log.Get(), 'P1_CI_3_r');
    end;

    [Test]
    [HandlerFunctions('HCI')]
    procedure P1_CI_3_a()
    var
        P: Page "PVC P1 CI";
        F: Record "PVC Row";
    begin
        Seed(false, 3);
        Did(TryRun(P));
        Log.Add('sel');
        Did(TrySel(P, F));
        Log.Add(StrSubstNo('f=%1 v=%2 m=%3 n=%4', F.GetFilters(), F.GetView(false), F.MarkedOnly(), F.Count()));
        Assert.AreEqual('I;Yes/;sel;I;Yes/;f=Id: 0 v=VERSION(1) SORTING(Field1) WHERE(Field1=1(0)) m=No n=0;', Log.Get(), 'P1_CI_3_a');
    end;

    [Test]
    [HandlerFunctions('HL')]
    procedure P1_Ln_1_r()
    var
        P: Page "PVC P1 L";
        F: Record "PVC Row";
    begin
        Seed(true, 1);
        Did(TryRun(P));
        Log.Add('sel');
        Did(TrySel(P, F));
        Log.Add(StrSubstNo('f=%1 v=%2 m=%3 n=%4', F.GetFilters(), F.GetView(false), F.MarkedOnly(), F.Count()));
        Assert.AreEqual('Yes/FormCloseNotAllowed;sel;Yes/;f=Id: 0 v=VERSION(1) SORTING(Field1) WHERE(Field1=1(0)) m=No n=0;', Log.Get(), 'P1_Ln_1_r');
    end;

    [Test]
    [HandlerFunctions('HL')]
    procedure P1_Ln_1_a()
    var
        P: Page "PVC P1 L";
        F: Record "PVC Row";
    begin
        Seed(false, 1);
        Did(TryRun(P));
        Log.Add('sel');
        Did(TrySel(P, F));
        Log.Add(StrSubstNo('f=%1 v=%2 m=%3 n=%4', F.GetFilters(), F.GetView(false), F.MarkedOnly(), F.Count()));
        Assert.AreEqual('Yes/;sel;Yes/;f=Id: 0 v=VERSION(1) SORTING(Field1) WHERE(Field1=1(0)) m=No n=0;', Log.Get(), 'P1_Ln_1_a');
    end;

    [Test]
    [HandlerFunctions('HL')]
    procedure P1_Ln_0_r()
    var
        P: Page "PVC P1 L";
        F: Record "PVC Row";
    begin
        Seed(true, 0);
        Did(TryRun(P));
        Log.Add('sel');
        Did(TrySel(P, F));
        Log.Add(StrSubstNo('f=%1 v=%2 m=%3 n=%4', F.GetFilters(), F.GetView(false), F.MarkedOnly(), F.Count()));
        Assert.AreEqual('Yes/FormCloseNotAllowed;sel;Yes/;f=Id: 0 v=VERSION(1) SORTING(Field1) WHERE(Field1=1(0)) m=No n=0;', Log.Get(), 'P1_Ln_0_r');
    end;

    [Test]
    [HandlerFunctions('HL')]
    procedure P1_Ln_0_a()
    var
        P: Page "PVC P1 L";
        F: Record "PVC Row";
    begin
        Seed(false, 0);
        Did(TryRun(P));
        Log.Add('sel');
        Did(TrySel(P, F));
        Log.Add(StrSubstNo('f=%1 v=%2 m=%3 n=%4', F.GetFilters(), F.GetView(false), F.MarkedOnly(), F.Count()));
        Assert.AreEqual('Yes/;sel;Yes/;f=Id: 0 v=VERSION(1) SORTING(Field1) WHERE(Field1=1(0)) m=No n=0;', Log.Get(), 'P1_Ln_0_a');
    end;

    [Test]
    [HandlerFunctions('HL')]
    procedure P1_Ln_3_r()
    var
        P: Page "PVC P1 L";
        F: Record "PVC Row";
    begin
        Seed(true, 3);
        Did(TryRun(P));
        Log.Add('sel');
        Did(TrySel(P, F));
        Log.Add(StrSubstNo('f=%1 v=%2 m=%3 n=%4', F.GetFilters(), F.GetView(false), F.MarkedOnly(), F.Count()));
        Assert.AreEqual('Yes/FormCloseNotAllowed;sel;Yes/;f=Id: 0 v=VERSION(1) SORTING(Field1) WHERE(Field1=1(0)) m=No n=0;', Log.Get(), 'P1_Ln_3_r');
    end;

    [Test]
    [HandlerFunctions('HL')]
    procedure P1_Ln_3_a()
    var
        P: Page "PVC P1 L";
        F: Record "PVC Row";
    begin
        Seed(false, 3);
        Did(TryRun(P));
        Log.Add('sel');
        Did(TrySel(P, F));
        Log.Add(StrSubstNo('f=%1 v=%2 m=%3 n=%4', F.GetFilters(), F.GetView(false), F.MarkedOnly(), F.Count()));
        Assert.AreEqual('Yes/;sel;Yes/;f=Id: 0 v=VERSION(1) SORTING(Field1) WHERE(Field1=1(0)) m=No n=0;', Log.Get(), 'P1_Ln_3_a');
    end;

    [Test]
    [HandlerFunctions('HLI')]
    procedure P1_LI_1_r()
    var
        P: Page "PVC P1 LI";
        F: Record "PVC Row";
    begin
        Seed(true, 1);
        Did(TryRun(P));
        Log.Add('sel');
        Did(TrySel(P, F));
        Log.Add(StrSubstNo('f=%1 v=%2 m=%3 n=%4', F.GetFilters(), F.GetView(false), F.MarkedOnly(), F.Count()));
        Assert.AreEqual('I;Yes/FormCloseNotAllowed;sel;I;Yes/;f=Id: 0 v=VERSION(1) SORTING(Field1) WHERE(Field1=1(0)) m=No n=0;', Log.Get(), 'P1_LI_1_r');
    end;

    [Test]
    [HandlerFunctions('HLI')]
    procedure P1_LI_1_a()
    var
        P: Page "PVC P1 LI";
        F: Record "PVC Row";
    begin
        Seed(false, 1);
        Did(TryRun(P));
        Log.Add('sel');
        Did(TrySel(P, F));
        Log.Add(StrSubstNo('f=%1 v=%2 m=%3 n=%4', F.GetFilters(), F.GetView(false), F.MarkedOnly(), F.Count()));
        Assert.AreEqual('I;Yes/;sel;I;Yes/;f=Id: 0 v=VERSION(1) SORTING(Field1) WHERE(Field1=1(0)) m=No n=0;', Log.Get(), 'P1_LI_1_a');
    end;

    [Test]
    [HandlerFunctions('HLI')]
    procedure P1_LI_0_r()
    var
        P: Page "PVC P1 LI";
        F: Record "PVC Row";
    begin
        Seed(true, 0);
        Did(TryRun(P));
        Log.Add('sel');
        Did(TrySel(P, F));
        Log.Add(StrSubstNo('f=%1 v=%2 m=%3 n=%4', F.GetFilters(), F.GetView(false), F.MarkedOnly(), F.Count()));
        Assert.AreEqual('I;Yes/FormCloseNotAllowed;sel;I;Yes/;f=Id: 0 v=VERSION(1) SORTING(Field1) WHERE(Field1=1(0)) m=No n=0;', Log.Get(), 'P1_LI_0_r');
    end;

    [Test]
    [HandlerFunctions('HLI')]
    procedure P1_LI_0_a()
    var
        P: Page "PVC P1 LI";
        F: Record "PVC Row";
    begin
        Seed(false, 0);
        Did(TryRun(P));
        Log.Add('sel');
        Did(TrySel(P, F));
        Log.Add(StrSubstNo('f=%1 v=%2 m=%3 n=%4', F.GetFilters(), F.GetView(false), F.MarkedOnly(), F.Count()));
        Assert.AreEqual('I;Yes/;sel;I;Yes/;f=Id: 0 v=VERSION(1) SORTING(Field1) WHERE(Field1=1(0)) m=No n=0;', Log.Get(), 'P1_LI_0_a');
    end;

    [Test]
    [HandlerFunctions('HLI')]
    procedure P1_LI_3_r()
    var
        P: Page "PVC P1 LI";
        F: Record "PVC Row";
    begin
        Seed(true, 3);
        Did(TryRun(P));
        Log.Add('sel');
        Did(TrySel(P, F));
        Log.Add(StrSubstNo('f=%1 v=%2 m=%3 n=%4', F.GetFilters(), F.GetView(false), F.MarkedOnly(), F.Count()));
        Assert.AreEqual('I;Yes/FormCloseNotAllowed;sel;I;Yes/;f=Id: 0 v=VERSION(1) SORTING(Field1) WHERE(Field1=1(0)) m=No n=0;', Log.Get(), 'P1_LI_3_r');
    end;

    [Test]
    [HandlerFunctions('HLI')]
    procedure P1_LI_3_a()
    var
        P: Page "PVC P1 LI";
        F: Record "PVC Row";
    begin
        Seed(false, 3);
        Did(TryRun(P));
        Log.Add('sel');
        Did(TrySel(P, F));
        Log.Add(StrSubstNo('f=%1 v=%2 m=%3 n=%4', F.GetFilters(), F.GetView(false), F.MarkedOnly(), F.Count()));
        Assert.AreEqual('I;Yes/;sel;I;Yes/;f=Id: 0 v=VERSION(1) SORTING(Field1) WHERE(Field1=1(0)) m=No n=0;', Log.Get(), 'P1_LI_3_a');
    end;

    [TryFunction]
    local procedure TryRun(var P: Page "PVC P1 C")
    begin
        P.Run();
    end;

    [PageHandler]
    procedure HC(var P: TestPage "PVC P1 C")
    begin
    end;

    [TryFunction]
    local procedure TrySel(var P: Page "PVC P1 C"; var F: Record "PVC Row")
    begin
        P.SetSelectionFilter(F);
    end;

    [TryFunction]
    local procedure TryRun(var P: Page "PVC P1 CI")
    begin
        P.Run();
    end;

    [PageHandler]
    procedure HCI(var P: TestPage "PVC P1 CI")
    begin
    end;

    [TryFunction]
    local procedure TrySel(var P: Page "PVC P1 CI"; var F: Record "PVC Row")
    begin
        P.SetSelectionFilter(F);
    end;

    [TryFunction]
    local procedure TryRun(var P: Page "PVC P1 L")
    begin
        P.Run();
    end;

    [PageHandler]
    procedure HL(var P: TestPage "PVC P1 L")
    begin
    end;

    [TryFunction]
    local procedure TrySel(var P: Page "PVC P1 L"; var F: Record "PVC Row")
    begin
        P.SetSelectionFilter(F);
    end;

    [TryFunction]
    local procedure TryRun(var P: Page "PVC P1 LI")
    begin
        P.Run();
    end;

    [PageHandler]
    procedure HLI(var P: TestPage "PVC P1 LI")
    begin
    end;

    [TryFunction]
    local procedure TrySel(var P: Page "PVC P1 LI"; var F: Record "PVC Row")
    begin
        P.SetSelectionFilter(F);
    end;
}

page 96004 "PVC P2 C"
{
    PageType = Card;
    UsageCategory = None;
    ApplicationArea = All;
    Caption = 'Cap';
    SourceTable = "PVC Row";

    layout { area(Content) { field(IdCtl; Rec.Id) { ApplicationArea = All; } } }

    var
        T: Record "PVC Row" temporary;

    procedure AddOne()
    begin
        T.Id := 5;
        T.Txt := 'x';
        T.Insert();
        T.Init();
        T.Id := 0;
    end;

    procedure Rows(): Integer
    begin
        exit(T.Count());
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        Log: Codeunit "PVC Log";
    begin
        exit(Log.MayClose());
    end;
}

page 96005 "PVC P2 L"
{
    PageType = List;
    UsageCategory = None;
    ApplicationArea = All;
    Caption = 'Cap';
    SourceTable = "PVC Row";

    layout { area(Content) { repeater(R) { field(IdCtl; Rec.Id) { ApplicationArea = All; } } } }

    var
        T: Record "PVC Row" temporary;

    procedure AddOne()
    begin
        T.Id := 5;
        T.Txt := 'x';
        T.Insert();
        T.Init();
        T.Id := 0;
    end;

    procedure Rows(): Integer
    begin
        exit(T.Count());
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        Log: Codeunit "PVC Log";
    begin
        exit(Log.MayClose());
    end;
}

codeunit 96017 "PVC P2"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Log: Codeunit "PVC Log";
        Assert: Codeunit Assert;

    local procedure Seed(Refuse: Boolean; Rows: Integer)
    var
        Row: Record "PVC Row";
        i: Integer;
    begin
        Row.DeleteAll();
        for i := 1 to Rows do begin
            Row.Id := i;
            Row.Txt := Format(10 - i);
            Row.Insert();
        end;
        Log.Start(Refuse);
        ClearLastError();
    end;

    local procedure Did(Ok: Boolean)
    begin
        Log.Add(StrSubstNo('%1/%2', Ok, GetLastErrorCode()));
        ClearLastError();
    end;

    [Test]
    [HandlerFunctions('HC')]
    procedure P2_C_r()
    var
        P: Page "PVC P2 C";
    begin
        Seed(true, 1);
        P.AddOne();
        Did(TryRun(P));
        Log.Add(StrSubstNo('n=%1', P.Rows()));
        Assert.AreEqual('Yes/FormCloseNotAllowed;n=0;', Log.Get(), 'P2_C_r');
    end;

    [Test]
    [HandlerFunctions('HC')]
    procedure P2_C_run2_r()
    var
        P: Page "PVC P2 C";
    begin
        Seed(true, 1);
        P.AddOne();
        Did(TryRun(P));
        Did(TryRun(P));
        Log.Add(StrSubstNo('n=%1', P.Rows()));
        Assert.AreEqual('Yes/FormCloseNotAllowed;Yes/FormCloseNotAllowed;n=0;', Log.Get(), 'P2_C_run2_r');
    end;

    [Test]
    [HandlerFunctions('HC')]
    procedure P2_C_a()
    var
        P: Page "PVC P2 C";
    begin
        Seed(false, 1);
        P.AddOne();
        Did(TryRun(P));
        Log.Add(StrSubstNo('n=%1', P.Rows()));
        Assert.AreEqual('Yes/;n=0;', Log.Get(), 'P2_C_a');
    end;

    [Test]
    [HandlerFunctions('HC')]
    procedure P2_C_run2_a()
    var
        P: Page "PVC P2 C";
    begin
        Seed(false, 1);
        P.AddOne();
        Did(TryRun(P));
        Did(TryRun(P));
        Log.Add(StrSubstNo('n=%1', P.Rows()));
        Assert.AreEqual('Yes/;Yes/;n=0;', Log.Get(), 'P2_C_run2_a');
    end;

    [Test]
    [HandlerFunctions('HL')]
    procedure P2_L_r()
    var
        P: Page "PVC P2 L";
    begin
        Seed(true, 1);
        P.AddOne();
        Did(TryRun(P));
        Log.Add(StrSubstNo('n=%1', P.Rows()));
        Assert.AreEqual('Yes/FormCloseNotAllowed;n=0;', Log.Get(), 'P2_L_r');
    end;

    [Test]
    [HandlerFunctions('HL')]
    procedure P2_L_run2_r()
    var
        P: Page "PVC P2 L";
    begin
        Seed(true, 1);
        P.AddOne();
        Did(TryRun(P));
        Did(TryRun(P));
        Log.Add(StrSubstNo('n=%1', P.Rows()));
        Assert.AreEqual('Yes/FormCloseNotAllowed;Yes/FormCloseNotAllowed;n=0;', Log.Get(), 'P2_L_run2_r');
    end;

    [Test]
    [HandlerFunctions('HL')]
    procedure P2_L_a()
    var
        P: Page "PVC P2 L";
    begin
        Seed(false, 1);
        P.AddOne();
        Did(TryRun(P));
        Log.Add(StrSubstNo('n=%1', P.Rows()));
        Assert.AreEqual('Yes/;n=0;', Log.Get(), 'P2_L_a');
    end;

    [Test]
    [HandlerFunctions('HL')]
    procedure P2_L_run2_a()
    var
        P: Page "PVC P2 L";
    begin
        Seed(false, 1);
        P.AddOne();
        Did(TryRun(P));
        Did(TryRun(P));
        Log.Add(StrSubstNo('n=%1', P.Rows()));
        Assert.AreEqual('Yes/;Yes/;n=0;', Log.Get(), 'P2_L_run2_a');
    end;

    [TryFunction]
    local procedure TryRun(var P: Page "PVC P2 C")
    begin
        P.Run();
    end;

    [PageHandler]
    procedure HC(var P: TestPage "PVC P2 C")
    begin
    end;

    [TryFunction]
    local procedure TryRun(var P: Page "PVC P2 L")
    begin
        P.Run();
    end;

    [PageHandler]
    procedure HL(var P: TestPage "PVC P2 L")
    begin
    end;
}

page 96006 "PVC P3 C"
{
    PageType = Card;
    UsageCategory = None;
    ApplicationArea = All;
    Caption = 'Cap';
    SourceTable = "PVC Row";

    layout { area(Content) { field(IdCtl; Rec.Id) { ApplicationArea = All; } } }

    var
        G: Record "PVC Row";

    procedure SetSort()
    begin
        G.SetCurrentKey(Txt);
        G.Ascending(false);
    end;

    procedure SetDesc()
    begin
        G.Ascending(false);
    end;

    procedure SetKeyField()
    begin
        G.Id := 7;
    end;

    procedure ReadAll(): Text
    begin
        exit(StrSubstNo('key=%1 asc=%2 id=%3', G.CurrentKey(), G.Ascending(), G.Id));
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        Log: Codeunit "PVC Log";
    begin
        exit(Log.MayClose());
    end;
}

codeunit 96018 "PVC P3"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Log: Codeunit "PVC Log";
        Assert: Codeunit Assert;

    local procedure Seed(Refuse: Boolean; Rows: Integer)
    var
        Row: Record "PVC Row";
        i: Integer;
    begin
        Row.DeleteAll();
        for i := 1 to Rows do begin
            Row.Id := i;
            Row.Txt := Format(10 - i);
            Row.Insert();
        end;
        Log.Start(Refuse);
        ClearLastError();
    end;

    local procedure Did(Ok: Boolean)
    begin
        Log.Add(StrSubstNo('%1/%2', Ok, GetLastErrorCode()));
        ClearLastError();
    end;

    [Test]
    [HandlerFunctions('HC')]
    procedure P3_SetSort_r()
    var
        P: Page "PVC P3 C";
    begin
        Seed(true, 1);
        P.SetSort();
        Did(TryRun(P));
        Log.Add(P.ReadAll());
        Assert.AreEqual('Yes/FormCloseNotAllowed;key=Id asc=Yes id=0;', Log.Get(), 'P3_SetSort_r');
    end;

    [Test]
    [HandlerFunctions('HC')]
    procedure P3_SetSort_a()
    var
        P: Page "PVC P3 C";
    begin
        Seed(false, 1);
        P.SetSort();
        Did(TryRun(P));
        Log.Add(P.ReadAll());
        Assert.AreEqual('Yes/;key=Id asc=Yes id=0;', Log.Get(), 'P3_SetSort_a');
    end;

    [Test]
    [HandlerFunctions('HC')]
    procedure P3_SetDesc_r()
    var
        P: Page "PVC P3 C";
    begin
        Seed(true, 1);
        P.SetDesc();
        Did(TryRun(P));
        Log.Add(P.ReadAll());
        Assert.AreEqual('Yes/FormCloseNotAllowed;key=Id asc=Yes id=0;', Log.Get(), 'P3_SetDesc_r');
    end;

    [Test]
    [HandlerFunctions('HC')]
    procedure P3_SetDesc_a()
    var
        P: Page "PVC P3 C";
    begin
        Seed(false, 1);
        P.SetDesc();
        Did(TryRun(P));
        Log.Add(P.ReadAll());
        Assert.AreEqual('Yes/;key=Id asc=Yes id=0;', Log.Get(), 'P3_SetDesc_a');
    end;

    [Test]
    [HandlerFunctions('HC')]
    procedure P3_SetKeyField_r()
    var
        P: Page "PVC P3 C";
    begin
        Seed(true, 1);
        P.SetKeyField();
        Did(TryRun(P));
        Log.Add(P.ReadAll());
        Assert.AreEqual('Yes/FormCloseNotAllowed;key=Id asc=Yes id=0;', Log.Get(), 'P3_SetKeyField_r');
    end;

    [Test]
    [HandlerFunctions('HC')]
    procedure P3_SetKeyField_a()
    var
        P: Page "PVC P3 C";
    begin
        Seed(false, 1);
        P.SetKeyField();
        Did(TryRun(P));
        Log.Add(P.ReadAll());
        Assert.AreEqual('Yes/;key=Id asc=Yes id=0;', Log.Get(), 'P3_SetKeyField_a');
    end;

    [TryFunction]
    local procedure TryRun(var P: Page "PVC P3 C")
    begin
        P.Run();
    end;

    [PageHandler]
    procedure HC(var P: TestPage "PVC P3 C")
    begin
    end;
}

page 96007 "PVC P4 C"
{
    PageType = Card;
    UsageCategory = None;
    ApplicationArea = All;
    Caption = 'Cap';
    SourceTable = "PVC Row";

    layout { area(Content) { field(IdCtl; Rec.Id) { ApplicationArea = All; } } }

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        Log: Codeunit "PVC Log";
    begin
        exit(Log.MayClose());
    end;
}

pageextension 96000 "PVC P4 Ext" extends "PVC P4 C"
{
    trigger OnOpenPage()
    var
        Log: Codeunit "PVC Log";
    begin
        Log.Add(StrSubstNo('open g=%1', G));
        G := 7;
    end;

    var
        G: Integer;

    procedure ReadG(): Integer
    begin
        exit(G);
    end;
}

codeunit 96019 "PVC P4"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Log: Codeunit "PVC Log";
        Assert: Codeunit Assert;

    local procedure Seed(Refuse: Boolean; Rows: Integer)
    var
        Row: Record "PVC Row";
        i: Integer;
    begin
        Row.DeleteAll();
        for i := 1 to Rows do begin
            Row.Id := i;
            Row.Txt := Format(10 - i);
            Row.Insert();
        end;
        Log.Start(Refuse);
        ClearLastError();
    end;

    local procedure Did(Ok: Boolean)
    begin
        Log.Add(StrSubstNo('%1/%2', Ok, GetLastErrorCode()));
        ClearLastError();
    end;

    [Test]
    [HandlerFunctions('HC')]
    procedure P4_run2_r()
    var
        P: Page "PVC P4 C";
    begin
        Seed(true, 1);
        Did(TryRun(P));
        Did(TryRun(P));
        Assert.AreEqual('open g=0;Yes/FormCloseNotAllowed;open g=0;Yes/FormCloseNotAllowed;', Log.Get(), 'P4_run2_r');
    end;

    [Test]
    [HandlerFunctions('HC')]
    procedure P4_read_r()
    var
        P: Page "PVC P4 C";
    begin
        Seed(true, 1);
        Did(TryRun(P));
        Log.Add(StrSubstNo('g=%1', P.ReadG()));
        Assert.AreEqual('open g=0;Yes/FormCloseNotAllowed;g=0;', Log.Get(), 'P4_read_r');
    end;

    [Test]
    [HandlerFunctions('HC')]
    procedure P4_run2_a()
    var
        P: Page "PVC P4 C";
    begin
        Seed(false, 1);
        Did(TryRun(P));
        Did(TryRun(P));
        Assert.AreEqual('open g=0;Yes/;open g=0;Yes/;', Log.Get(), 'P4_run2_a');
    end;

    [Test]
    [HandlerFunctions('HC')]
    procedure P4_read_a()
    var
        P: Page "PVC P4 C";
    begin
        Seed(false, 1);
        Did(TryRun(P));
        Log.Add(StrSubstNo('g=%1', P.ReadG()));
        Assert.AreEqual('open g=0;Yes/;g=0;', Log.Get(), 'P4_read_a');
    end;

    [TryFunction]
    local procedure TryRun(var P: Page "PVC P4 C")
    begin
        P.Run();
    end;

    [PageHandler]
    procedure HC(var P: TestPage "PVC P4 C")
    begin
    end;
}

page 96008 "PVC P5 D"
{
    PageType = StandardDialog;
    UsageCategory = None;
    ApplicationArea = All;
    Caption = 'Cap';

    layout { area(Content) { field(FixCtl; 1) { ApplicationArea = All; Caption = 'Fix'; } } }

    trigger OnInit()
    var
        Log: Codeunit "PVC Log";
    begin
        Log.Add('I');
    end;

    procedure Touch(): Integer
    begin
        exit(1);
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        Log: Codeunit "PVC Log";
    begin
        exit(Log.MayClose());
    end;
}

page 96009 "PVC P5 C"
{
    PageType = Card;
    UsageCategory = None;
    ApplicationArea = All;
    Caption = 'Cap';
    SourceTable = "PVC Row";

    layout { area(Content) { field(IdCtl; Rec.Id) { ApplicationArea = All; } } }

    trigger OnInit()
    var
        Log: Codeunit "PVC Log";
    begin
        Log.Add('I');
    end;

    procedure Touch(): Integer
    begin
        exit(1);
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        Log: Codeunit "PVC Log";
    begin
        exit(Log.MayClose());
    end;
}

codeunit 96020 "PVC P5"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Log: Codeunit "PVC Log";
        Assert: Codeunit Assert;

    local procedure Seed(Refuse: Boolean; Rows: Integer)
    var
        Row: Record "PVC Row";
        i: Integer;
    begin
        Row.DeleteAll();
        for i := 1 to Rows do begin
            Row.Id := i;
            Row.Txt := Format(10 - i);
            Row.Insert();
        end;
        Log.Start(Refuse);
        ClearLastError();
    end;

    local procedure Did(Ok: Boolean)
    begin
        Log.Add(StrSubstNo('%1/%2', Ok, GetLastErrorCode()));
        ClearLastError();
    end;

    [Test]
    [HandlerFunctions('HD')]
    procedure P5_D_call_r()
    var
        P: Page "PVC P5 D";
    begin
        Seed(true, 1);
        Did(TryRun(P));
        Log.Add('use');
        Log.Add(StrSubstNo('t=%1', P.Touch()));
        Assert.AreEqual('I;Yes/FormCloseNotAllowed;use;I;t=1;', Log.Get(), 'P5_D_call_r');
    end;

    [Test]
    [HandlerFunctions('HD')]
    procedure P5_D_call_a()
    var
        P: Page "PVC P5 D";
    begin
        Seed(false, 1);
        Did(TryRun(P));
        Log.Add('use');
        Log.Add(StrSubstNo('t=%1', P.Touch()));
        Assert.AreEqual('I;Yes/;use;I;t=1;', Log.Get(), 'P5_D_call_a');
    end;

    [Test]
    [HandlerFunctions('HD')]
    procedure P5_D_lookup_r()
    var
        P: Page "PVC P5 D";
    begin
        Seed(true, 1);
        Did(TryRun(P));
        Log.Add('use');
        Log.Add(StrSubstNo('lm=%1', P.LookupMode()));
        Assert.AreEqual('I;Yes/FormCloseNotAllowed;use;I;lm=No;', Log.Get(), 'P5_D_lookup_r');
    end;

    [Test]
    [HandlerFunctions('HD')]
    procedure P5_D_lookup_a()
    var
        P: Page "PVC P5 D";
    begin
        Seed(false, 1);
        Did(TryRun(P));
        Log.Add('use');
        Log.Add(StrSubstNo('lm=%1', P.LookupMode()));
        Assert.AreEqual('I;Yes/;use;I;lm=No;', Log.Get(), 'P5_D_lookup_a');
    end;

    [Test]
    [HandlerFunctions('HD')]
    procedure P5_D_caption_r()
    var
        P: Page "PVC P5 D";
    begin
        Seed(true, 1);
        Did(TryRun(P));
        Log.Add('use');
        Log.Add(StrSubstNo('cap=%1', P.Caption()));
        Assert.AreEqual('I;Yes/FormCloseNotAllowed;use;I;cap=Cap;', Log.Get(), 'P5_D_caption_r');
    end;

    [Test]
    [HandlerFunctions('HD')]
    procedure P5_D_caption_a()
    var
        P: Page "PVC P5 D";
    begin
        Seed(false, 1);
        Did(TryRun(P));
        Log.Add('use');
        Log.Add(StrSubstNo('cap=%1', P.Caption()));
        Assert.AreEqual('I;Yes/;use;I;cap=Cap;', Log.Get(), 'P5_D_caption_a');
    end;

    [Test]
    [HandlerFunctions('HD')]
    procedure P5_D_editable_r()
    var
        P: Page "PVC P5 D";
    begin
        Seed(true, 1);
        Did(TryRun(P));
        Log.Add('use');
        Log.Add(StrSubstNo('ed=%1', P.Editable()));
        Assert.AreEqual('I;Yes/FormCloseNotAllowed;use;I;ed=Yes;', Log.Get(), 'P5_D_editable_r');
    end;

    [Test]
    [HandlerFunctions('HD')]
    procedure P5_D_editable_a()
    var
        P: Page "PVC P5 D";
    begin
        Seed(false, 1);
        Did(TryRun(P));
        Log.Add('use');
        Log.Add(StrSubstNo('ed=%1', P.Editable()));
        Assert.AreEqual('I;Yes/;use;I;ed=Yes;', Log.Get(), 'P5_D_editable_a');
    end;

    [Test]
    [HandlerFunctions('HD')]
    procedure P5_D_setcaption_r()
    var
        P: Page "PVC P5 D";
    begin
        Seed(true, 1);
        Did(TryRun(P));
        Log.Add('use');
        P.Caption('New');
        Assert.AreEqual('I;Yes/FormCloseNotAllowed;use;I;', Log.Get(), 'P5_D_setcaption_r');
    end;

    [Test]
    [HandlerFunctions('HD')]
    procedure P5_D_setcaption_a()
    var
        P: Page "PVC P5 D";
    begin
        Seed(false, 1);
        Did(TryRun(P));
        Log.Add('use');
        P.Caption('New');
        Assert.AreEqual('I;Yes/;use;I;', Log.Get(), 'P5_D_setcaption_a');
    end;

    [Test]
    [HandlerFunctions('HD')]
    procedure P5_D_run_r()
    var
        P: Page "PVC P5 D";
    begin
        Seed(true, 1);
        Did(TryRun(P));
        Log.Add('use');
        Did(TryRun(P));
        Assert.AreEqual('I;Yes/FormCloseNotAllowed;use;I;Yes/FormCloseNotAllowed;', Log.Get(), 'P5_D_run_r');
    end;

    [Test]
    [HandlerFunctions('HD')]
    procedure P5_D_run_a()
    var
        P: Page "PVC P5 D";
    begin
        Seed(false, 1);
        Did(TryRun(P));
        Log.Add('use');
        Did(TryRun(P));
        Assert.AreEqual('I;Yes/;use;I;Yes/;', Log.Get(), 'P5_D_run_a');
    end;

    [Test]
    [HandlerFunctions('HC')]
    procedure P5_C_call_r()
    var
        P: Page "PVC P5 C";
    begin
        Seed(true, 1);
        Did(TryRun(P));
        Log.Add('use');
        Log.Add(StrSubstNo('t=%1', P.Touch()));
        Assert.AreEqual('I;Yes/FormCloseNotAllowed;use;I;t=1;', Log.Get(), 'P5_C_call_r');
    end;

    [Test]
    [HandlerFunctions('HC')]
    procedure P5_C_call_a()
    var
        P: Page "PVC P5 C";
    begin
        Seed(false, 1);
        Did(TryRun(P));
        Log.Add('use');
        Log.Add(StrSubstNo('t=%1', P.Touch()));
        Assert.AreEqual('I;Yes/;use;I;t=1;', Log.Get(), 'P5_C_call_a');
    end;

    [Test]
    [HandlerFunctions('HC')]
    procedure P5_C_lookup_r()
    var
        P: Page "PVC P5 C";
    begin
        Seed(true, 1);
        Did(TryRun(P));
        Log.Add('use');
        Log.Add(StrSubstNo('lm=%1', P.LookupMode()));
        Assert.AreEqual('I;Yes/FormCloseNotAllowed;use;I;lm=No;', Log.Get(), 'P5_C_lookup_r');
    end;

    [Test]
    [HandlerFunctions('HC')]
    procedure P5_C_lookup_a()
    var
        P: Page "PVC P5 C";
    begin
        Seed(false, 1);
        Did(TryRun(P));
        Log.Add('use');
        Log.Add(StrSubstNo('lm=%1', P.LookupMode()));
        Assert.AreEqual('I;Yes/;use;I;lm=No;', Log.Get(), 'P5_C_lookup_a');
    end;

    [Test]
    [HandlerFunctions('HC')]
    procedure P5_C_caption_r()
    var
        P: Page "PVC P5 C";
    begin
        Seed(true, 1);
        Did(TryRun(P));
        Log.Add('use');
        Log.Add(StrSubstNo('cap=%1', P.Caption()));
        Assert.AreEqual('I;Yes/FormCloseNotAllowed;use;I;cap=Cap;', Log.Get(), 'P5_C_caption_r');
    end;

    [Test]
    [HandlerFunctions('HC')]
    procedure P5_C_caption_a()
    var
        P: Page "PVC P5 C";
    begin
        Seed(false, 1);
        Did(TryRun(P));
        Log.Add('use');
        Log.Add(StrSubstNo('cap=%1', P.Caption()));
        Assert.AreEqual('I;Yes/;use;I;cap=Cap;', Log.Get(), 'P5_C_caption_a');
    end;

    [Test]
    [HandlerFunctions('HC')]
    procedure P5_C_editable_r()
    var
        P: Page "PVC P5 C";
    begin
        Seed(true, 1);
        Did(TryRun(P));
        Log.Add('use');
        Log.Add(StrSubstNo('ed=%1', P.Editable()));
        Assert.AreEqual('I;Yes/FormCloseNotAllowed;use;I;ed=Yes;', Log.Get(), 'P5_C_editable_r');
    end;

    [Test]
    [HandlerFunctions('HC')]
    procedure P5_C_editable_a()
    var
        P: Page "PVC P5 C";
    begin
        Seed(false, 1);
        Did(TryRun(P));
        Log.Add('use');
        Log.Add(StrSubstNo('ed=%1', P.Editable()));
        Assert.AreEqual('I;Yes/;use;I;ed=Yes;', Log.Get(), 'P5_C_editable_a');
    end;

    [Test]
    [HandlerFunctions('HC')]
    procedure P5_C_setcaption_r()
    var
        P: Page "PVC P5 C";
    begin
        Seed(true, 1);
        Did(TryRun(P));
        Log.Add('use');
        P.Caption('New');
        Assert.AreEqual('I;Yes/FormCloseNotAllowed;use;I;', Log.Get(), 'P5_C_setcaption_r');
    end;

    [Test]
    [HandlerFunctions('HC')]
    procedure P5_C_setcaption_a()
    var
        P: Page "PVC P5 C";
    begin
        Seed(false, 1);
        Did(TryRun(P));
        Log.Add('use');
        P.Caption('New');
        Assert.AreEqual('I;Yes/;use;I;', Log.Get(), 'P5_C_setcaption_a');
    end;

    [Test]
    [HandlerFunctions('HC')]
    procedure P5_C_run_r()
    var
        P: Page "PVC P5 C";
    begin
        Seed(true, 1);
        Did(TryRun(P));
        Log.Add('use');
        Did(TryRun(P));
        Assert.AreEqual('I;Yes/FormCloseNotAllowed;use;I;Yes/FormCloseNotAllowed;', Log.Get(), 'P5_C_run_r');
    end;

    [Test]
    [HandlerFunctions('HC')]
    procedure P5_C_run_a()
    var
        P: Page "PVC P5 C";
    begin
        Seed(false, 1);
        Did(TryRun(P));
        Log.Add('use');
        Did(TryRun(P));
        Assert.AreEqual('I;Yes/;use;I;Yes/;', Log.Get(), 'P5_C_run_a');
    end;

    [Test]
    [HandlerFunctions('HC')]
    procedure P5_C_getrec_r()
    var
        P: Page "PVC P5 C";
        Row: Record "PVC Row";
    begin
        Seed(true, 1);
        Did(TryRun(P));
        Log.Add('use');
        P.GetRecord(Row); Log.Add(StrSubstNo('id=%1', Row.Id));
        Assert.AreEqual('I;Yes/FormCloseNotAllowed;use;I;id=0;', Log.Get(), 'P5_C_getrec_r');
    end;

    [Test]
    [HandlerFunctions('HC')]
    procedure P5_C_getrec_a()
    var
        P: Page "PVC P5 C";
        Row: Record "PVC Row";
    begin
        Seed(false, 1);
        Did(TryRun(P));
        Log.Add('use');
        P.GetRecord(Row); Log.Add(StrSubstNo('id=%1', Row.Id));
        Assert.AreEqual('I;Yes/;use;I;id=0;', Log.Get(), 'P5_C_getrec_a');
    end;

    [TryFunction]
    local procedure TryRun(var P: Page "PVC P5 D")
    begin
        P.Run();
    end;

    [TryFunction]
    local procedure TryRun(var P: Page "PVC P5 C")
    begin
        P.Run();
    end;

    [PageHandler]
    procedure HD(var P: TestPage "PVC P5 D")
    begin
    end;

    [PageHandler]
    procedure HC(var P: TestPage "PVC P5 C")
    begin
    end;
}

page 96010 "PVC P6 C"
{
    PageType = Card;
    UsageCategory = None;
    ApplicationArea = All;
    Caption = 'Cap';
    SourceTable = "PVC Row";

    layout { area(Content) { field(IdCtl; Rec.Id) { ApplicationArea = All; } } }

    trigger OnOpenPage()
    var
        Log: Codeunit "PVC Log";
    begin
        Log.Add(StrSubstNo('open id=%1', Rec.Id));
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        Log: Codeunit "PVC Log";
    begin
        exit(Log.MayClose());
    end;
}

page 96011 "PVC P6 CE"
{
    PageType = Card;
    UsageCategory = None;
    ApplicationArea = All;
    Caption = 'Cap';
    SourceTable = "PVC Row";

    layout { area(Content) { field(IdCtl; Rec.Id) { ApplicationArea = All; } } }

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        Log: Codeunit "PVC Log";
    begin
        exit(Log.MayClose());
    end;
}

codeunit 96021 "PVC P6 C Ev"
{
    [EventSubscriber(ObjectType::Page, Page::"PVC P6 CE", 'OnOpenPageEvent', '', false, false)]
    local procedure Opened(var Rec: Record "PVC Row")
    var
        Log: Codeunit "PVC Log";
    begin
        Log.Add(StrSubstNo('ev id=%1', Rec.Id));
    end;
}

page 96012 "PVC P6 L"
{
    PageType = List;
    UsageCategory = None;
    ApplicationArea = All;
    Caption = 'Cap';
    SourceTable = "PVC Row";

    layout { area(Content) { repeater(R) { field(IdCtl; Rec.Id) { ApplicationArea = All; } } } }

    trigger OnOpenPage()
    var
        Log: Codeunit "PVC Log";
    begin
        Log.Add(StrSubstNo('open id=%1', Rec.Id));
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        Log: Codeunit "PVC Log";
    begin
        exit(Log.MayClose());
    end;
}

page 96013 "PVC P6 LE"
{
    PageType = List;
    UsageCategory = None;
    ApplicationArea = All;
    Caption = 'Cap';
    SourceTable = "PVC Row";

    layout { area(Content) { repeater(R) { field(IdCtl; Rec.Id) { ApplicationArea = All; } } } }

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        Log: Codeunit "PVC Log";
    begin
        exit(Log.MayClose());
    end;
}

codeunit 96022 "PVC P6 L Ev"
{
    [EventSubscriber(ObjectType::Page, Page::"PVC P6 LE", 'OnOpenPageEvent', '', false, false)]
    local procedure Opened(var Rec: Record "PVC Row")
    var
        Log: Codeunit "PVC Log";
    begin
        Log.Add(StrSubstNo('ev id=%1', Rec.Id));
    end;
}

codeunit 96023 "PVC P6"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Log: Codeunit "PVC Log";
        Assert: Codeunit Assert;

    local procedure Seed(Refuse: Boolean; Rows: Integer)
    var
        Row: Record "PVC Row";
        i: Integer;
    begin
        Row.DeleteAll();
        for i := 1 to Rows do begin
            Row.Id := i;
            Row.Txt := Format(10 - i);
            Row.Insert();
        end;
        Log.Start(Refuse);
        ClearLastError();
    end;

    local procedure Did(Ok: Boolean)
    begin
        Log.Add(StrSubstNo('%1/%2', Ok, GetLastErrorCode()));
        ClearLastError();
    end;

    [Test]
    [HandlerFunctions('HC')]
    procedure P6_Co_1_r()
    var
        P: Page "PVC P6 C";
        Row: Record "PVC Row";
    begin
        Seed(true, 1);
        Row.Get(1);
        P.SetRecord(Row);
        Did(TryRun(P));
        Did(TryRun(P));
        Assert.AreEqual('open id=1;shows 1;Yes/FormCloseNotAllowed;open id=0;shows 1;Yes/FormCloseNotAllowed;', Log.Get(), 'P6_Co_1_r');
    end;

    [Test]
    [HandlerFunctions('HC')]
    procedure P6_Co_1_a()
    var
        P: Page "PVC P6 C";
        Row: Record "PVC Row";
    begin
        Seed(false, 1);
        Row.Get(1);
        P.SetRecord(Row);
        Did(TryRun(P));
        Did(TryRun(P));
        Assert.AreEqual('open id=1;shows 1;Yes/;open id=0;shows 1;Yes/;', Log.Get(), 'P6_Co_1_a');
    end;

    [Test]
    [HandlerFunctions('HC')]
    procedure P6_Co_2_r()
    var
        P: Page "PVC P6 C";
        Row: Record "PVC Row";
    begin
        Seed(true, 2);
        Row.Get(2);
        P.SetRecord(Row);
        Did(TryRun(P));
        Did(TryRun(P));
        Assert.AreEqual('open id=2;shows 2;Yes/FormCloseNotAllowed;open id=0;shows 1;Yes/FormCloseNotAllowed;', Log.Get(), 'P6_Co_2_r');
    end;

    [Test]
    [HandlerFunctions('HC')]
    procedure P6_Co_2_a()
    var
        P: Page "PVC P6 C";
        Row: Record "PVC Row";
    begin
        Seed(false, 2);
        Row.Get(2);
        P.SetRecord(Row);
        Did(TryRun(P));
        Did(TryRun(P));
        Assert.AreEqual('open id=2;shows 2;Yes/;open id=0;shows 1;Yes/;', Log.Get(), 'P6_Co_2_a');
    end;

    [Test]
    [HandlerFunctions('HCE')]
    procedure P6_CE_1_r()
    var
        P: Page "PVC P6 CE";
        Row: Record "PVC Row";
    begin
        Seed(true, 1);
        Row.Get(1);
        P.SetRecord(Row);
        Did(TryRun(P));
        Did(TryRun(P));
        Assert.AreEqual('ev id=1;shows 1;Yes/FormCloseNotAllowed;ev id=0;shows 1;Yes/FormCloseNotAllowed;', Log.Get(), 'P6_CE_1_r');
    end;

    [Test]
    [HandlerFunctions('HCE')]
    procedure P6_CE_1_a()
    var
        P: Page "PVC P6 CE";
        Row: Record "PVC Row";
    begin
        Seed(false, 1);
        Row.Get(1);
        P.SetRecord(Row);
        Did(TryRun(P));
        Did(TryRun(P));
        Assert.AreEqual('ev id=1;shows 1;Yes/;ev id=0;shows 1;Yes/;', Log.Get(), 'P6_CE_1_a');
    end;

    [Test]
    [HandlerFunctions('HCE')]
    procedure P6_CE_2_r()
    var
        P: Page "PVC P6 CE";
        Row: Record "PVC Row";
    begin
        Seed(true, 2);
        Row.Get(2);
        P.SetRecord(Row);
        Did(TryRun(P));
        Did(TryRun(P));
        Assert.AreEqual('ev id=2;shows 2;Yes/FormCloseNotAllowed;ev id=0;shows 1;Yes/FormCloseNotAllowed;', Log.Get(), 'P6_CE_2_r');
    end;

    [Test]
    [HandlerFunctions('HCE')]
    procedure P6_CE_2_a()
    var
        P: Page "PVC P6 CE";
        Row: Record "PVC Row";
    begin
        Seed(false, 2);
        Row.Get(2);
        P.SetRecord(Row);
        Did(TryRun(P));
        Did(TryRun(P));
        Assert.AreEqual('ev id=2;shows 2;Yes/;ev id=0;shows 1;Yes/;', Log.Get(), 'P6_CE_2_a');
    end;

    [Test]
    [HandlerFunctions('HL')]
    procedure P6_Lo_1_r()
    var
        P: Page "PVC P6 L";
        Row: Record "PVC Row";
    begin
        Seed(true, 1);
        Row.Get(1);
        P.SetRecord(Row);
        Did(TryRun(P));
        Did(TryRun(P));
        Assert.AreEqual('open id=1;shows 1;Yes/FormCloseNotAllowed;open id=0;shows 1;Yes/FormCloseNotAllowed;', Log.Get(), 'P6_Lo_1_r');
    end;

    [Test]
    [HandlerFunctions('HL')]
    procedure P6_Lo_1_a()
    var
        P: Page "PVC P6 L";
        Row: Record "PVC Row";
    begin
        Seed(false, 1);
        Row.Get(1);
        P.SetRecord(Row);
        Did(TryRun(P));
        Did(TryRun(P));
        Assert.AreEqual('open id=1;shows 1;Yes/;open id=0;shows 1;Yes/;', Log.Get(), 'P6_Lo_1_a');
    end;

    [Test]
    [HandlerFunctions('HL')]
    procedure P6_Lo_2_r()
    var
        P: Page "PVC P6 L";
        Row: Record "PVC Row";
    begin
        Seed(true, 2);
        Row.Get(2);
        P.SetRecord(Row);
        Did(TryRun(P));
        Did(TryRun(P));
        Assert.AreEqual('open id=2;shows 2;Yes/FormCloseNotAllowed;open id=0;shows 1;Yes/FormCloseNotAllowed;', Log.Get(), 'P6_Lo_2_r');
    end;

    [Test]
    [HandlerFunctions('HL')]
    procedure P6_Lo_2_a()
    var
        P: Page "PVC P6 L";
        Row: Record "PVC Row";
    begin
        Seed(false, 2);
        Row.Get(2);
        P.SetRecord(Row);
        Did(TryRun(P));
        Did(TryRun(P));
        Assert.AreEqual('open id=2;shows 2;Yes/;open id=0;shows 1;Yes/;', Log.Get(), 'P6_Lo_2_a');
    end;

    [Test]
    [HandlerFunctions('HLE')]
    procedure P6_LE_1_r()
    var
        P: Page "PVC P6 LE";
        Row: Record "PVC Row";
    begin
        Seed(true, 1);
        Row.Get(1);
        P.SetRecord(Row);
        Did(TryRun(P));
        Did(TryRun(P));
        Assert.AreEqual('ev id=1;shows 1;Yes/FormCloseNotAllowed;ev id=0;shows 1;Yes/FormCloseNotAllowed;', Log.Get(), 'P6_LE_1_r');
    end;

    [Test]
    [HandlerFunctions('HLE')]
    procedure P6_LE_1_a()
    var
        P: Page "PVC P6 LE";
        Row: Record "PVC Row";
    begin
        Seed(false, 1);
        Row.Get(1);
        P.SetRecord(Row);
        Did(TryRun(P));
        Did(TryRun(P));
        Assert.AreEqual('ev id=1;shows 1;Yes/;ev id=0;shows 1;Yes/;', Log.Get(), 'P6_LE_1_a');
    end;

    [Test]
    [HandlerFunctions('HLE')]
    procedure P6_LE_2_r()
    var
        P: Page "PVC P6 LE";
        Row: Record "PVC Row";
    begin
        Seed(true, 2);
        Row.Get(2);
        P.SetRecord(Row);
        Did(TryRun(P));
        Did(TryRun(P));
        Assert.AreEqual('ev id=2;shows 2;Yes/FormCloseNotAllowed;ev id=0;shows 1;Yes/FormCloseNotAllowed;', Log.Get(), 'P6_LE_2_r');
    end;

    [Test]
    [HandlerFunctions('HLE')]
    procedure P6_LE_2_a()
    var
        P: Page "PVC P6 LE";
        Row: Record "PVC Row";
    begin
        Seed(false, 2);
        Row.Get(2);
        P.SetRecord(Row);
        Did(TryRun(P));
        Did(TryRun(P));
        Assert.AreEqual('ev id=2;shows 2;Yes/;ev id=0;shows 1;Yes/;', Log.Get(), 'P6_LE_2_a');
    end;

    [TryFunction]
    local procedure TryRun(var P: Page "PVC P6 C")
    begin
        P.Run();
    end;

    [PageHandler]
    procedure HC(var P: TestPage "PVC P6 C")
    begin
        Log.Add('shows ' + P.IdCtl.Value());
    end;

    [TryFunction]
    local procedure TryRun(var P: Page "PVC P6 CE")
    begin
        P.Run();
    end;

    [PageHandler]
    procedure HCE(var P: TestPage "PVC P6 CE")
    begin
        Log.Add('shows ' + P.IdCtl.Value());
    end;

    [TryFunction]
    local procedure TryRun(var P: Page "PVC P6 L")
    begin
        P.Run();
    end;

    [PageHandler]
    procedure HL(var P: TestPage "PVC P6 L")
    begin
        Log.Add('shows ' + P.IdCtl.Value());
    end;

    [TryFunction]
    local procedure TryRun(var P: Page "PVC P6 LE")
    begin
        P.Run();
    end;

    [PageHandler]
    procedure HLE(var P: TestPage "PVC P6 LE")
    begin
        Log.Add('shows ' + P.IdCtl.Value());
    end;
}

page 96018 "PVC P8 S C"
{
    PageType = Card;
    UsageCategory = None;
    ApplicationArea = All;
    Caption = 'Cap';
    SourceTable = "PVC Row";

    layout { area(Content) { field(IdCtl; Rec.Id) { ApplicationArea = All; } } }

    trigger OnOpenPage()
    var
        Log: Codeunit "PVC Log";
    begin
        Log.Add(StrSubstNo('open id=%1 n=%2 f=%3', Rec.Id, Rec.Count(), Rec.GetFilters()));
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        Log: Codeunit "PVC Log";
    begin
        exit(Log.MayClose());
    end;
}

page 96019 "PVC P8 S L"
{
    PageType = List;
    UsageCategory = None;
    ApplicationArea = All;
    Caption = 'Cap';
    SourceTable = "PVC Row";

    layout { area(Content) { repeater(R) { field(IdCtl; Rec.Id) { ApplicationArea = All; } } } }

    trigger OnOpenPage()
    var
        Log: Codeunit "PVC Log";
    begin
        Log.Add(StrSubstNo('open id=%1 n=%2 f=%3', Rec.Id, Rec.Count(), Rec.GetFilters()));
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        Log: Codeunit "PVC Log";
    begin
        exit(Log.MayClose());
    end;
}

page 96020 "PVC P8 ST C"
{
    PageType = Card;
    UsageCategory = None;
    ApplicationArea = All;
    Caption = 'Cap';
    SourceTable = "PVC Row";
    SourceTableTemporary = true;

    layout { area(Content) { field(IdCtl; Rec.Id) { ApplicationArea = All; } } }

    trigger OnOpenPage()
    var
        Log: Codeunit "PVC Log";
        i: Integer;
    begin
        Log.Add(StrSubstNo('open id=%1 n=%2 f=%3', Rec.Id, Rec.Count(), Rec.GetFilters()));
        if Rec.IsEmpty() then
            for i := 1 to 3 do begin
                Rec.Id := i;
                Rec.Insert();
            end;
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        Log: Codeunit "PVC Log";
    begin
        exit(Log.MayClose());
    end;
}

page 96021 "PVC P8 ST L"
{
    PageType = List;
    UsageCategory = None;
    ApplicationArea = All;
    Caption = 'Cap';
    SourceTable = "PVC Row";
    SourceTableTemporary = true;

    layout { area(Content) { repeater(R) { field(IdCtl; Rec.Id) { ApplicationArea = All; } } } }

    trigger OnOpenPage()
    var
        Log: Codeunit "PVC Log";
        i: Integer;
    begin
        Log.Add(StrSubstNo('open id=%1 n=%2 f=%3', Rec.Id, Rec.Count(), Rec.GetFilters()));
        if Rec.IsEmpty() then
            for i := 1 to 3 do begin
                Rec.Id := i;
                Rec.Insert();
            end;
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        Log: Codeunit "PVC Log";
    begin
        exit(Log.MayClose());
    end;
}

page 96022 "PVC P8 TT C"
{
    PageType = Card;
    UsageCategory = None;
    ApplicationArea = All;
    Caption = 'Cap';
    SourceTable = "PVC TRow";

    layout { area(Content) { field(IdCtl; Rec.Id) { ApplicationArea = All; } } }

    trigger OnOpenPage()
    var
        Log: Codeunit "PVC Log";
        i: Integer;
    begin
        Log.Add(StrSubstNo('open id=%1 n=%2 f=%3', Rec.Id, Rec.Count(), Rec.GetFilters()));
        if Rec.IsEmpty() then
            for i := 1 to 3 do begin
                Rec.Id := i;
                Rec.Insert();
            end;
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        Log: Codeunit "PVC Log";
    begin
        exit(Log.MayClose());
    end;
}

page 96023 "PVC P8 TT L"
{
    PageType = List;
    UsageCategory = None;
    ApplicationArea = All;
    Caption = 'Cap';
    SourceTable = "PVC TRow";

    layout { area(Content) { repeater(R) { field(IdCtl; Rec.Id) { ApplicationArea = All; } } } }

    trigger OnOpenPage()
    var
        Log: Codeunit "PVC Log";
        i: Integer;
    begin
        Log.Add(StrSubstNo('open id=%1 n=%2 f=%3', Rec.Id, Rec.Count(), Rec.GetFilters()));
        if Rec.IsEmpty() then
            for i := 1 to 3 do begin
                Rec.Id := i;
                Rec.Insert();
            end;
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        Log: Codeunit "PVC Log";
    begin
        exit(Log.MayClose());
    end;
}

codeunit 96025 "PVC P8"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Log: Codeunit "PVC Log";
        Assert: Codeunit Assert;

    local procedure Seed(Refuse: Boolean; Rows: Integer)
    var
        Row: Record "PVC Row";
        i: Integer;
    begin
        Row.DeleteAll();
        for i := 1 to Rows do begin
            Row.Id := i;
            Row.Txt := Format(10 - i);
            Row.Insert();
        end;
        Log.Start(Refuse);
        ClearLastError();
    end;

    local procedure Did(Ok: Boolean)
    begin
        Log.Add(StrSubstNo('%1/%2', Ok, GetLastErrorCode()));
        ClearLastError();
    end;

    [Test]
    [HandlerFunctions('MSC,RSC')]
    procedure P8_S_C_none()
    var
        P: Page "PVC P8 S C";
        Row: Record "PVC Row";
    begin
        Seed(false, 3);
        Did(TryModal(P));
        Did(TryModal(P));
        Did(TryRun(P));
        Assert.AreEqual('open id=0 n=3 f=;shows 1;to 2;Yes/;open id=2 n=3 f=;shows 2;to 2;Yes/;open id=2 n=3 f=;shows 2;Yes/;', Log.Get(), 'P8_S_C_none');
    end;

    [Test]
    [HandlerFunctions('MSC,RSC')]
    procedure P8_S_C_rec()
    var
        P: Page "PVC P8 S C";
        Row: Record "PVC Row";
    begin
        Seed(false, 3);
        Row.Id := 1;
        P.SetRecord(Row);
        Did(TryModal(P));
        Did(TryModal(P));
        Did(TryRun(P));
        Assert.AreEqual('open id=1 n=3 f=;shows 1;to 2;Yes/;open id=2 n=3 f=;shows 2;to 2;Yes/;open id=2 n=3 f=;shows 2;Yes/;', Log.Get(), 'P8_S_C_rec');
    end;

    [Test]
    [HandlerFunctions('MSC,RSC')]
    procedure P8_S_C_view()
    var
        P: Page "PVC P8 S C";
        Row: Record "PVC Row";
    begin
        Seed(false, 3);
        Row.SetRange(Id, 1, 2);
        P.SetTableView(Row);
        Did(TryModal(P));
        Did(TryModal(P));
        Did(TryRun(P));
        Assert.AreEqual('open id=0 n=2 f=Id: 1..2;shows 1;to 2;Yes/;open id=2 n=2 f=Id: 1..2;shows 2;to 2;Yes/;open id=2 n=2 f=Id: 1..2;shows 2;Yes/;', Log.Get(), 'P8_S_C_view');
    end;

    [Test]
    [HandlerFunctions('MSL,RSL')]
    procedure P8_S_L_none()
    var
        P: Page "PVC P8 S L";
        Row: Record "PVC Row";
    begin
        Seed(false, 3);
        Did(TryModal(P));
        Did(TryModal(P));
        Did(TryRun(P));
        Assert.AreEqual('open id=0 n=3 f=;shows 1;to 2;Yes/;open id=2 n=3 f=;shows 2;to 2;Yes/;open id=2 n=3 f=;shows 2;Yes/;', Log.Get(), 'P8_S_L_none');
    end;

    [Test]
    [HandlerFunctions('MSL,RSL')]
    procedure P8_S_L_rec()
    var
        P: Page "PVC P8 S L";
        Row: Record "PVC Row";
    begin
        Seed(false, 3);
        Row.Id := 1;
        P.SetRecord(Row);
        Did(TryModal(P));
        Did(TryModal(P));
        Did(TryRun(P));
        Assert.AreEqual('open id=1 n=3 f=;shows 1;to 2;Yes/;open id=2 n=3 f=;shows 2;to 2;Yes/;open id=2 n=3 f=;shows 2;Yes/;', Log.Get(), 'P8_S_L_rec');
    end;

    [Test]
    [HandlerFunctions('MSL,RSL')]
    procedure P8_S_L_view()
    var
        P: Page "PVC P8 S L";
        Row: Record "PVC Row";
    begin
        Seed(false, 3);
        Row.SetRange(Id, 1, 2);
        P.SetTableView(Row);
        Did(TryModal(P));
        Did(TryModal(P));
        Did(TryRun(P));
        Assert.AreEqual('open id=0 n=2 f=Id: 1..2;shows 1;to 2;Yes/;open id=2 n=2 f=Id: 1..2;shows 2;to 2;Yes/;open id=2 n=2 f=Id: 1..2;shows 2;Yes/;', Log.Get(), 'P8_S_L_view');
    end;

    [Test]
    [HandlerFunctions('MSTC,RSTC')]
    procedure P8_ST_C_none()
    var
        P: Page "PVC P8 ST C";
        Row: Record "PVC Row";
    begin
        Seed(false, 3);
        Did(TryModal(P));
        Did(TryModal(P));
        Did(TryRun(P));
        Assert.AreEqual('open id=0 n=0 f=;shows 3;to 2;Yes/;open id=2 n=3 f=;shows 2;to 2;Yes/;open id=2 n=3 f=;shows 2;Yes/;', Log.Get(), 'P8_ST_C_none');
    end;

    [Test]
    [HandlerFunctions('MSTC,RSTC')]
    procedure P8_ST_C_rec()
    var
        P: Page "PVC P8 ST C";
        Row: Record "PVC Row";
    begin
        Seed(false, 3);
        Row.Id := 1;
        P.SetRecord(Row);
        Did(TryModal(P));
        Did(TryModal(P));
        Did(TryRun(P));
        Assert.AreEqual('open id=1 n=0 f=;shows 1;to 2;Yes/;open id=2 n=3 f=;shows 2;to 2;Yes/;open id=2 n=3 f=;shows 2;Yes/;', Log.Get(), 'P8_ST_C_rec');
    end;

    [Test]
    [HandlerFunctions('MSTC,RSTC')]
    procedure P8_ST_C_view()
    var
        P: Page "PVC P8 ST C";
        Row: Record "PVC Row";
    begin
        Seed(false, 3);
        Row.SetRange(Id, 1, 2);
        P.SetTableView(Row);
        Did(TryModal(P));
        Did(TryModal(P));
        Did(TryRun(P));
        Assert.AreEqual('open id=0 n=0 f=Id: 1..2;shows 2;to 2;Yes/;open id=2 n=2 f=Id: 1..2;shows 2;to 2;Yes/;open id=2 n=2 f=Id: 1..2;shows 2;Yes/;', Log.Get(), 'P8_ST_C_view');
    end;

    [Test]
    [HandlerFunctions('MSTL,RSTL')]
    procedure P8_ST_L_none()
    var
        P: Page "PVC P8 ST L";
        Row: Record "PVC Row";
    begin
        Seed(false, 3);
        Did(TryModal(P));
        Did(TryModal(P));
        Did(TryRun(P));
        Assert.AreEqual('open id=0 n=0 f=;shows 3;to 2;Yes/;open id=2 n=3 f=;shows 2;to 2;Yes/;open id=2 n=3 f=;shows 2;Yes/;', Log.Get(), 'P8_ST_L_none');
    end;

    [Test]
    [HandlerFunctions('MSTL,RSTL')]
    procedure P8_ST_L_rec()
    var
        P: Page "PVC P8 ST L";
        Row: Record "PVC Row";
    begin
        Seed(false, 3);
        Row.Id := 1;
        P.SetRecord(Row);
        Did(TryModal(P));
        Did(TryModal(P));
        Did(TryRun(P));
        Assert.AreEqual('open id=1 n=0 f=;shows 3;to 2;Yes/;open id=2 n=3 f=;shows 2;to 2;Yes/;open id=2 n=3 f=;shows 2;Yes/;', Log.Get(), 'P8_ST_L_rec');
    end;

    [Test]
    [HandlerFunctions('MSTL,RSTL')]
    procedure P8_ST_L_view()
    var
        P: Page "PVC P8 ST L";
        Row: Record "PVC Row";
    begin
        Seed(false, 3);
        Row.SetRange(Id, 1, 2);
        P.SetTableView(Row);
        Did(TryModal(P));
        Did(TryModal(P));
        Did(TryRun(P));
        Assert.AreEqual('open id=0 n=0 f=Id: 1..2;shows 2;to 2;Yes/;open id=2 n=2 f=Id: 1..2;shows 2;to 2;Yes/;open id=2 n=2 f=Id: 1..2;shows 2;Yes/;', Log.Get(), 'P8_ST_L_view');
    end;

    [Test]
    [HandlerFunctions('MTTC,RTTC')]
    procedure P8_TT_C_none()
    var
        P: Page "PVC P8 TT C";
        Row: Record "PVC TRow";
    begin
        Seed(false, 3);
        Did(TryModal(P));
        Did(TryModal(P));
        Did(TryRun(P));
        Assert.AreEqual('open id=0 n=0 f=;shows 3;to 2;Yes/;open id=2 n=3 f=;shows 2;to 2;Yes/;open id=2 n=3 f=;shows 2;Yes/;', Log.Get(), 'P8_TT_C_none');
    end;

    [Test]
    [HandlerFunctions('MTTC,RTTC')]
    procedure P8_TT_C_rec()
    var
        P: Page "PVC P8 TT C";
        Row: Record "PVC TRow";
    begin
        Seed(false, 3);
        Row.Id := 1;
        P.SetRecord(Row);
        Did(TryModal(P));
        Did(TryModal(P));
        Did(TryRun(P));
        Assert.AreEqual('open id=1 n=0 f=;shows 1;to 2;Yes/;open id=2 n=3 f=;shows 2;to 2;Yes/;open id=2 n=3 f=;shows 2;Yes/;', Log.Get(), 'P8_TT_C_rec');
    end;

    [Test]
    [HandlerFunctions('MTTC,RTTC')]
    procedure P8_TT_C_view()
    var
        P: Page "PVC P8 TT C";
        Row: Record "PVC TRow";
    begin
        Seed(false, 3);
        Row.SetRange(Id, 1, 2);
        P.SetTableView(Row);
        Did(TryModal(P));
        Did(TryModal(P));
        Did(TryRun(P));
        Assert.AreEqual('open id=0 n=0 f=Id: 1..2;shows 2;to 2;Yes/;open id=2 n=2 f=Id: 1..2;shows 2;to 2;Yes/;open id=2 n=2 f=Id: 1..2;shows 2;Yes/;', Log.Get(), 'P8_TT_C_view');
    end;

    [Test]
    [HandlerFunctions('MTTL,RTTL')]
    procedure P8_TT_L_none()
    var
        P: Page "PVC P8 TT L";
        Row: Record "PVC TRow";
    begin
        Seed(false, 3);
        Did(TryModal(P));
        Did(TryModal(P));
        Did(TryRun(P));
        Assert.AreEqual('open id=0 n=0 f=;shows 3;to 2;Yes/;open id=2 n=3 f=;shows 2;to 2;Yes/;open id=2 n=3 f=;shows 2;Yes/;', Log.Get(), 'P8_TT_L_none');
    end;

    [Test]
    [HandlerFunctions('MTTL,RTTL')]
    procedure P8_TT_L_rec()
    var
        P: Page "PVC P8 TT L";
        Row: Record "PVC TRow";
    begin
        Seed(false, 3);
        Row.Id := 1;
        P.SetRecord(Row);
        Did(TryModal(P));
        Did(TryModal(P));
        Did(TryRun(P));
        Assert.AreEqual('open id=1 n=0 f=;shows 3;to 2;Yes/;open id=2 n=3 f=;shows 2;to 2;Yes/;open id=2 n=3 f=;shows 2;Yes/;', Log.Get(), 'P8_TT_L_rec');
    end;

    [Test]
    [HandlerFunctions('MTTL,RTTL')]
    procedure P8_TT_L_view()
    var
        P: Page "PVC P8 TT L";
        Row: Record "PVC TRow";
    begin
        Seed(false, 3);
        Row.SetRange(Id, 1, 2);
        P.SetTableView(Row);
        Did(TryModal(P));
        Did(TryModal(P));
        Did(TryRun(P));
        Assert.AreEqual('open id=0 n=0 f=Id: 1..2;shows 2;to 2;Yes/;open id=2 n=2 f=Id: 1..2;shows 2;to 2;Yes/;open id=2 n=2 f=Id: 1..2;shows 2;Yes/;', Log.Get(), 'P8_TT_L_view');
    end;

    [TryFunction]
    local procedure TryRun(var P: Page "PVC P8 S C")
    begin
        P.Run();
    end;

    [TryFunction]
    local procedure TryModal(var P: Page "PVC P8 S C")
    begin
        P.RunModal();
    end;

    [ModalPageHandler]
    procedure MSC(var P: TestPage "PVC P8 S C")
    begin
        Log.Add('shows ' + P.IdCtl.Value());
        P.GoToKey(2);
        Log.Add('to ' + P.IdCtl.Value());
    end;

    [PageHandler]
    procedure RSC(var P: TestPage "PVC P8 S C")
    begin
        Log.Add('shows ' + P.IdCtl.Value());
    end;

    [TryFunction]
    local procedure TryRun(var P: Page "PVC P8 S L")
    begin
        P.Run();
    end;

    [TryFunction]
    local procedure TryModal(var P: Page "PVC P8 S L")
    begin
        P.RunModal();
    end;

    [ModalPageHandler]
    procedure MSL(var P: TestPage "PVC P8 S L")
    begin
        Log.Add('shows ' + P.IdCtl.Value());
        P.GoToKey(2);
        Log.Add('to ' + P.IdCtl.Value());
    end;

    [PageHandler]
    procedure RSL(var P: TestPage "PVC P8 S L")
    begin
        Log.Add('shows ' + P.IdCtl.Value());
    end;

    [TryFunction]
    local procedure TryRun(var P: Page "PVC P8 ST C")
    begin
        P.Run();
    end;

    [TryFunction]
    local procedure TryModal(var P: Page "PVC P8 ST C")
    begin
        P.RunModal();
    end;

    [ModalPageHandler]
    procedure MSTC(var P: TestPage "PVC P8 ST C")
    begin
        Log.Add('shows ' + P.IdCtl.Value());
        P.GoToKey(2);
        Log.Add('to ' + P.IdCtl.Value());
    end;

    [PageHandler]
    procedure RSTC(var P: TestPage "PVC P8 ST C")
    begin
        Log.Add('shows ' + P.IdCtl.Value());
    end;

    [TryFunction]
    local procedure TryRun(var P: Page "PVC P8 ST L")
    begin
        P.Run();
    end;

    [TryFunction]
    local procedure TryModal(var P: Page "PVC P8 ST L")
    begin
        P.RunModal();
    end;

    [ModalPageHandler]
    procedure MSTL(var P: TestPage "PVC P8 ST L")
    begin
        Log.Add('shows ' + P.IdCtl.Value());
        P.GoToKey(2);
        Log.Add('to ' + P.IdCtl.Value());
    end;

    [PageHandler]
    procedure RSTL(var P: TestPage "PVC P8 ST L")
    begin
        Log.Add('shows ' + P.IdCtl.Value());
    end;

    [TryFunction]
    local procedure TryRun(var P: Page "PVC P8 TT C")
    begin
        P.Run();
    end;

    [TryFunction]
    local procedure TryModal(var P: Page "PVC P8 TT C")
    begin
        P.RunModal();
    end;

    [ModalPageHandler]
    procedure MTTC(var P: TestPage "PVC P8 TT C")
    begin
        Log.Add('shows ' + P.IdCtl.Value());
        P.GoToKey(2);
        Log.Add('to ' + P.IdCtl.Value());
    end;

    [PageHandler]
    procedure RTTC(var P: TestPage "PVC P8 TT C")
    begin
        Log.Add('shows ' + P.IdCtl.Value());
    end;

    [TryFunction]
    local procedure TryRun(var P: Page "PVC P8 TT L")
    begin
        P.Run();
    end;

    [TryFunction]
    local procedure TryModal(var P: Page "PVC P8 TT L")
    begin
        P.RunModal();
    end;

    [ModalPageHandler]
    procedure MTTL(var P: TestPage "PVC P8 TT L")
    begin
        Log.Add('shows ' + P.IdCtl.Value());
        P.GoToKey(2);
        Log.Add('to ' + P.IdCtl.Value());
    end;

    [PageHandler]
    procedure RTTL(var P: TestPage "PVC P8 TT L")
    begin
        Log.Add('shows ' + P.IdCtl.Value());
    end;
}

page 96024 "PVC P9 C"
{
    PageType = Card;
    UsageCategory = None;
    ApplicationArea = All;
    Caption = 'Cap';
    SourceTable = "PVC Row";

    layout { area(Content) { field(IdCtl; Rec.Id) { ApplicationArea = All; } } }

    var
        G: Integer;

    trigger OnInit()
    var
        Log: Codeunit "PVC Log";
    begin
        Log.Add('I');
    end;

    trigger OnOpenPage()
    begin
        G := 7;
    end;

    procedure ReadG(): Integer
    begin
        exit(G);
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        Log: Codeunit "PVC Log";
    begin
        exit(Log.MayClose());
    end;
}

page 96025 "PVC P9 L"
{
    PageType = List;
    UsageCategory = None;
    ApplicationArea = All;
    Caption = 'Cap';
    SourceTable = "PVC Row";

    layout { area(Content) { repeater(R) { field(IdCtl; Rec.Id) { ApplicationArea = All; } } } }

    var
        G: Integer;

    trigger OnInit()
    var
        Log: Codeunit "PVC Log";
    begin
        Log.Add('I');
    end;

    trigger OnOpenPage()
    begin
        G := 7;
    end;

    procedure ReadG(): Integer
    begin
        exit(G);
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        Log: Codeunit "PVC Log";
    begin
        exit(Log.MayClose());
    end;
}

codeunit 96026 "PVC P9"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Log: Codeunit "PVC Log";
        Assert: Codeunit Assert;

    local procedure Seed(Refuse: Boolean; Rows: Integer)
    var
        Row: Record "PVC Row";
        i: Integer;
    begin
        Row.DeleteAll();
        for i := 1 to Rows do begin
            Row.Id := i;
            Row.Txt := Format(10 - i);
            Row.Insert();
        end;
        Log.Start(Refuse);
        ClearLastError();
    end;

    local procedure Did(Ok: Boolean)
    begin
        Log.Add(StrSubstNo('%1/%2', Ok, GetLastErrorCode()));
        ClearLastError();
    end;

    [Test]
    procedure P9_C_closed_r()
    var
        P: Page "PVC P9 C";
        TP: TestPage "PVC P9 C";
    begin
        Seed(true, 1);
        TP.Trap();
        Did(TryRun(P));
        Did(TryClose(TP));
        Log.Add(StrSubstNo('g=%1', P.ReadG()));
        Assert.AreEqual('I;Yes/;Yes/FormCloseNotAllowed;I;g=0;', Log.Get(), 'P9_C_closed_r');
    end;

    [Test]
    procedure P9_C_open_r()
    var
        P: Page "PVC P9 C";
        TP: TestPage "PVC P9 C";
    begin
        Seed(true, 1);
        TP.Trap();
        Did(TryRun(P));
        Log.Add(StrSubstNo('g=%1', P.ReadG()));
        Did(TryClose(TP));
        Log.Add(StrSubstNo('g=%1', P.ReadG()));
        Assert.AreEqual('I;Yes/;I;g=0;Yes/FormCloseNotAllowed;g=0;', Log.Get(), 'P9_C_open_r');
    end;

    [Test]
    procedure P9_C_closed_a()
    var
        P: Page "PVC P9 C";
        TP: TestPage "PVC P9 C";
    begin
        Seed(false, 1);
        TP.Trap();
        Did(TryRun(P));
        Did(TryClose(TP));
        Log.Add(StrSubstNo('g=%1', P.ReadG()));
        Assert.AreEqual('I;Yes/;Yes/;I;g=0;', Log.Get(), 'P9_C_closed_a');
    end;

    [Test]
    procedure P9_C_open_a()
    var
        P: Page "PVC P9 C";
        TP: TestPage "PVC P9 C";
    begin
        Seed(false, 1);
        TP.Trap();
        Did(TryRun(P));
        Log.Add(StrSubstNo('g=%1', P.ReadG()));
        Did(TryClose(TP));
        Log.Add(StrSubstNo('g=%1', P.ReadG()));
        Assert.AreEqual('I;Yes/;I;g=0;Yes/;g=0;', Log.Get(), 'P9_C_open_a');
    end;

    [Test]
    procedure P9_L_closed_r()
    var
        P: Page "PVC P9 L";
        TP: TestPage "PVC P9 L";
    begin
        Seed(true, 1);
        TP.Trap();
        Did(TryRun(P));
        Did(TryClose(TP));
        Log.Add(StrSubstNo('g=%1', P.ReadG()));
        Assert.AreEqual('I;Yes/;Yes/FormCloseNotAllowed;I;g=0;', Log.Get(), 'P9_L_closed_r');
    end;

    [Test]
    procedure P9_L_open_r()
    var
        P: Page "PVC P9 L";
        TP: TestPage "PVC P9 L";
    begin
        Seed(true, 1);
        TP.Trap();
        Did(TryRun(P));
        Log.Add(StrSubstNo('g=%1', P.ReadG()));
        Did(TryClose(TP));
        Log.Add(StrSubstNo('g=%1', P.ReadG()));
        Assert.AreEqual('I;Yes/;I;g=0;Yes/FormCloseNotAllowed;g=0;', Log.Get(), 'P9_L_open_r');
    end;

    [Test]
    procedure P9_L_closed_a()
    var
        P: Page "PVC P9 L";
        TP: TestPage "PVC P9 L";
    begin
        Seed(false, 1);
        TP.Trap();
        Did(TryRun(P));
        Did(TryClose(TP));
        Log.Add(StrSubstNo('g=%1', P.ReadG()));
        Assert.AreEqual('I;Yes/;Yes/;I;g=0;', Log.Get(), 'P9_L_closed_a');
    end;

    [Test]
    procedure P9_L_open_a()
    var
        P: Page "PVC P9 L";
        TP: TestPage "PVC P9 L";
    begin
        Seed(false, 1);
        TP.Trap();
        Did(TryRun(P));
        Log.Add(StrSubstNo('g=%1', P.ReadG()));
        Did(TryClose(TP));
        Log.Add(StrSubstNo('g=%1', P.ReadG()));
        Assert.AreEqual('I;Yes/;I;g=0;Yes/;g=0;', Log.Get(), 'P9_L_open_a');
    end;

    [TryFunction]
    local procedure TryRun(var P: Page "PVC P9 C")
    begin
        P.Run();
    end;

    [TryFunction]
    local procedure TryClose(var TP: TestPage "PVC P9 C")
    begin
        TP.Close();
    end;

    [TryFunction]
    local procedure TryRun(var P: Page "PVC P9 L")
    begin
        P.Run();
    end;

    [TryFunction]
    local procedure TryClose(var TP: TestPage "PVC P9 L")
    begin
        TP.Close();
    end;
}
