// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/page/page-run--method
// Scope: in-scope
// Fixtures used: Assert
//
// Probe: values measured on BC 28.5 with a standalone app. A generated matrix: one test per cell, each asserting the whole
// log of the cell.
// Topic: the same binding after a nested run, two runs of one variable and a TestPage, and the row of a Card or List over a temporary source.
// BC versions: 27, 28, 29
// local object: the pages, their triggers, the log and the subscribers are the thing under test (standing rule 2).
// singleinstance-shared-on-purpose: every test resets the fields of the log before it uses them.

table 96005 "PVJ Row"
{
    DataClassification = SystemMetadata;
    fields { field(1; Id; Integer) { } }
    keys { key(PK; Id) { Clustered = true; } }
}

codeunit 96032 "PVJ Log"
{
    SingleInstance = true;

    var
        T: Text;
        Refuse: Boolean;
        Cell: Integer;

    procedure Start(NewCell: Integer; NewRefuse: Boolean)
    begin
        T := '';
        Cell := NewCell;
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

    procedure CurrCell(): Integer
    begin
        exit(Cell);
    end;
}

codeunit 96033 "PVJ Pub"
{
    procedure Raise(Where: Text)
    var
        Log: Codeunit "PVJ Log";
    begin
        Log.Add(Where);
        OnAsk();
    end;

    [IntegrationEvent(false, false)]
    local procedure OnAsk()
    begin
    end;
}

codeunit 96034 "PVJ Sub"
{
    EventSubscriberInstance = Manual;

    var
        Cell: Integer;

    procedure SetCell(NewCell: Integer)
    begin
        Cell := NewCell;
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"PVJ Pub", 'OnAsk', '', false, false)]
    local procedure Ran()
    var
        Log: Codeunit "PVJ Log";
    begin
        if Cell = Log.CurrCell() then
            Log.Add('SUB');
    end;
}

page 96030 "PVJ C"
{
    PageType = Card;
    UsageCategory = None;
    ApplicationArea = All;
    SourceTable = "PVJ Row";

    layout { area(Content) { field(IdCtl; Rec.Id) { ApplicationArea = All; } } }

    var
        Held: Codeunit "PVJ Sub";

    trigger OnOpenPage()
    var
        Log: Codeunit "PVJ Log";
    begin
        Held.SetCell(Log.CurrCell());
        BindSubscription(Held);
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        Log: Codeunit "PVJ Log";
    begin
        Log.Add('Q');
        exit(Log.MayClose());
    end;
}

page 96031 "PVJ L"
{
    PageType = List;
    UsageCategory = None;
    ApplicationArea = All;
    SourceTable = "PVJ Row";

    layout { area(Content) { repeater(R) { field(IdCtl; Rec.Id) { ApplicationArea = All; } } } }

    var
        Held: Codeunit "PVJ Sub";

    trigger OnOpenPage()
    var
        Log: Codeunit "PVJ Log";
    begin
        Held.SetCell(Log.CurrCell());
        BindSubscription(Held);
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        Log: Codeunit "PVJ Log";
    begin
        Log.Add('Q');
        exit(Log.MayClose());
    end;
}

page 96032 "PVJ D"
{
    PageType = StandardDialog;
    UsageCategory = None;
    ApplicationArea = All;
    SourceTable = "PVJ Row";

    layout { area(Content) { field(IdCtl; Rec.Id) { ApplicationArea = All; } } }

    var
        Held: Codeunit "PVJ Sub";

    trigger OnOpenPage()
    var
        Log: Codeunit "PVJ Log";
    begin
        Held.SetCell(Log.CurrCell());
        BindSubscription(Held);
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        Log: Codeunit "PVJ Log";
    begin
        Log.Add('Q');
        exit(Log.MayClose());
    end;
}

page 96033 "PVJ F"
{
    PageType = ConfirmationDialog;
    UsageCategory = None;
    ApplicationArea = All;
    SourceTable = "PVJ Row";

    layout { area(Content) { field(IdCtl; Rec.Id) { ApplicationArea = All; } } }

    var
        Held: Codeunit "PVJ Sub";

    trigger OnOpenPage()
    var
        Log: Codeunit "PVJ Log";
    begin
        Held.SetCell(Log.CurrCell());
        BindSubscription(Held);
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        Log: Codeunit "PVJ Log";
    begin
        Log.Add('Q');
        exit(Log.MayClose());
    end;
}

codeunit 96035 "PVJ P7"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Log: Codeunit "PVJ Log";
        Assert: Codeunit Assert;

    local procedure Start(Cell: Integer; Refuse: Boolean)
    var
        Row: Record "PVJ Row";
    begin
        Row.DeleteAll();
        Row.Id := 1;
        Row.Insert();
        Log.Start(Cell, Refuse);
        ClearLastError();
    end;

    local procedure Did(Ok: Boolean)
    begin
        Log.Add(StrSubstNo('%1/%2', Ok, GetLastErrorCode()));
        ClearLastError();
    end;

    [Test]
    [HandlerFunctions('HCmtest')]
    procedure P7_C_m_static_test_r()
    var
        Pub: Codeunit "PVJ Pub";
    begin
        Start(1, true);
        Pub.Raise('before');
        Did(TryStaticCm());
        Pub.Raise('after');
        Assert.AreEqual('before;in;SUB;Q;closed;SUB;No/TestCodeUnit;after;SUB;', Log.Get(), 'P7_C_m_static_test_r');
    end;

    [Test]
    procedure P7_C_m_static_test_r_next()
    var
        Pub: Codeunit "PVJ Pub";
    begin
        Log.Start(1, false);
        Pub.Raise('next');
        Assert.AreEqual('next;SUB;', Log.Get(), 'P7_C_m_static_test_r_next');
    end;

    [Test]
    [HandlerFunctions('HCmplat')]
    procedure P7_C_m_static_plat_r()
    var
        Pub: Codeunit "PVJ Pub";
    begin
        Start(2, true);
        Pub.Raise('before');
        Did(TryStaticCm());
        Pub.Raise('after');
        Assert.AreEqual('before;in;SUB;Q;Yes/FormCloseNotAllowed;after;SUB;', Log.Get(), 'P7_C_m_static_plat_r');
    end;

    [Test]
    procedure P7_C_m_static_plat_r_next()
    var
        Pub: Codeunit "PVJ Pub";
    begin
        Log.Start(2, false);
        Pub.Raise('next');
        Assert.AreEqual('next;SUB;', Log.Get(), 'P7_C_m_static_plat_r_next');
    end;

    [Test]
    [HandlerFunctions('HCmtest')]
    procedure P7_C_m_var_test_r()
    var
        P: Page "PVJ C";
        Pub: Codeunit "PVJ Pub";
    begin
        Start(3, true);
        Pub.Raise('before');
        Did(TryVarCm(P));
        Pub.Raise('after');
        Clear(P);
        Pub.Raise('cleared');
        Assert.AreEqual('before;in;SUB;Q;closed;SUB;No/TestCodeUnit;after;SUB;cleared;SUB;', Log.Get(), 'P7_C_m_var_test_r');
    end;

    [Test]
    procedure P7_C_m_var_test_r_next()
    var
        Pub: Codeunit "PVJ Pub";
    begin
        Log.Start(3, false);
        Pub.Raise('next');
        Assert.AreEqual('next;SUB;', Log.Get(), 'P7_C_m_var_test_r_next');
    end;

    [Test]
    [HandlerFunctions('HCmplat')]
    procedure P7_C_m_var_plat_r()
    var
        P: Page "PVJ C";
        Pub: Codeunit "PVJ Pub";
    begin
        Start(4, true);
        Pub.Raise('before');
        Did(TryVarCm(P));
        Pub.Raise('after');
        Clear(P);
        Pub.Raise('cleared');
        Assert.AreEqual('before;in;SUB;Q;Yes/FormCloseNotAllowed;after;SUB;Q;cleared;SUB;', Log.Get(), 'P7_C_m_var_plat_r');
    end;

    [Test]
    procedure P7_C_m_var_plat_r_next()
    var
        Pub: Codeunit "PVJ Pub";
    begin
        Log.Start(4, false);
        Pub.Raise('next');
        Assert.AreEqual('next;SUB;', Log.Get(), 'P7_C_m_var_plat_r_next');
    end;

    [Test]
    [HandlerFunctions('HCrtest')]
    procedure P7_C_r_static_test_r()
    var
        Pub: Codeunit "PVJ Pub";
    begin
        Start(5, true);
        Pub.Raise('before');
        Did(TryStaticCr());
        Pub.Raise('after');
        Assert.AreEqual('before;in;SUB;Q;closed;SUB;Yes/FormCloseNotAllowed;after;SUB;', Log.Get(), 'P7_C_r_static_test_r');
    end;

    [Test]
    procedure P7_C_r_static_test_r_next()
    var
        Pub: Codeunit "PVJ Pub";
    begin
        Log.Start(5, false);
        Pub.Raise('next');
        Assert.AreEqual('next;SUB;', Log.Get(), 'P7_C_r_static_test_r_next');
    end;

    [Test]
    [HandlerFunctions('HCrplat')]
    procedure P7_C_r_static_plat_r()
    var
        Pub: Codeunit "PVJ Pub";
    begin
        Start(6, true);
        Pub.Raise('before');
        Did(TryStaticCr());
        Pub.Raise('after');
        Assert.AreEqual('before;in;SUB;Q;Yes/FormCloseNotAllowed;after;SUB;', Log.Get(), 'P7_C_r_static_plat_r');
    end;

    [Test]
    procedure P7_C_r_static_plat_r_next()
    var
        Pub: Codeunit "PVJ Pub";
    begin
        Log.Start(6, false);
        Pub.Raise('next');
        Assert.AreEqual('next;SUB;', Log.Get(), 'P7_C_r_static_plat_r_next');
    end;

    [Test]
    [HandlerFunctions('HCrtest')]
    procedure P7_C_r_var_test_r()
    var
        P: Page "PVJ C";
        Pub: Codeunit "PVJ Pub";
    begin
        Start(7, true);
        Pub.Raise('before');
        Did(TryVarCr(P));
        Pub.Raise('after');
        Clear(P);
        Pub.Raise('cleared');
        Assert.AreEqual('before;in;SUB;Q;closed;SUB;Yes/FormCloseNotAllowed;after;SUB;cleared;SUB;', Log.Get(), 'P7_C_r_var_test_r');
    end;

    [Test]
    procedure P7_C_r_var_test_r_next()
    var
        Pub: Codeunit "PVJ Pub";
    begin
        Log.Start(7, false);
        Pub.Raise('next');
        Assert.AreEqual('next;SUB;', Log.Get(), 'P7_C_r_var_test_r_next');
    end;

    [Test]
    [HandlerFunctions('HCrplat')]
    procedure P7_C_r_var_plat_r()
    var
        P: Page "PVJ C";
        Pub: Codeunit "PVJ Pub";
    begin
        Start(8, true);
        Pub.Raise('before');
        Did(TryVarCr(P));
        Pub.Raise('after');
        Clear(P);
        Pub.Raise('cleared');
        Assert.AreEqual('before;in;SUB;Q;Yes/FormCloseNotAllowed;after;SUB;cleared;SUB;', Log.Get(), 'P7_C_r_var_plat_r');
    end;

    [Test]
    procedure P7_C_r_var_plat_r_next()
    var
        Pub: Codeunit "PVJ Pub";
    begin
        Log.Start(8, false);
        Pub.Raise('next');
        Assert.AreEqual('next;SUB;', Log.Get(), 'P7_C_r_var_plat_r_next');
    end;

    [Test]
    [HandlerFunctions('HLmtest')]
    procedure P7_L_m_static_test_r()
    var
        Pub: Codeunit "PVJ Pub";
    begin
        Start(9, true);
        Pub.Raise('before');
        Did(TryStaticLm());
        Pub.Raise('after');
        Assert.AreEqual('before;in;SUB;Q;closed;SUB;No/TestCodeUnit;after;SUB;', Log.Get(), 'P7_L_m_static_test_r');
    end;

    [Test]
    procedure P7_L_m_static_test_r_next()
    var
        Pub: Codeunit "PVJ Pub";
    begin
        Log.Start(9, false);
        Pub.Raise('next');
        Assert.AreEqual('next;SUB;', Log.Get(), 'P7_L_m_static_test_r_next');
    end;

    [Test]
    [HandlerFunctions('HLmplat')]
    procedure P7_L_m_static_plat_r()
    var
        Pub: Codeunit "PVJ Pub";
    begin
        Start(10, true);
        Pub.Raise('before');
        Did(TryStaticLm());
        Pub.Raise('after');
        Assert.AreEqual('before;in;SUB;Q;Yes/FormCloseNotAllowed;after;SUB;', Log.Get(), 'P7_L_m_static_plat_r');
    end;

    [Test]
    procedure P7_L_m_static_plat_r_next()
    var
        Pub: Codeunit "PVJ Pub";
    begin
        Log.Start(10, false);
        Pub.Raise('next');
        Assert.AreEqual('next;SUB;', Log.Get(), 'P7_L_m_static_plat_r_next');
    end;

    [Test]
    [HandlerFunctions('HLmtest')]
    procedure P7_L_m_var_test_r()
    var
        P: Page "PVJ L";
        Pub: Codeunit "PVJ Pub";
    begin
        Start(11, true);
        Pub.Raise('before');
        Did(TryVarLm(P));
        Pub.Raise('after');
        Clear(P);
        Pub.Raise('cleared');
        Assert.AreEqual('before;in;SUB;Q;closed;SUB;No/TestCodeUnit;after;SUB;cleared;SUB;', Log.Get(), 'P7_L_m_var_test_r');
    end;

    [Test]
    procedure P7_L_m_var_test_r_next()
    var
        Pub: Codeunit "PVJ Pub";
    begin
        Log.Start(11, false);
        Pub.Raise('next');
        Assert.AreEqual('next;SUB;', Log.Get(), 'P7_L_m_var_test_r_next');
    end;

    [Test]
    [HandlerFunctions('HLmplat')]
    procedure P7_L_m_var_plat_r()
    var
        P: Page "PVJ L";
        Pub: Codeunit "PVJ Pub";
    begin
        Start(12, true);
        Pub.Raise('before');
        Did(TryVarLm(P));
        Pub.Raise('after');
        Clear(P);
        Pub.Raise('cleared');
        Assert.AreEqual('before;in;SUB;Q;Yes/FormCloseNotAllowed;after;SUB;Q;cleared;SUB;', Log.Get(), 'P7_L_m_var_plat_r');
    end;

    [Test]
    procedure P7_L_m_var_plat_r_next()
    var
        Pub: Codeunit "PVJ Pub";
    begin
        Log.Start(12, false);
        Pub.Raise('next');
        Assert.AreEqual('next;SUB;', Log.Get(), 'P7_L_m_var_plat_r_next');
    end;

    [Test]
    [HandlerFunctions('HLrtest')]
    procedure P7_L_r_static_test_r()
    var
        Pub: Codeunit "PVJ Pub";
    begin
        Start(13, true);
        Pub.Raise('before');
        Did(TryStaticLr());
        Pub.Raise('after');
        Assert.AreEqual('before;in;SUB;Q;closed;SUB;Yes/FormCloseNotAllowed;after;SUB;', Log.Get(), 'P7_L_r_static_test_r');
    end;

    [Test]
    procedure P7_L_r_static_test_r_next()
    var
        Pub: Codeunit "PVJ Pub";
    begin
        Log.Start(13, false);
        Pub.Raise('next');
        Assert.AreEqual('next;SUB;', Log.Get(), 'P7_L_r_static_test_r_next');
    end;

    [Test]
    [HandlerFunctions('HLrplat')]
    procedure P7_L_r_static_plat_r()
    var
        Pub: Codeunit "PVJ Pub";
    begin
        Start(14, true);
        Pub.Raise('before');
        Did(TryStaticLr());
        Pub.Raise('after');
        Assert.AreEqual('before;in;SUB;Q;Yes/FormCloseNotAllowed;after;SUB;', Log.Get(), 'P7_L_r_static_plat_r');
    end;

    [Test]
    procedure P7_L_r_static_plat_r_next()
    var
        Pub: Codeunit "PVJ Pub";
    begin
        Log.Start(14, false);
        Pub.Raise('next');
        Assert.AreEqual('next;SUB;', Log.Get(), 'P7_L_r_static_plat_r_next');
    end;

    [Test]
    [HandlerFunctions('HLrtest')]
    procedure P7_L_r_var_test_r()
    var
        P: Page "PVJ L";
        Pub: Codeunit "PVJ Pub";
    begin
        Start(15, true);
        Pub.Raise('before');
        Did(TryVarLr(P));
        Pub.Raise('after');
        Clear(P);
        Pub.Raise('cleared');
        Assert.AreEqual('before;in;SUB;Q;closed;SUB;Yes/FormCloseNotAllowed;after;SUB;cleared;SUB;', Log.Get(), 'P7_L_r_var_test_r');
    end;

    [Test]
    procedure P7_L_r_var_test_r_next()
    var
        Pub: Codeunit "PVJ Pub";
    begin
        Log.Start(15, false);
        Pub.Raise('next');
        Assert.AreEqual('next;SUB;', Log.Get(), 'P7_L_r_var_test_r_next');
    end;

    [Test]
    [HandlerFunctions('HLrplat')]
    procedure P7_L_r_var_plat_r()
    var
        P: Page "PVJ L";
        Pub: Codeunit "PVJ Pub";
    begin
        Start(16, true);
        Pub.Raise('before');
        Did(TryVarLr(P));
        Pub.Raise('after');
        Clear(P);
        Pub.Raise('cleared');
        Assert.AreEqual('before;in;SUB;Q;Yes/FormCloseNotAllowed;after;SUB;cleared;SUB;', Log.Get(), 'P7_L_r_var_plat_r');
    end;

    [Test]
    procedure P7_L_r_var_plat_r_next()
    var
        Pub: Codeunit "PVJ Pub";
    begin
        Log.Start(16, false);
        Pub.Raise('next');
        Assert.AreEqual('next;SUB;', Log.Get(), 'P7_L_r_var_plat_r_next');
    end;

    [ModalPageHandler]
    procedure HCmtest(var P: TestPage "PVJ C")
    var
        Pub: Codeunit "PVJ Pub";
    begin
        Pub.Raise('in');
        P.Close();
        Pub.Raise('closed');
    end;

    [ModalPageHandler]
    procedure HCmplat(var P: TestPage "PVJ C")
    var
        Pub: Codeunit "PVJ Pub";
    begin
        Pub.Raise('in');
    end;

    [PageHandler]
    procedure HCrtest(var P: TestPage "PVJ C")
    var
        Pub: Codeunit "PVJ Pub";
    begin
        Pub.Raise('in');
        P.Close();
        Pub.Raise('closed');
    end;

    [PageHandler]
    procedure HCrplat(var P: TestPage "PVJ C")
    var
        Pub: Codeunit "PVJ Pub";
    begin
        Pub.Raise('in');
    end;

    [TryFunction]
    local procedure TryStaticCm()
    begin
        Page.RunModal(Page::"PVJ C");
    end;

    [TryFunction]
    local procedure TryStaticCr()
    begin
        Page.Run(Page::"PVJ C");
    end;

    [TryFunction]
    local procedure TryVarCm(var P: Page "PVJ C")
    begin
        P.RunModal();
    end;

    [TryFunction]
    local procedure TryVarCr(var P: Page "PVJ C")
    begin
        P.Run();
    end;

    [ModalPageHandler]
    procedure HLmtest(var P: TestPage "PVJ L")
    var
        Pub: Codeunit "PVJ Pub";
    begin
        Pub.Raise('in');
        P.Close();
        Pub.Raise('closed');
    end;

    [ModalPageHandler]
    procedure HLmplat(var P: TestPage "PVJ L")
    var
        Pub: Codeunit "PVJ Pub";
    begin
        Pub.Raise('in');
    end;

    [PageHandler]
    procedure HLrtest(var P: TestPage "PVJ L")
    var
        Pub: Codeunit "PVJ Pub";
    begin
        Pub.Raise('in');
        P.Close();
        Pub.Raise('closed');
    end;

    [PageHandler]
    procedure HLrplat(var P: TestPage "PVJ L")
    var
        Pub: Codeunit "PVJ Pub";
    begin
        Pub.Raise('in');
    end;

    [TryFunction]
    local procedure TryStaticLm()
    begin
        Page.RunModal(Page::"PVJ L");
    end;

    [TryFunction]
    local procedure TryStaticLr()
    begin
        Page.Run(Page::"PVJ L");
    end;

    [TryFunction]
    local procedure TryVarLm(var P: Page "PVJ L")
    begin
        P.RunModal();
    end;

    [TryFunction]
    local procedure TryVarLr(var P: Page "PVJ L")
    begin
        P.Run();
    end;

    [ModalPageHandler]
    procedure HDmtest(var P: TestPage "PVJ D")
    var
        Pub: Codeunit "PVJ Pub";
    begin
        Pub.Raise('in');
        P.Close();
        Pub.Raise('closed');
    end;

    [ModalPageHandler]
    procedure HDmplat(var P: TestPage "PVJ D")
    var
        Pub: Codeunit "PVJ Pub";
    begin
        Pub.Raise('in');
    end;

    [PageHandler]
    procedure HDrtest(var P: TestPage "PVJ D")
    var
        Pub: Codeunit "PVJ Pub";
    begin
        Pub.Raise('in');
        P.Close();
        Pub.Raise('closed');
    end;

    [PageHandler]
    procedure HDrplat(var P: TestPage "PVJ D")
    var
        Pub: Codeunit "PVJ Pub";
    begin
        Pub.Raise('in');
    end;

    [TryFunction]
    local procedure TryStaticDm()
    begin
        Page.RunModal(Page::"PVJ D");
    end;

    [TryFunction]
    local procedure TryStaticDr()
    begin
        Page.Run(Page::"PVJ D");
    end;

    [TryFunction]
    local procedure TryVarDm(var P: Page "PVJ D")
    begin
        P.RunModal();
    end;

    [TryFunction]
    local procedure TryVarDr(var P: Page "PVJ D")
    begin
        P.Run();
    end;

    [ModalPageHandler]
    procedure HFmtest(var P: TestPage "PVJ F")
    var
        Pub: Codeunit "PVJ Pub";
    begin
        Pub.Raise('in');
        P.Close();
        Pub.Raise('closed');
    end;

    [ModalPageHandler]
    procedure HFmplat(var P: TestPage "PVJ F")
    var
        Pub: Codeunit "PVJ Pub";
    begin
        Pub.Raise('in');
    end;

    [PageHandler]
    procedure HFrtest(var P: TestPage "PVJ F")
    var
        Pub: Codeunit "PVJ Pub";
    begin
        Pub.Raise('in');
        P.Close();
        Pub.Raise('closed');
    end;

    [PageHandler]
    procedure HFrplat(var P: TestPage "PVJ F")
    var
        Pub: Codeunit "PVJ Pub";
    begin
        Pub.Raise('in');
    end;

    [TryFunction]
    local procedure TryStaticFm()
    begin
        Page.RunModal(Page::"PVJ F");
    end;

    [TryFunction]
    local procedure TryStaticFr()
    begin
        Page.Run(Page::"PVJ F");
    end;

    [TryFunction]
    local procedure TryVarFm(var P: Page "PVJ F")
    begin
        P.RunModal();
    end;

    [TryFunction]
    local procedure TryVarFr(var P: Page "PVJ F")
    begin
        P.Run();
    end;
}

page 96034 "PVJ N"
{
    PageType = Card;
    UsageCategory = None;
    ApplicationArea = All;
    SourceTable = "PVJ Row";

    layout { area(Content) { field(IdCtl; Rec.Id) { ApplicationArea = All; } } }

    var
        Mid: Codeunit "PVJ Mid";

    trigger OnOpenPage()
    begin
        Mid.Bind();
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        Log: Codeunit "PVJ Log";
    begin
        Log.Add('Q');
        exit(Log.MayClose());
    end;
}

codeunit 96037 "PVJ Mid"
{
    var
        Held: Codeunit "PVJ Sub";

    procedure Bind()
    var
        Log: Codeunit "PVJ Log";
    begin
        Held.SetCell(Log.CurrCell());
        BindSubscription(Held);
    end;
}

codeunit 96038 "PVJ P8B"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;

    [Test]
    [HandlerFunctions('HN')]
    procedure P8B_Nested_r()
    var
        Log: Codeunit "PVJ Log";
        Pub: Codeunit "PVJ Pub";
    begin
        Log.Start(901, true);
        if TryN() then;
        Pub.Raise('after');
        Assert.AreEqual('Q;after;SUB;', Log.Get(), 'P8B_Nested_r');
    end;

    [Test]
    [HandlerFunctions('HN')]
    procedure P8B_Nested_a()
    var
        Log: Codeunit "PVJ Log";
        Pub: Codeunit "PVJ Pub";
    begin
        Log.Start(902, false);
        if TryN() then;
        Pub.Raise('after');
        Assert.AreEqual('Q;after;', Log.Get(), 'P8B_Nested_a');
    end;

    [Test]
    [HandlerFunctions('HC')]
    procedure P8B_TwoRunsOfOneVar()
    var
        Log: Codeunit "PVJ Log";
        Pub: Codeunit "PVJ Pub";
        P: Page "PVJ C";
    begin
        Log.Start(903, true);
        if TryV(P) then;
        Pub.Raise('first');
        Log.Start(904, false);
        if TryV(P) then;
        Pub.Raise('after');
        Clear(P);
        Pub.Raise('cleared');
        Assert.AreEqual('after;cleared;', Log.Get(), 'P8B_TwoRunsOfOneVar');
    end;

    [Test]
    procedure P8B_TestPage_r()
    var
        Log: Codeunit "PVJ Log";
        Pub: Codeunit "PVJ Pub";
        TP: TestPage "PVJ C";
    begin
        Log.Start(905, true);
        TP.OpenEdit();
        Pub.Raise('open');
        if TryClose(TP) then;
        Pub.Raise('after');
        Assert.AreEqual('open;SUB;Q;after;SUB;', Log.Get(), 'P8B_TestPage_r');
    end;

    [Test]
    procedure P8B_TestPage_a()
    var
        Log: Codeunit "PVJ Log";
        Pub: Codeunit "PVJ Pub";
        TP: TestPage "PVJ C";
    begin
        Log.Start(906, false);
        TP.OpenEdit();
        Pub.Raise('open');
        if TryClose(TP) then;
        Pub.Raise('after');
        Assert.AreEqual('open;SUB;Q;after;', Log.Get(), 'P8B_TestPage_a');
    end;

    [TryFunction]
    local procedure TryN()
    begin
        Page.RunModal(Page::"PVJ N");
    end;

    [TryFunction]
    local procedure TryV(var P: Page "PVJ C")
    begin
        P.RunModal();
    end;

    [TryFunction]
    local procedure TryClose(var TP: TestPage "PVJ C")
    begin
        TP.Close();
    end;

    [ModalPageHandler]
    procedure HN(var P: TestPage "PVJ N")
    begin
    end;

    [ModalPageHandler]
    procedure HC(var P: TestPage "PVJ C")
    begin
    end;
}

codeunit 96039 "PVJ P8C"
{
    Subtype = Test;
    TestPermissions = Disabled;
}
