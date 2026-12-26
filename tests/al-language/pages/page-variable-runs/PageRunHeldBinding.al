// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/page/page-run--method
// Scope: in-scope
// Fixtures used: Assert
//
// Probe: values measured on BC 28.5 with a standalone app. A generated matrix: one test per cell, each asserting the whole
// log of the cell.
// Topic: how long a manual binding held by a page global lasts after Run and RunModal, static and of a variable, by page type and by how the page closed.
// BC versions: 27, 28, 29
// local object: the pages, their triggers, the log and the subscribers are the thing under test (standing rule 2).
// singleinstance-shared-on-purpose: every test resets the fields of the log before it uses them.

table 96003 "PVH Row"
{
    DataClassification = SystemMetadata;
    fields { field(1; Id; Integer) { } }
    keys { key(PK; Id) { Clustered = true; } }
}

codeunit 96027 "PVH Log"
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

codeunit 96029 "PVH Pub"
{
    procedure Raise(Where: Text)
    var
        Log: Codeunit "PVH Log";
    begin
        Log.Add(Where);
        OnAsk();
    end;

    [IntegrationEvent(false, false)]
    local procedure OnAsk()
    begin
    end;
}

codeunit 96030 "PVH Sub"
{
    EventSubscriberInstance = Manual;

    var
        Cell: Integer;

    procedure SetCell(NewCell: Integer)
    begin
        Cell := NewCell;
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"PVH Pub", 'OnAsk', '', false, false)]
    local procedure Ran()
    var
        Log: Codeunit "PVH Log";
    begin
        if Cell = Log.CurrCell() then
            Log.Add('SUB');
    end;
}

page 96026 "PVH C"
{
    PageType = Card;
    UsageCategory = None;
    ApplicationArea = All;
    SourceTable = "PVH Row";

    layout { area(Content) { field(IdCtl; Rec.Id) { ApplicationArea = All; } } }

    var
        Held: Codeunit "PVH Sub";

    trigger OnOpenPage()
    var
        Log: Codeunit "PVH Log";
    begin
        Held.SetCell(Log.CurrCell());
        BindSubscription(Held);
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        Log: Codeunit "PVH Log";
    begin
        Log.Add('Q');
        exit(Log.MayClose());
    end;
}

page 96027 "PVH L"
{
    PageType = List;
    UsageCategory = None;
    ApplicationArea = All;
    SourceTable = "PVH Row";

    layout { area(Content) { repeater(R) { field(IdCtl; Rec.Id) { ApplicationArea = All; } } } }

    var
        Held: Codeunit "PVH Sub";

    trigger OnOpenPage()
    var
        Log: Codeunit "PVH Log";
    begin
        Held.SetCell(Log.CurrCell());
        BindSubscription(Held);
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        Log: Codeunit "PVH Log";
    begin
        Log.Add('Q');
        exit(Log.MayClose());
    end;
}

page 96028 "PVH D"
{
    PageType = StandardDialog;
    UsageCategory = None;
    ApplicationArea = All;
    SourceTable = "PVH Row";

    layout { area(Content) { field(IdCtl; Rec.Id) { ApplicationArea = All; } } }

    var
        Held: Codeunit "PVH Sub";

    trigger OnOpenPage()
    var
        Log: Codeunit "PVH Log";
    begin
        Held.SetCell(Log.CurrCell());
        BindSubscription(Held);
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        Log: Codeunit "PVH Log";
    begin
        Log.Add('Q');
        exit(Log.MayClose());
    end;
}

page 96029 "PVH F"
{
    PageType = ConfirmationDialog;
    UsageCategory = None;
    ApplicationArea = All;
    SourceTable = "PVH Row";

    layout { area(Content) { field(IdCtl; Rec.Id) { ApplicationArea = All; } } }

    var
        Held: Codeunit "PVH Sub";

    trigger OnOpenPage()
    var
        Log: Codeunit "PVH Log";
    begin
        Held.SetCell(Log.CurrCell());
        BindSubscription(Held);
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        Log: Codeunit "PVH Log";
    begin
        Log.Add('Q');
        exit(Log.MayClose());
    end;
}

codeunit 96031 "PVH P7"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Log: Codeunit "PVH Log";
        Assert: Codeunit Assert;

    local procedure Start(Cell: Integer; Refuse: Boolean)
    var
        Row: Record "PVH Row";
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
        Pub: Codeunit "PVH Pub";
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
        Pub: Codeunit "PVH Pub";
    begin
        Log.Start(1, false);
        Pub.Raise('next');
        Assert.AreEqual('next;SUB;', Log.Get(), 'P7_C_m_static_test_r_next');
    end;

    [Test]
    [HandlerFunctions('HCmtest')]
    procedure P7_C_m_static_test_a()
    var
        Pub: Codeunit "PVH Pub";
    begin
        Start(2, false);
        Pub.Raise('before');
        Did(TryStaticCm());
        Pub.Raise('after');
        Assert.AreEqual('before;in;SUB;Q;closed;SUB;No/TestCodeUnit;after;', Log.Get(), 'P7_C_m_static_test_a');
    end;

    [Test]
    procedure P7_C_m_static_test_a_next()
    var
        Pub: Codeunit "PVH Pub";
    begin
        Log.Start(2, false);
        Pub.Raise('next');
        Assert.AreEqual('next;', Log.Get(), 'P7_C_m_static_test_a_next');
    end;

    [Test]
    [HandlerFunctions('HCmplat')]
    procedure P7_C_m_static_plat_r()
    var
        Pub: Codeunit "PVH Pub";
    begin
        Start(3, true);
        Pub.Raise('before');
        Did(TryStaticCm());
        Pub.Raise('after');
        Assert.AreEqual('before;in;SUB;Q;Yes/FormCloseNotAllowed;after;SUB;', Log.Get(), 'P7_C_m_static_plat_r');
    end;

    [Test]
    procedure P7_C_m_static_plat_r_next()
    var
        Pub: Codeunit "PVH Pub";
    begin
        Log.Start(3, false);
        Pub.Raise('next');
        Assert.AreEqual('next;SUB;', Log.Get(), 'P7_C_m_static_plat_r_next');
    end;

    [Test]
    [HandlerFunctions('HCmplat')]
    procedure P7_C_m_static_plat_a()
    var
        Pub: Codeunit "PVH Pub";
    begin
        Start(4, false);
        Pub.Raise('before');
        Did(TryStaticCm());
        Pub.Raise('after');
        Assert.AreEqual('before;in;SUB;Q;Yes/;after;', Log.Get(), 'P7_C_m_static_plat_a');
    end;

    [Test]
    procedure P7_C_m_static_plat_a_next()
    var
        Pub: Codeunit "PVH Pub";
    begin
        Log.Start(4, false);
        Pub.Raise('next');
        Assert.AreEqual('next;', Log.Get(), 'P7_C_m_static_plat_a_next');
    end;

    [Test]
    [HandlerFunctions('HCmtest')]
    procedure P7_C_m_var_test_r()
    var
        P: Page "PVH C";
        Pub: Codeunit "PVH Pub";
    begin
        Start(5, true);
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
        Pub: Codeunit "PVH Pub";
    begin
        Log.Start(5, false);
        Pub.Raise('next');
        Assert.AreEqual('next;SUB;', Log.Get(), 'P7_C_m_var_test_r_next');
    end;

    [Test]
    [HandlerFunctions('HCmtest')]
    procedure P7_C_m_var_test_a()
    var
        P: Page "PVH C";
        Pub: Codeunit "PVH Pub";
    begin
        Start(6, false);
        Pub.Raise('before');
        Did(TryVarCm(P));
        Pub.Raise('after');
        Clear(P);
        Pub.Raise('cleared');
        Assert.AreEqual('before;in;SUB;Q;closed;SUB;No/TestCodeUnit;after;cleared;', Log.Get(), 'P7_C_m_var_test_a');
    end;

    [Test]
    procedure P7_C_m_var_test_a_next()
    var
        Pub: Codeunit "PVH Pub";
    begin
        Log.Start(6, false);
        Pub.Raise('next');
        Assert.AreEqual('next;', Log.Get(), 'P7_C_m_var_test_a_next');
    end;

    [Test]
    [HandlerFunctions('HCmplat')]
    procedure P7_C_m_var_plat_r()
    var
        P: Page "PVH C";
        Pub: Codeunit "PVH Pub";
    begin
        Start(7, true);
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
        Pub: Codeunit "PVH Pub";
    begin
        Log.Start(7, false);
        Pub.Raise('next');
        Assert.AreEqual('next;SUB;', Log.Get(), 'P7_C_m_var_plat_r_next');
    end;

    [Test]
    [HandlerFunctions('HCmplat')]
    procedure P7_C_m_var_plat_a()
    var
        P: Page "PVH C";
        Pub: Codeunit "PVH Pub";
    begin
        Start(8, false);
        Pub.Raise('before');
        Did(TryVarCm(P));
        Pub.Raise('after');
        Clear(P);
        Pub.Raise('cleared');
        Assert.AreEqual('before;in;SUB;Q;Yes/;after;SUB;cleared;', Log.Get(), 'P7_C_m_var_plat_a');
    end;

    [Test]
    procedure P7_C_m_var_plat_a_next()
    var
        Pub: Codeunit "PVH Pub";
    begin
        Log.Start(8, false);
        Pub.Raise('next');
        Assert.AreEqual('next;', Log.Get(), 'P7_C_m_var_plat_a_next');
    end;

    [Test]
    [HandlerFunctions('HCrtest')]
    procedure P7_C_r_static_test_r()
    var
        Pub: Codeunit "PVH Pub";
    begin
        Start(9, true);
        Pub.Raise('before');
        Did(TryStaticCr());
        Pub.Raise('after');
        Assert.AreEqual('before;in;SUB;Q;closed;SUB;Yes/FormCloseNotAllowed;after;SUB;', Log.Get(), 'P7_C_r_static_test_r');
    end;

    [Test]
    procedure P7_C_r_static_test_r_next()
    var
        Pub: Codeunit "PVH Pub";
    begin
        Log.Start(9, false);
        Pub.Raise('next');
        Assert.AreEqual('next;SUB;', Log.Get(), 'P7_C_r_static_test_r_next');
    end;

    [Test]
    [HandlerFunctions('HCrtest')]
    procedure P7_C_r_static_test_a()
    var
        Pub: Codeunit "PVH Pub";
    begin
        Start(10, false);
        Pub.Raise('before');
        Did(TryStaticCr());
        Pub.Raise('after');
        Assert.AreEqual('before;in;SUB;Q;closed;SUB;Yes/;after;', Log.Get(), 'P7_C_r_static_test_a');
    end;

    [Test]
    procedure P7_C_r_static_test_a_next()
    var
        Pub: Codeunit "PVH Pub";
    begin
        Log.Start(10, false);
        Pub.Raise('next');
        Assert.AreEqual('next;', Log.Get(), 'P7_C_r_static_test_a_next');
    end;

    [Test]
    [HandlerFunctions('HCrplat')]
    procedure P7_C_r_static_plat_r()
    var
        Pub: Codeunit "PVH Pub";
    begin
        Start(11, true);
        Pub.Raise('before');
        Did(TryStaticCr());
        Pub.Raise('after');
        Assert.AreEqual('before;in;SUB;Q;Yes/FormCloseNotAllowed;after;SUB;', Log.Get(), 'P7_C_r_static_plat_r');
    end;

    [Test]
    procedure P7_C_r_static_plat_r_next()
    var
        Pub: Codeunit "PVH Pub";
    begin
        Log.Start(11, false);
        Pub.Raise('next');
        Assert.AreEqual('next;SUB;', Log.Get(), 'P7_C_r_static_plat_r_next');
    end;

    [Test]
    [HandlerFunctions('HCrplat')]
    procedure P7_C_r_static_plat_a()
    var
        Pub: Codeunit "PVH Pub";
    begin
        Start(12, false);
        Pub.Raise('before');
        Did(TryStaticCr());
        Pub.Raise('after');
        Assert.AreEqual('before;in;SUB;Q;Yes/;after;', Log.Get(), 'P7_C_r_static_plat_a');
    end;

    [Test]
    procedure P7_C_r_static_plat_a_next()
    var
        Pub: Codeunit "PVH Pub";
    begin
        Log.Start(12, false);
        Pub.Raise('next');
        Assert.AreEqual('next;', Log.Get(), 'P7_C_r_static_plat_a_next');
    end;

    [Test]
    [HandlerFunctions('HCrtest')]
    procedure P7_C_r_var_test_r()
    var
        P: Page "PVH C";
        Pub: Codeunit "PVH Pub";
    begin
        Start(13, true);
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
        Pub: Codeunit "PVH Pub";
    begin
        Log.Start(13, false);
        Pub.Raise('next');
        Assert.AreEqual('next;SUB;', Log.Get(), 'P7_C_r_var_test_r_next');
    end;

    [Test]
    [HandlerFunctions('HCrtest')]
    procedure P7_C_r_var_test_a()
    var
        P: Page "PVH C";
        Pub: Codeunit "PVH Pub";
    begin
        Start(14, false);
        Pub.Raise('before');
        Did(TryVarCr(P));
        Pub.Raise('after');
        Clear(P);
        Pub.Raise('cleared');
        Assert.AreEqual('before;in;SUB;Q;closed;SUB;Yes/;after;cleared;', Log.Get(), 'P7_C_r_var_test_a');
    end;

    [Test]
    procedure P7_C_r_var_test_a_next()
    var
        Pub: Codeunit "PVH Pub";
    begin
        Log.Start(14, false);
        Pub.Raise('next');
        Assert.AreEqual('next;', Log.Get(), 'P7_C_r_var_test_a_next');
    end;

    [Test]
    [HandlerFunctions('HCrplat')]
    procedure P7_C_r_var_plat_r()
    var
        P: Page "PVH C";
        Pub: Codeunit "PVH Pub";
    begin
        Start(15, true);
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
        Pub: Codeunit "PVH Pub";
    begin
        Log.Start(15, false);
        Pub.Raise('next');
        Assert.AreEqual('next;SUB;', Log.Get(), 'P7_C_r_var_plat_r_next');
    end;

    [Test]
    [HandlerFunctions('HCrplat')]
    procedure P7_C_r_var_plat_a()
    var
        P: Page "PVH C";
        Pub: Codeunit "PVH Pub";
    begin
        Start(16, false);
        Pub.Raise('before');
        Did(TryVarCr(P));
        Pub.Raise('after');
        Clear(P);
        Pub.Raise('cleared');
        Assert.AreEqual('before;in;SUB;Q;Yes/;after;cleared;', Log.Get(), 'P7_C_r_var_plat_a');
    end;

    [Test]
    procedure P7_C_r_var_plat_a_next()
    var
        Pub: Codeunit "PVH Pub";
    begin
        Log.Start(16, false);
        Pub.Raise('next');
        Assert.AreEqual('next;', Log.Get(), 'P7_C_r_var_plat_a_next');
    end;

    [Test]
    [HandlerFunctions('HLmtest')]
    procedure P7_L_m_static_test_r()
    var
        Pub: Codeunit "PVH Pub";
    begin
        Start(17, true);
        Pub.Raise('before');
        Did(TryStaticLm());
        Pub.Raise('after');
        Assert.AreEqual('before;in;SUB;Q;closed;SUB;No/TestCodeUnit;after;SUB;', Log.Get(), 'P7_L_m_static_test_r');
    end;

    [Test]
    procedure P7_L_m_static_test_r_next()
    var
        Pub: Codeunit "PVH Pub";
    begin
        Log.Start(17, false);
        Pub.Raise('next');
        Assert.AreEqual('next;SUB;', Log.Get(), 'P7_L_m_static_test_r_next');
    end;

    [Test]
    [HandlerFunctions('HLmtest')]
    procedure P7_L_m_static_test_a()
    var
        Pub: Codeunit "PVH Pub";
    begin
        Start(18, false);
        Pub.Raise('before');
        Did(TryStaticLm());
        Pub.Raise('after');
        Assert.AreEqual('before;in;SUB;Q;closed;SUB;No/TestCodeUnit;after;', Log.Get(), 'P7_L_m_static_test_a');
    end;

    [Test]
    procedure P7_L_m_static_test_a_next()
    var
        Pub: Codeunit "PVH Pub";
    begin
        Log.Start(18, false);
        Pub.Raise('next');
        Assert.AreEqual('next;', Log.Get(), 'P7_L_m_static_test_a_next');
    end;

    [Test]
    [HandlerFunctions('HLmplat')]
    procedure P7_L_m_static_plat_r()
    var
        Pub: Codeunit "PVH Pub";
    begin
        Start(19, true);
        Pub.Raise('before');
        Did(TryStaticLm());
        Pub.Raise('after');
        Assert.AreEqual('before;in;SUB;Q;Yes/FormCloseNotAllowed;after;SUB;', Log.Get(), 'P7_L_m_static_plat_r');
    end;

    [Test]
    procedure P7_L_m_static_plat_r_next()
    var
        Pub: Codeunit "PVH Pub";
    begin
        Log.Start(19, false);
        Pub.Raise('next');
        Assert.AreEqual('next;SUB;', Log.Get(), 'P7_L_m_static_plat_r_next');
    end;

    [Test]
    [HandlerFunctions('HLmplat')]
    procedure P7_L_m_static_plat_a()
    var
        Pub: Codeunit "PVH Pub";
    begin
        Start(20, false);
        Pub.Raise('before');
        Did(TryStaticLm());
        Pub.Raise('after');
        Assert.AreEqual('before;in;SUB;Q;Yes/;after;', Log.Get(), 'P7_L_m_static_plat_a');
    end;

    [Test]
    procedure P7_L_m_static_plat_a_next()
    var
        Pub: Codeunit "PVH Pub";
    begin
        Log.Start(20, false);
        Pub.Raise('next');
        Assert.AreEqual('next;', Log.Get(), 'P7_L_m_static_plat_a_next');
    end;

    [Test]
    [HandlerFunctions('HLmtest')]
    procedure P7_L_m_var_test_r()
    var
        P: Page "PVH L";
        Pub: Codeunit "PVH Pub";
    begin
        Start(21, true);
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
        Pub: Codeunit "PVH Pub";
    begin
        Log.Start(21, false);
        Pub.Raise('next');
        Assert.AreEqual('next;SUB;', Log.Get(), 'P7_L_m_var_test_r_next');
    end;

    [Test]
    [HandlerFunctions('HLmtest')]
    procedure P7_L_m_var_test_a()
    var
        P: Page "PVH L";
        Pub: Codeunit "PVH Pub";
    begin
        Start(22, false);
        Pub.Raise('before');
        Did(TryVarLm(P));
        Pub.Raise('after');
        Clear(P);
        Pub.Raise('cleared');
        Assert.AreEqual('before;in;SUB;Q;closed;SUB;No/TestCodeUnit;after;cleared;', Log.Get(), 'P7_L_m_var_test_a');
    end;

    [Test]
    procedure P7_L_m_var_test_a_next()
    var
        Pub: Codeunit "PVH Pub";
    begin
        Log.Start(22, false);
        Pub.Raise('next');
        Assert.AreEqual('next;', Log.Get(), 'P7_L_m_var_test_a_next');
    end;

    [Test]
    [HandlerFunctions('HLmplat')]
    procedure P7_L_m_var_plat_r()
    var
        P: Page "PVH L";
        Pub: Codeunit "PVH Pub";
    begin
        Start(23, true);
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
        Pub: Codeunit "PVH Pub";
    begin
        Log.Start(23, false);
        Pub.Raise('next');
        Assert.AreEqual('next;SUB;', Log.Get(), 'P7_L_m_var_plat_r_next');
    end;

    [Test]
    [HandlerFunctions('HLmplat')]
    procedure P7_L_m_var_plat_a()
    var
        P: Page "PVH L";
        Pub: Codeunit "PVH Pub";
    begin
        Start(24, false);
        Pub.Raise('before');
        Did(TryVarLm(P));
        Pub.Raise('after');
        Clear(P);
        Pub.Raise('cleared');
        Assert.AreEqual('before;in;SUB;Q;Yes/;after;SUB;cleared;', Log.Get(), 'P7_L_m_var_plat_a');
    end;

    [Test]
    procedure P7_L_m_var_plat_a_next()
    var
        Pub: Codeunit "PVH Pub";
    begin
        Log.Start(24, false);
        Pub.Raise('next');
        Assert.AreEqual('next;', Log.Get(), 'P7_L_m_var_plat_a_next');
    end;

    [Test]
    [HandlerFunctions('HLrtest')]
    procedure P7_L_r_static_test_r()
    var
        Pub: Codeunit "PVH Pub";
    begin
        Start(25, true);
        Pub.Raise('before');
        Did(TryStaticLr());
        Pub.Raise('after');
        Assert.AreEqual('before;in;SUB;Q;closed;SUB;Yes/FormCloseNotAllowed;after;SUB;', Log.Get(), 'P7_L_r_static_test_r');
    end;

    [Test]
    procedure P7_L_r_static_test_r_next()
    var
        Pub: Codeunit "PVH Pub";
    begin
        Log.Start(25, false);
        Pub.Raise('next');
        Assert.AreEqual('next;SUB;', Log.Get(), 'P7_L_r_static_test_r_next');
    end;

    [Test]
    [HandlerFunctions('HLrtest')]
    procedure P7_L_r_static_test_a()
    var
        Pub: Codeunit "PVH Pub";
    begin
        Start(26, false);
        Pub.Raise('before');
        Did(TryStaticLr());
        Pub.Raise('after');
        Assert.AreEqual('before;in;SUB;Q;closed;SUB;Yes/;after;', Log.Get(), 'P7_L_r_static_test_a');
    end;

    [Test]
    procedure P7_L_r_static_test_a_next()
    var
        Pub: Codeunit "PVH Pub";
    begin
        Log.Start(26, false);
        Pub.Raise('next');
        Assert.AreEqual('next;', Log.Get(), 'P7_L_r_static_test_a_next');
    end;

    [Test]
    [HandlerFunctions('HLrplat')]
    procedure P7_L_r_static_plat_r()
    var
        Pub: Codeunit "PVH Pub";
    begin
        Start(27, true);
        Pub.Raise('before');
        Did(TryStaticLr());
        Pub.Raise('after');
        Assert.AreEqual('before;in;SUB;Q;Yes/FormCloseNotAllowed;after;SUB;', Log.Get(), 'P7_L_r_static_plat_r');
    end;

    [Test]
    procedure P7_L_r_static_plat_r_next()
    var
        Pub: Codeunit "PVH Pub";
    begin
        Log.Start(27, false);
        Pub.Raise('next');
        Assert.AreEqual('next;SUB;', Log.Get(), 'P7_L_r_static_plat_r_next');
    end;

    [Test]
    [HandlerFunctions('HLrplat')]
    procedure P7_L_r_static_plat_a()
    var
        Pub: Codeunit "PVH Pub";
    begin
        Start(28, false);
        Pub.Raise('before');
        Did(TryStaticLr());
        Pub.Raise('after');
        Assert.AreEqual('before;in;SUB;Q;Yes/;after;', Log.Get(), 'P7_L_r_static_plat_a');
    end;

    [Test]
    procedure P7_L_r_static_plat_a_next()
    var
        Pub: Codeunit "PVH Pub";
    begin
        Log.Start(28, false);
        Pub.Raise('next');
        Assert.AreEqual('next;', Log.Get(), 'P7_L_r_static_plat_a_next');
    end;

    [Test]
    [HandlerFunctions('HLrtest')]
    procedure P7_L_r_var_test_r()
    var
        P: Page "PVH L";
        Pub: Codeunit "PVH Pub";
    begin
        Start(29, true);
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
        Pub: Codeunit "PVH Pub";
    begin
        Log.Start(29, false);
        Pub.Raise('next');
        Assert.AreEqual('next;SUB;', Log.Get(), 'P7_L_r_var_test_r_next');
    end;

    [Test]
    [HandlerFunctions('HLrtest')]
    procedure P7_L_r_var_test_a()
    var
        P: Page "PVH L";
        Pub: Codeunit "PVH Pub";
    begin
        Start(30, false);
        Pub.Raise('before');
        Did(TryVarLr(P));
        Pub.Raise('after');
        Clear(P);
        Pub.Raise('cleared');
        Assert.AreEqual('before;in;SUB;Q;closed;SUB;Yes/;after;cleared;', Log.Get(), 'P7_L_r_var_test_a');
    end;

    [Test]
    procedure P7_L_r_var_test_a_next()
    var
        Pub: Codeunit "PVH Pub";
    begin
        Log.Start(30, false);
        Pub.Raise('next');
        Assert.AreEqual('next;', Log.Get(), 'P7_L_r_var_test_a_next');
    end;

    [Test]
    [HandlerFunctions('HLrplat')]
    procedure P7_L_r_var_plat_r()
    var
        P: Page "PVH L";
        Pub: Codeunit "PVH Pub";
    begin
        Start(31, true);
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
        Pub: Codeunit "PVH Pub";
    begin
        Log.Start(31, false);
        Pub.Raise('next');
        Assert.AreEqual('next;SUB;', Log.Get(), 'P7_L_r_var_plat_r_next');
    end;

    [Test]
    [HandlerFunctions('HLrplat')]
    procedure P7_L_r_var_plat_a()
    var
        P: Page "PVH L";
        Pub: Codeunit "PVH Pub";
    begin
        Start(32, false);
        Pub.Raise('before');
        Did(TryVarLr(P));
        Pub.Raise('after');
        Clear(P);
        Pub.Raise('cleared');
        Assert.AreEqual('before;in;SUB;Q;Yes/;after;cleared;', Log.Get(), 'P7_L_r_var_plat_a');
    end;

    [Test]
    procedure P7_L_r_var_plat_a_next()
    var
        Pub: Codeunit "PVH Pub";
    begin
        Log.Start(32, false);
        Pub.Raise('next');
        Assert.AreEqual('next;', Log.Get(), 'P7_L_r_var_plat_a_next');
    end;

    [Test]
    [HandlerFunctions('HDmtest')]
    procedure P7_D_m_static_test_r()
    var
        Pub: Codeunit "PVH Pub";
    begin
        Start(33, true);
        Pub.Raise('before');
        Did(TryStaticDm());
        Pub.Raise('after');
        Assert.AreEqual('before;in;SUB;Q;closed;SUB;No/TestCodeUnit;after;SUB;', Log.Get(), 'P7_D_m_static_test_r');
    end;

    [Test]
    procedure P7_D_m_static_test_r_next()
    var
        Pub: Codeunit "PVH Pub";
    begin
        Log.Start(33, false);
        Pub.Raise('next');
        Assert.AreEqual('next;SUB;', Log.Get(), 'P7_D_m_static_test_r_next');
    end;

    [Test]
    [HandlerFunctions('HDmtest')]
    procedure P7_D_m_static_test_a()
    var
        Pub: Codeunit "PVH Pub";
    begin
        Start(34, false);
        Pub.Raise('before');
        Did(TryStaticDm());
        Pub.Raise('after');
        Assert.AreEqual('before;in;SUB;Q;closed;SUB;No/TestCodeUnit;after;', Log.Get(), 'P7_D_m_static_test_a');
    end;

    [Test]
    procedure P7_D_m_static_test_a_next()
    var
        Pub: Codeunit "PVH Pub";
    begin
        Log.Start(34, false);
        Pub.Raise('next');
        Assert.AreEqual('next;', Log.Get(), 'P7_D_m_static_test_a_next');
    end;

    [Test]
    [HandlerFunctions('HDmplat')]
    procedure P7_D_m_static_plat_r()
    var
        Pub: Codeunit "PVH Pub";
    begin
        Start(35, true);
        Pub.Raise('before');
        Did(TryStaticDm());
        Pub.Raise('after');
        Assert.AreEqual('before;in;SUB;Q;Yes/FormCloseNotAllowed;after;SUB;', Log.Get(), 'P7_D_m_static_plat_r');
    end;

    [Test]
    procedure P7_D_m_static_plat_r_next()
    var
        Pub: Codeunit "PVH Pub";
    begin
        Log.Start(35, false);
        Pub.Raise('next');
        Assert.AreEqual('next;SUB;', Log.Get(), 'P7_D_m_static_plat_r_next');
    end;

    [Test]
    [HandlerFunctions('HDmplat')]
    procedure P7_D_m_static_plat_a()
    var
        Pub: Codeunit "PVH Pub";
    begin
        Start(36, false);
        Pub.Raise('before');
        Did(TryStaticDm());
        Pub.Raise('after');
        Assert.AreEqual('before;in;SUB;Q;Yes/;after;', Log.Get(), 'P7_D_m_static_plat_a');
    end;

    [Test]
    procedure P7_D_m_static_plat_a_next()
    var
        Pub: Codeunit "PVH Pub";
    begin
        Log.Start(36, false);
        Pub.Raise('next');
        Assert.AreEqual('next;', Log.Get(), 'P7_D_m_static_plat_a_next');
    end;

    [Test]
    [HandlerFunctions('HDmtest')]
    procedure P7_D_m_var_test_r()
    var
        P: Page "PVH D";
        Pub: Codeunit "PVH Pub";
    begin
        Start(37, true);
        Pub.Raise('before');
        Did(TryVarDm(P));
        Pub.Raise('after');
        Clear(P);
        Pub.Raise('cleared');
        Assert.AreEqual('before;in;SUB;Q;closed;SUB;No/TestCodeUnit;after;SUB;cleared;SUB;', Log.Get(), 'P7_D_m_var_test_r');
    end;

    [Test]
    procedure P7_D_m_var_test_r_next()
    var
        Pub: Codeunit "PVH Pub";
    begin
        Log.Start(37, false);
        Pub.Raise('next');
        Assert.AreEqual('next;SUB;', Log.Get(), 'P7_D_m_var_test_r_next');
    end;

    [Test]
    [HandlerFunctions('HDmtest')]
    procedure P7_D_m_var_test_a()
    var
        P: Page "PVH D";
        Pub: Codeunit "PVH Pub";
    begin
        Start(38, false);
        Pub.Raise('before');
        Did(TryVarDm(P));
        Pub.Raise('after');
        Clear(P);
        Pub.Raise('cleared');
        Assert.AreEqual('before;in;SUB;Q;closed;SUB;No/TestCodeUnit;after;cleared;', Log.Get(), 'P7_D_m_var_test_a');
    end;

    [Test]
    procedure P7_D_m_var_test_a_next()
    var
        Pub: Codeunit "PVH Pub";
    begin
        Log.Start(38, false);
        Pub.Raise('next');
        Assert.AreEqual('next;', Log.Get(), 'P7_D_m_var_test_a_next');
    end;

    [Test]
    [HandlerFunctions('HDmplat')]
    procedure P7_D_m_var_plat_r()
    var
        P: Page "PVH D";
        Pub: Codeunit "PVH Pub";
    begin
        Start(39, true);
        Pub.Raise('before');
        Did(TryVarDm(P));
        Pub.Raise('after');
        Clear(P);
        Pub.Raise('cleared');
        Assert.AreEqual('before;in;SUB;Q;Yes/FormCloseNotAllowed;after;SUB;Q;cleared;SUB;', Log.Get(), 'P7_D_m_var_plat_r');
    end;

    [Test]
    procedure P7_D_m_var_plat_r_next()
    var
        Pub: Codeunit "PVH Pub";
    begin
        Log.Start(39, false);
        Pub.Raise('next');
        Assert.AreEqual('next;SUB;', Log.Get(), 'P7_D_m_var_plat_r_next');
    end;

    [Test]
    [HandlerFunctions('HDmplat')]
    procedure P7_D_m_var_plat_a()
    var
        P: Page "PVH D";
        Pub: Codeunit "PVH Pub";
    begin
        Start(40, false);
        Pub.Raise('before');
        Did(TryVarDm(P));
        Pub.Raise('after');
        Clear(P);
        Pub.Raise('cleared');
        Assert.AreEqual('before;in;SUB;Q;Yes/;after;SUB;cleared;', Log.Get(), 'P7_D_m_var_plat_a');
    end;

    [Test]
    procedure P7_D_m_var_plat_a_next()
    var
        Pub: Codeunit "PVH Pub";
    begin
        Log.Start(40, false);
        Pub.Raise('next');
        Assert.AreEqual('next;', Log.Get(), 'P7_D_m_var_plat_a_next');
    end;

    [Test]
    [HandlerFunctions('HDrtest')]
    procedure P7_D_r_static_test_r()
    var
        Pub: Codeunit "PVH Pub";
    begin
        Start(41, true);
        Pub.Raise('before');
        Did(TryStaticDr());
        Pub.Raise('after');
        Assert.AreEqual('before;in;SUB;Q;closed;SUB;Yes/FormCloseNotAllowed;after;SUB;', Log.Get(), 'P7_D_r_static_test_r');
    end;

    [Test]
    procedure P7_D_r_static_test_r_next()
    var
        Pub: Codeunit "PVH Pub";
    begin
        Log.Start(41, false);
        Pub.Raise('next');
        Assert.AreEqual('next;SUB;', Log.Get(), 'P7_D_r_static_test_r_next');
    end;

    [Test]
    [HandlerFunctions('HDrtest')]
    procedure P7_D_r_static_test_a()
    var
        Pub: Codeunit "PVH Pub";
    begin
        Start(42, false);
        Pub.Raise('before');
        Did(TryStaticDr());
        Pub.Raise('after');
        Assert.AreEqual('before;in;SUB;Q;closed;SUB;Yes/;after;', Log.Get(), 'P7_D_r_static_test_a');
    end;

    [Test]
    procedure P7_D_r_static_test_a_next()
    var
        Pub: Codeunit "PVH Pub";
    begin
        Log.Start(42, false);
        Pub.Raise('next');
        Assert.AreEqual('next;', Log.Get(), 'P7_D_r_static_test_a_next');
    end;

    [Test]
    [HandlerFunctions('HDrplat')]
    procedure P7_D_r_static_plat_r()
    var
        Pub: Codeunit "PVH Pub";
    begin
        Start(43, true);
        Pub.Raise('before');
        Did(TryStaticDr());
        Pub.Raise('after');
        Assert.AreEqual('before;in;SUB;Q;Yes/FormCloseNotAllowed;after;SUB;', Log.Get(), 'P7_D_r_static_plat_r');
    end;

    [Test]
    procedure P7_D_r_static_plat_r_next()
    var
        Pub: Codeunit "PVH Pub";
    begin
        Log.Start(43, false);
        Pub.Raise('next');
        Assert.AreEqual('next;SUB;', Log.Get(), 'P7_D_r_static_plat_r_next');
    end;

    [Test]
    [HandlerFunctions('HDrplat')]
    procedure P7_D_r_static_plat_a()
    var
        Pub: Codeunit "PVH Pub";
    begin
        Start(44, false);
        Pub.Raise('before');
        Did(TryStaticDr());
        Pub.Raise('after');
        Assert.AreEqual('before;in;SUB;Q;Yes/;after;', Log.Get(), 'P7_D_r_static_plat_a');
    end;

    [Test]
    procedure P7_D_r_static_plat_a_next()
    var
        Pub: Codeunit "PVH Pub";
    begin
        Log.Start(44, false);
        Pub.Raise('next');
        Assert.AreEqual('next;', Log.Get(), 'P7_D_r_static_plat_a_next');
    end;

    [Test]
    [HandlerFunctions('HDrtest')]
    procedure P7_D_r_var_test_r()
    var
        P: Page "PVH D";
        Pub: Codeunit "PVH Pub";
    begin
        Start(45, true);
        Pub.Raise('before');
        Did(TryVarDr(P));
        Pub.Raise('after');
        Clear(P);
        Pub.Raise('cleared');
        Assert.AreEqual('before;in;SUB;Q;closed;SUB;Yes/FormCloseNotAllowed;after;SUB;cleared;SUB;', Log.Get(), 'P7_D_r_var_test_r');
    end;

    [Test]
    procedure P7_D_r_var_test_r_next()
    var
        Pub: Codeunit "PVH Pub";
    begin
        Log.Start(45, false);
        Pub.Raise('next');
        Assert.AreEqual('next;SUB;', Log.Get(), 'P7_D_r_var_test_r_next');
    end;

    [Test]
    [HandlerFunctions('HDrtest')]
    procedure P7_D_r_var_test_a()
    var
        P: Page "PVH D";
        Pub: Codeunit "PVH Pub";
    begin
        Start(46, false);
        Pub.Raise('before');
        Did(TryVarDr(P));
        Pub.Raise('after');
        Clear(P);
        Pub.Raise('cleared');
        Assert.AreEqual('before;in;SUB;Q;closed;SUB;Yes/;after;cleared;', Log.Get(), 'P7_D_r_var_test_a');
    end;

    [Test]
    procedure P7_D_r_var_test_a_next()
    var
        Pub: Codeunit "PVH Pub";
    begin
        Log.Start(46, false);
        Pub.Raise('next');
        Assert.AreEqual('next;', Log.Get(), 'P7_D_r_var_test_a_next');
    end;

    [Test]
    [HandlerFunctions('HDrplat')]
    procedure P7_D_r_var_plat_r()
    var
        P: Page "PVH D";
        Pub: Codeunit "PVH Pub";
    begin
        Start(47, true);
        Pub.Raise('before');
        Did(TryVarDr(P));
        Pub.Raise('after');
        Clear(P);
        Pub.Raise('cleared');
        Assert.AreEqual('before;in;SUB;Q;Yes/FormCloseNotAllowed;after;SUB;cleared;SUB;', Log.Get(), 'P7_D_r_var_plat_r');
    end;

    [Test]
    procedure P7_D_r_var_plat_r_next()
    var
        Pub: Codeunit "PVH Pub";
    begin
        Log.Start(47, false);
        Pub.Raise('next');
        Assert.AreEqual('next;SUB;', Log.Get(), 'P7_D_r_var_plat_r_next');
    end;

    [Test]
    [HandlerFunctions('HDrplat')]
    procedure P7_D_r_var_plat_a()
    var
        P: Page "PVH D";
        Pub: Codeunit "PVH Pub";
    begin
        Start(48, false);
        Pub.Raise('before');
        Did(TryVarDr(P));
        Pub.Raise('after');
        Clear(P);
        Pub.Raise('cleared');
        Assert.AreEqual('before;in;SUB;Q;Yes/;after;cleared;', Log.Get(), 'P7_D_r_var_plat_a');
    end;

    [Test]
    procedure P7_D_r_var_plat_a_next()
    var
        Pub: Codeunit "PVH Pub";
    begin
        Log.Start(48, false);
        Pub.Raise('next');
        Assert.AreEqual('next;', Log.Get(), 'P7_D_r_var_plat_a_next');
    end;

    [Test]
    [HandlerFunctions('HFmtest')]
    procedure P7_F_m_static_test_r()
    var
        Pub: Codeunit "PVH Pub";
    begin
        Start(49, true);
        Pub.Raise('before');
        Did(TryStaticFm());
        Pub.Raise('after');
        Assert.AreEqual('before;in;SUB;Q;closed;SUB;No/TestCodeUnit;after;SUB;', Log.Get(), 'P7_F_m_static_test_r');
    end;

    [Test]
    procedure P7_F_m_static_test_r_next()
    var
        Pub: Codeunit "PVH Pub";
    begin
        Log.Start(49, false);
        Pub.Raise('next');
        Assert.AreEqual('next;SUB;', Log.Get(), 'P7_F_m_static_test_r_next');
    end;

    [Test]
    [HandlerFunctions('HFmtest')]
    procedure P7_F_m_static_test_a()
    var
        Pub: Codeunit "PVH Pub";
    begin
        Start(50, false);
        Pub.Raise('before');
        Did(TryStaticFm());
        Pub.Raise('after');
        Assert.AreEqual('before;in;SUB;Q;closed;SUB;No/TestCodeUnit;after;', Log.Get(), 'P7_F_m_static_test_a');
    end;

    [Test]
    procedure P7_F_m_static_test_a_next()
    var
        Pub: Codeunit "PVH Pub";
    begin
        Log.Start(50, false);
        Pub.Raise('next');
        Assert.AreEqual('next;', Log.Get(), 'P7_F_m_static_test_a_next');
    end;

    [Test]
    [HandlerFunctions('HFmplat')]
    procedure P7_F_m_static_plat_r()
    var
        Pub: Codeunit "PVH Pub";
    begin
        Start(51, true);
        Pub.Raise('before');
        Did(TryStaticFm());
        Pub.Raise('after');
        Assert.AreEqual('before;in;SUB;Q;Yes/FormCloseNotAllowed;after;SUB;', Log.Get(), 'P7_F_m_static_plat_r');
    end;

    [Test]
    procedure P7_F_m_static_plat_r_next()
    var
        Pub: Codeunit "PVH Pub";
    begin
        Log.Start(51, false);
        Pub.Raise('next');
        Assert.AreEqual('next;SUB;', Log.Get(), 'P7_F_m_static_plat_r_next');
    end;

    [Test]
    [HandlerFunctions('HFmplat')]
    procedure P7_F_m_static_plat_a()
    var
        Pub: Codeunit "PVH Pub";
    begin
        Start(52, false);
        Pub.Raise('before');
        Did(TryStaticFm());
        Pub.Raise('after');
        Assert.AreEqual('before;in;SUB;Q;Yes/;after;', Log.Get(), 'P7_F_m_static_plat_a');
    end;

    [Test]
    procedure P7_F_m_static_plat_a_next()
    var
        Pub: Codeunit "PVH Pub";
    begin
        Log.Start(52, false);
        Pub.Raise('next');
        Assert.AreEqual('next;', Log.Get(), 'P7_F_m_static_plat_a_next');
    end;

    [Test]
    [HandlerFunctions('HFmtest')]
    procedure P7_F_m_var_test_r()
    var
        P: Page "PVH F";
        Pub: Codeunit "PVH Pub";
    begin
        Start(53, true);
        Pub.Raise('before');
        Did(TryVarFm(P));
        Pub.Raise('after');
        Clear(P);
        Pub.Raise('cleared');
        Assert.AreEqual('before;in;SUB;Q;closed;SUB;No/TestCodeUnit;after;SUB;cleared;SUB;', Log.Get(), 'P7_F_m_var_test_r');
    end;

    [Test]
    procedure P7_F_m_var_test_r_next()
    var
        Pub: Codeunit "PVH Pub";
    begin
        Log.Start(53, false);
        Pub.Raise('next');
        Assert.AreEqual('next;SUB;', Log.Get(), 'P7_F_m_var_test_r_next');
    end;

    [Test]
    [HandlerFunctions('HFmtest')]
    procedure P7_F_m_var_test_a()
    var
        P: Page "PVH F";
        Pub: Codeunit "PVH Pub";
    begin
        Start(54, false);
        Pub.Raise('before');
        Did(TryVarFm(P));
        Pub.Raise('after');
        Clear(P);
        Pub.Raise('cleared');
        Assert.AreEqual('before;in;SUB;Q;closed;SUB;No/TestCodeUnit;after;cleared;', Log.Get(), 'P7_F_m_var_test_a');
    end;

    [Test]
    procedure P7_F_m_var_test_a_next()
    var
        Pub: Codeunit "PVH Pub";
    begin
        Log.Start(54, false);
        Pub.Raise('next');
        Assert.AreEqual('next;', Log.Get(), 'P7_F_m_var_test_a_next');
    end;

    [Test]
    [HandlerFunctions('HFmplat')]
    procedure P7_F_m_var_plat_r()
    var
        P: Page "PVH F";
        Pub: Codeunit "PVH Pub";
    begin
        Start(55, true);
        Pub.Raise('before');
        Did(TryVarFm(P));
        Pub.Raise('after');
        Clear(P);
        Pub.Raise('cleared');
        Assert.AreEqual('before;in;SUB;Q;Yes/FormCloseNotAllowed;after;SUB;Q;cleared;SUB;', Log.Get(), 'P7_F_m_var_plat_r');
    end;

    [Test]
    procedure P7_F_m_var_plat_r_next()
    var
        Pub: Codeunit "PVH Pub";
    begin
        Log.Start(55, false);
        Pub.Raise('next');
        Assert.AreEqual('next;SUB;', Log.Get(), 'P7_F_m_var_plat_r_next');
    end;

    [Test]
    [HandlerFunctions('HFmplat')]
    procedure P7_F_m_var_plat_a()
    var
        P: Page "PVH F";
        Pub: Codeunit "PVH Pub";
    begin
        Start(56, false);
        Pub.Raise('before');
        Did(TryVarFm(P));
        Pub.Raise('after');
        Clear(P);
        Pub.Raise('cleared');
        Assert.AreEqual('before;in;SUB;Q;Yes/;after;SUB;cleared;', Log.Get(), 'P7_F_m_var_plat_a');
    end;

    [Test]
    procedure P7_F_m_var_plat_a_next()
    var
        Pub: Codeunit "PVH Pub";
    begin
        Log.Start(56, false);
        Pub.Raise('next');
        Assert.AreEqual('next;', Log.Get(), 'P7_F_m_var_plat_a_next');
    end;

    [Test]
    [HandlerFunctions('HFrtest')]
    procedure P7_F_r_static_test_r()
    var
        Pub: Codeunit "PVH Pub";
    begin
        Start(57, true);
        Pub.Raise('before');
        Did(TryStaticFr());
        Pub.Raise('after');
        Assert.AreEqual('before;in;SUB;Q;closed;SUB;Yes/FormCloseNotAllowed;after;SUB;', Log.Get(), 'P7_F_r_static_test_r');
    end;

    [Test]
    procedure P7_F_r_static_test_r_next()
    var
        Pub: Codeunit "PVH Pub";
    begin
        Log.Start(57, false);
        Pub.Raise('next');
        Assert.AreEqual('next;SUB;', Log.Get(), 'P7_F_r_static_test_r_next');
    end;

    [Test]
    [HandlerFunctions('HFrtest')]
    procedure P7_F_r_static_test_a()
    var
        Pub: Codeunit "PVH Pub";
    begin
        Start(58, false);
        Pub.Raise('before');
        Did(TryStaticFr());
        Pub.Raise('after');
        Assert.AreEqual('before;in;SUB;Q;closed;SUB;Yes/;after;', Log.Get(), 'P7_F_r_static_test_a');
    end;

    [Test]
    procedure P7_F_r_static_test_a_next()
    var
        Pub: Codeunit "PVH Pub";
    begin
        Log.Start(58, false);
        Pub.Raise('next');
        Assert.AreEqual('next;', Log.Get(), 'P7_F_r_static_test_a_next');
    end;

    [Test]
    [HandlerFunctions('HFrplat')]
    procedure P7_F_r_static_plat_r()
    var
        Pub: Codeunit "PVH Pub";
    begin
        Start(59, true);
        Pub.Raise('before');
        Did(TryStaticFr());
        Pub.Raise('after');
        Assert.AreEqual('before;in;SUB;Q;Yes/FormCloseNotAllowed;after;SUB;', Log.Get(), 'P7_F_r_static_plat_r');
    end;

    [Test]
    procedure P7_F_r_static_plat_r_next()
    var
        Pub: Codeunit "PVH Pub";
    begin
        Log.Start(59, false);
        Pub.Raise('next');
        Assert.AreEqual('next;SUB;', Log.Get(), 'P7_F_r_static_plat_r_next');
    end;

    [Test]
    [HandlerFunctions('HFrplat')]
    procedure P7_F_r_static_plat_a()
    var
        Pub: Codeunit "PVH Pub";
    begin
        Start(60, false);
        Pub.Raise('before');
        Did(TryStaticFr());
        Pub.Raise('after');
        Assert.AreEqual('before;in;SUB;Q;Yes/;after;', Log.Get(), 'P7_F_r_static_plat_a');
    end;

    [Test]
    procedure P7_F_r_static_plat_a_next()
    var
        Pub: Codeunit "PVH Pub";
    begin
        Log.Start(60, false);
        Pub.Raise('next');
        Assert.AreEqual('next;', Log.Get(), 'P7_F_r_static_plat_a_next');
    end;

    [Test]
    [HandlerFunctions('HFrtest')]
    procedure P7_F_r_var_test_r()
    var
        P: Page "PVH F";
        Pub: Codeunit "PVH Pub";
    begin
        Start(61, true);
        Pub.Raise('before');
        Did(TryVarFr(P));
        Pub.Raise('after');
        Clear(P);
        Pub.Raise('cleared');
        Assert.AreEqual('before;in;SUB;Q;closed;SUB;Yes/FormCloseNotAllowed;after;SUB;cleared;SUB;', Log.Get(), 'P7_F_r_var_test_r');
    end;

    [Test]
    procedure P7_F_r_var_test_r_next()
    var
        Pub: Codeunit "PVH Pub";
    begin
        Log.Start(61, false);
        Pub.Raise('next');
        Assert.AreEqual('next;SUB;', Log.Get(), 'P7_F_r_var_test_r_next');
    end;

    [Test]
    [HandlerFunctions('HFrtest')]
    procedure P7_F_r_var_test_a()
    var
        P: Page "PVH F";
        Pub: Codeunit "PVH Pub";
    begin
        Start(62, false);
        Pub.Raise('before');
        Did(TryVarFr(P));
        Pub.Raise('after');
        Clear(P);
        Pub.Raise('cleared');
        Assert.AreEqual('before;in;SUB;Q;closed;SUB;Yes/;after;cleared;', Log.Get(), 'P7_F_r_var_test_a');
    end;

    [Test]
    procedure P7_F_r_var_test_a_next()
    var
        Pub: Codeunit "PVH Pub";
    begin
        Log.Start(62, false);
        Pub.Raise('next');
        Assert.AreEqual('next;', Log.Get(), 'P7_F_r_var_test_a_next');
    end;

    [Test]
    [HandlerFunctions('HFrplat')]
    procedure P7_F_r_var_plat_r()
    var
        P: Page "PVH F";
        Pub: Codeunit "PVH Pub";
    begin
        Start(63, true);
        Pub.Raise('before');
        Did(TryVarFr(P));
        Pub.Raise('after');
        Clear(P);
        Pub.Raise('cleared');
        Assert.AreEqual('before;in;SUB;Q;Yes/FormCloseNotAllowed;after;SUB;cleared;SUB;', Log.Get(), 'P7_F_r_var_plat_r');
    end;

    [Test]
    procedure P7_F_r_var_plat_r_next()
    var
        Pub: Codeunit "PVH Pub";
    begin
        Log.Start(63, false);
        Pub.Raise('next');
        Assert.AreEqual('next;SUB;', Log.Get(), 'P7_F_r_var_plat_r_next');
    end;

    [Test]
    [HandlerFunctions('HFrplat')]
    procedure P7_F_r_var_plat_a()
    var
        P: Page "PVH F";
        Pub: Codeunit "PVH Pub";
    begin
        Start(64, false);
        Pub.Raise('before');
        Did(TryVarFr(P));
        Pub.Raise('after');
        Clear(P);
        Pub.Raise('cleared');
        Assert.AreEqual('before;in;SUB;Q;Yes/;after;cleared;', Log.Get(), 'P7_F_r_var_plat_a');
    end;

    [Test]
    procedure P7_F_r_var_plat_a_next()
    var
        Pub: Codeunit "PVH Pub";
    begin
        Log.Start(64, false);
        Pub.Raise('next');
        Assert.AreEqual('next;', Log.Get(), 'P7_F_r_var_plat_a_next');
    end;

    [ModalPageHandler]
    procedure HCmtest(var P: TestPage "PVH C")
    var
        Pub: Codeunit "PVH Pub";
    begin
        Pub.Raise('in');
        P.Close();
        Pub.Raise('closed');
    end;

    [ModalPageHandler]
    procedure HCmplat(var P: TestPage "PVH C")
    var
        Pub: Codeunit "PVH Pub";
    begin
        Pub.Raise('in');
    end;

    [PageHandler]
    procedure HCrtest(var P: TestPage "PVH C")
    var
        Pub: Codeunit "PVH Pub";
    begin
        Pub.Raise('in');
        P.Close();
        Pub.Raise('closed');
    end;

    [PageHandler]
    procedure HCrplat(var P: TestPage "PVH C")
    var
        Pub: Codeunit "PVH Pub";
    begin
        Pub.Raise('in');
    end;

    [TryFunction]
    local procedure TryStaticCm()
    begin
        Page.RunModal(Page::"PVH C");
    end;

    [TryFunction]
    local procedure TryStaticCr()
    begin
        Page.Run(Page::"PVH C");
    end;

    [TryFunction]
    local procedure TryVarCm(var P: Page "PVH C")
    begin
        P.RunModal();
    end;

    [TryFunction]
    local procedure TryVarCr(var P: Page "PVH C")
    begin
        P.Run();
    end;

    [ModalPageHandler]
    procedure HLmtest(var P: TestPage "PVH L")
    var
        Pub: Codeunit "PVH Pub";
    begin
        Pub.Raise('in');
        P.Close();
        Pub.Raise('closed');
    end;

    [ModalPageHandler]
    procedure HLmplat(var P: TestPage "PVH L")
    var
        Pub: Codeunit "PVH Pub";
    begin
        Pub.Raise('in');
    end;

    [PageHandler]
    procedure HLrtest(var P: TestPage "PVH L")
    var
        Pub: Codeunit "PVH Pub";
    begin
        Pub.Raise('in');
        P.Close();
        Pub.Raise('closed');
    end;

    [PageHandler]
    procedure HLrplat(var P: TestPage "PVH L")
    var
        Pub: Codeunit "PVH Pub";
    begin
        Pub.Raise('in');
    end;

    [TryFunction]
    local procedure TryStaticLm()
    begin
        Page.RunModal(Page::"PVH L");
    end;

    [TryFunction]
    local procedure TryStaticLr()
    begin
        Page.Run(Page::"PVH L");
    end;

    [TryFunction]
    local procedure TryVarLm(var P: Page "PVH L")
    begin
        P.RunModal();
    end;

    [TryFunction]
    local procedure TryVarLr(var P: Page "PVH L")
    begin
        P.Run();
    end;

    [ModalPageHandler]
    procedure HDmtest(var P: TestPage "PVH D")
    var
        Pub: Codeunit "PVH Pub";
    begin
        Pub.Raise('in');
        P.Close();
        Pub.Raise('closed');
    end;

    [ModalPageHandler]
    procedure HDmplat(var P: TestPage "PVH D")
    var
        Pub: Codeunit "PVH Pub";
    begin
        Pub.Raise('in');
    end;

    [PageHandler]
    procedure HDrtest(var P: TestPage "PVH D")
    var
        Pub: Codeunit "PVH Pub";
    begin
        Pub.Raise('in');
        P.Close();
        Pub.Raise('closed');
    end;

    [PageHandler]
    procedure HDrplat(var P: TestPage "PVH D")
    var
        Pub: Codeunit "PVH Pub";
    begin
        Pub.Raise('in');
    end;

    [TryFunction]
    local procedure TryStaticDm()
    begin
        Page.RunModal(Page::"PVH D");
    end;

    [TryFunction]
    local procedure TryStaticDr()
    begin
        Page.Run(Page::"PVH D");
    end;

    [TryFunction]
    local procedure TryVarDm(var P: Page "PVH D")
    begin
        P.RunModal();
    end;

    [TryFunction]
    local procedure TryVarDr(var P: Page "PVH D")
    begin
        P.Run();
    end;

    [ModalPageHandler]
    procedure HFmtest(var P: TestPage "PVH F")
    var
        Pub: Codeunit "PVH Pub";
    begin
        Pub.Raise('in');
        P.Close();
        Pub.Raise('closed');
    end;

    [ModalPageHandler]
    procedure HFmplat(var P: TestPage "PVH F")
    var
        Pub: Codeunit "PVH Pub";
    begin
        Pub.Raise('in');
    end;

    [PageHandler]
    procedure HFrtest(var P: TestPage "PVH F")
    var
        Pub: Codeunit "PVH Pub";
    begin
        Pub.Raise('in');
        P.Close();
        Pub.Raise('closed');
    end;

    [PageHandler]
    procedure HFrplat(var P: TestPage "PVH F")
    var
        Pub: Codeunit "PVH Pub";
    begin
        Pub.Raise('in');
    end;

    [TryFunction]
    local procedure TryStaticFm()
    begin
        Page.RunModal(Page::"PVH F");
    end;

    [TryFunction]
    local procedure TryStaticFr()
    begin
        Page.Run(Page::"PVH F");
    end;

    [TryFunction]
    local procedure TryVarFm(var P: Page "PVH F")
    begin
        P.RunModal();
    end;

    [TryFunction]
    local procedure TryVarFr(var P: Page "PVH F")
    begin
        P.Run();
    end;
}
