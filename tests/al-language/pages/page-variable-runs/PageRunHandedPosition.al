// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/page/page-setrecord-method
// Scope: in-scope
// Fixtures used: Assert
//
// Probe: values measured on BC 28.5 with a standalone app. One test per cell, each asserting the whole log of the cell.
// Topic: the row a Card opens on when it is given a view, a record or both (al-runner issue 11561).
// BC versions: 27, 28, 29
// local object: the pages, their triggers and the log are the thing under test (standing rule 2).
// singleinstance-shared-on-purpose: every test resets the log (Seed calls Log.Start) before it uses it.

table 96272 "PVP Pos Row"
{
    fields { field(1; Id; Integer) { } field(2; Grp; Integer) { } }
    keys { key(PK; Id) { Clustered = true; } key(G; Grp) { } }
}
table 96273 "PVP Pos TRow"
{
    TableType = Temporary;
    fields { field(1; Id; Integer) { } field(2; Grp; Integer) { } }
    keys { key(PK; Id) { Clustered = true; } key(G; Grp) { } }
}
// The order by Grp is 3, 2, 0, 1: neither end of either key is the row with the blank key in both.
codeunit 96274 "PVP Pos Log"
{
    SingleInstance = true;
    var
        T: Text;
        Mv: Text;
        First: Integer;
    procedure Start(NewMove: Text; NewFirst: Integer)
    begin
        T := '';
        Mv := NewMove;
        First := NewFirst;
    end;
    procedure Add(S: Text) begin T += S + ';'; end;
    procedure Get(): Text begin exit(T); end;
    procedure Move(): Text begin exit(Mv); end;
    procedure FirstId(): Integer begin exit(First); end;
    procedure GrpOf(Id: Integer): Integer
    begin
        case Id of
            0: exit(25);
            1: exit(30);
            2: exit(20);
            3: exit(10);
        end;
    end;
    procedure Fill(var Row: Record "PVP Pos Row"; Id: Integer)
    begin
        Row.Id := Id;
        Row.Grp := GrpOf(Id);
    end;
    procedure Fill(var Row: Record "PVP Pos TRow"; Id: Integer)
    begin
        Row.Id := Id;
        Row.Grp := GrpOf(Id);
    end;
}
page 96275 "PVP Pos S"
{
    PageType = Card;
    SourceTable = "PVP Pos Row";
    layout { area(Content) { field(IdCtl; Rec.Id) { ApplicationArea = All; } } }
    trigger OnOpenPage()
    var
        Log: Codeunit "PVP Pos Log";
    begin
        Log.Add(StrSubstNo('open %1/%2', Rec.Id, Rec.Count()));
        case Log.Move() of
            'L': if Rec.FindLast() then;
            'F': if Rec.FindFirst() then;
        end;
        Log.Add(StrSubstNo('left %1', Rec.Id));
    end;
}
page 96276 "PVP Pos ST"
{
    PageType = Card;
    SourceTable = "PVP Pos Row";
    SourceTableTemporary = true;
    layout { area(Content) { field(IdCtl; Rec.Id) { ApplicationArea = All; } } }
    trigger OnOpenPage()
    var
        Log: Codeunit "PVP Pos Log";
        i: Integer;
    begin
        Log.Add(StrSubstNo('open %1/%2', Rec.Id, Rec.Count()));
        if Rec.IsEmpty() then
            for i := Log.FirstId() to 3 do begin
                Log.Fill(Rec, i);
                Rec.Insert();
            end;
        case Log.Move() of
            'L': if Rec.FindLast() then;
            'F': if Rec.FindFirst() then;
        end;
        Log.Add(StrSubstNo('left %1', Rec.Id));
    end;
}
page 96277 "PVP Pos TT"
{
    PageType = Card;
    SourceTable = "PVP Pos TRow";
    layout { area(Content) { field(IdCtl; Rec.Id) { ApplicationArea = All; } } }
    trigger OnOpenPage()
    var
        Log: Codeunit "PVP Pos Log";
        i: Integer;
    begin
        Log.Add(StrSubstNo('open %1/%2', Rec.Id, Rec.Count()));
        if Rec.IsEmpty() then
            for i := Log.FirstId() to 3 do begin
                Log.Fill(Rec, i);
                Rec.Insert();
            end;
        case Log.Move() of
            'L': if Rec.FindLast() then;
            'F': if Rec.FindFirst() then;
        end;
        Log.Add(StrSubstNo('left %1', Rec.Id));
    end;
}
// S: a stored source; ST: SourceTableTemporary; TT: a temporary table. Then the first Id (0: with a row on the blank key), what
// OnOpenPage does (L: FindLast, F: FindFirst, N: no find), what the page is given, and the runs (m: RunModal, r: Run, k: SetTableView).
codeunit 96278 "PVP Pos S Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;
    var
        Log: Codeunit "PVP Pos Log";
        Assert: Codeunit Assert;
    [Test]
    [HandlerFunctions('ModalH')]
    procedure S0L_v_mm()
    begin
        Variable(0, 'L', 'v', 'mm');
        Assert.AreEqual('open 0/4;left 3;shows 0;-;open 0/4;left 3;shows 0;-;', Log.Get(), 'S0L_v_mm');
    end;
    [Test]
    [HandlerFunctions('RunH')]
    procedure S0L_v_rr()
    begin
        Variable(0, 'L', 'v', 'rr');
        Assert.AreEqual('open 0/4;left 3;shows 0;-;open 0/4;left 3;shows 0;-;', Log.Get(), 'S0L_v_rr');
    end;
    [Test]
    [HandlerFunctions('ModalH')]
    procedure S0L_k_mm()
    begin
        Variable(0, 'L', 'k', 'mm');
        Assert.AreEqual('open 0/4;left 1;shows 0;-;open 0/4;left 1;shows 0;-;', Log.Get(), 'S0L_k_mm');
    end;
    [Test]
    [HandlerFunctions('RunH')]
    procedure S0L_k_rr()
    begin
        Variable(0, 'L', 'k', 'rr');
        Assert.AreEqual('open 0/4;left 1;shows 0;-;open 0/4;left 3;shows 0;-;', Log.Get(), 'S0L_k_rr');
    end;
    [Test]
    [HandlerFunctions('RunH')]
    procedure S0L_f_rr()
    begin
        Variable(0, 'L', 'f', 'rr');
        Assert.AreEqual('open 0/3;left 3;shows 1;-;open 0/4;left 3;shows 0;-;', Log.Get(), 'S0L_f_rr');
    end;
    [Test]
    [HandlerFunctions('ModalH')]
    procedure S0L_kf_mm()
    begin
        Variable(0, 'L', 'kf', 'mm');
        Assert.AreEqual('open 0/3;left 1;shows 3;-;open 3/3;left 1;shows 3;-;', Log.Get(), 'S0L_kf_mm');
    end;
    [Test]
    [HandlerFunctions('ModalH,RunH')]
    procedure S0L_v1_mr()
    begin
        Variable(0, 'L', 'v1', 'mr');
        Assert.AreEqual('open 1/4;left 3;shows 1;-;open 1/4;left 3;shows 1;-;', Log.Get(), 'S0L_v1_mr');
    end;
    [Test]
    [HandlerFunctions('ModalH')]
    procedure S0L_f1_mkm()
    begin
        Variable(0, 'L', 'f1', 'mkm');
        Assert.AreEqual('open 1/3;left 3;shows 1;-;open 1/4;left 1;shows 1;-;', Log.Get(), 'S0L_f1_mkm');
    end;
    [Test]
    [HandlerFunctions('ModalH')]
    procedure S0L_fb_mm()
    begin
        Variable(0, 'L', 'fb', 'mm');
        Assert.AreEqual('open 0/3;left 3;shows 1;-;open 1/3;left 3;shows 1;-;', Log.Get(), 'S0L_fb_mm');
    end;
    [Test]
    [HandlerFunctions('ModalH')]
    procedure S0L_rf1_mm()
    begin
        Variable(0, 'L', 'rf1', 'mm');
        Assert.AreEqual('open 1/4;left 3;shows 1;-;open 1/4;left 3;shows 1;-;', Log.Get(), 'S0L_rf1_mm');
    end;
    [Test]
    [HandlerFunctions('ModalH')]
    procedure S0L_s0_m()
    begin
        Static(0, 'L', 's0', 'm');
        Assert.AreEqual('open 0/4;left 3;shows 0;-;', Log.Get(), 'S0L_s0_m');
    end;
    [Test]
    [HandlerFunctions('ModalH')]
    procedure S0L_sf0_m()
    begin
        Static(0, 'L', 'sf0', 'm');
        Assert.AreEqual('open 0/3;left 3;shows 1;-;', Log.Get(), 'S0L_sf0_m');
    end;
    [Test]
    [HandlerFunctions('RunH')]
    procedure S0L_sg3_r()
    begin
        Static(0, 'L', 'sg3', 'r');
        Assert.AreEqual('open 3/2;left 2;shows 2;-;', Log.Get(), 'S0L_sg3_r');
    end;
    [Test]
    [HandlerFunctions('ModalH,RunH')]
    procedure S0N_vp_mr()
    begin
        Variable(0, 'N', 'vp', 'mr');
        Assert.AreEqual('open 0/4;left 0;shows 0;-;open 0/4;left 0;shows 0;-;', Log.Get(), 'S0N_vp_mr');
    end;
    [Test]
    [HandlerFunctions('ModalH,RunH')]
    procedure S0N_k_mr()
    begin
        Variable(0, 'N', 'k', 'mr');
        Assert.AreEqual('open 0/4;left 0;shows 0;-;open 0/4;left 0;shows 0;-;', Log.Get(), 'S0N_k_mr');
    end;
    [Test]
    [HandlerFunctions('ModalH')]
    procedure S0N_g_mm()
    begin
        Variable(0, 'N', 'g', 'mm');
        Assert.AreEqual('open 0/2;left 0;shows 1;-;open 1/2;left 1;shows 1;-;', Log.Get(), 'S0N_g_mm');
    end;
    [Test]
    [HandlerFunctions('RunH')]
    procedure S0N_v1_rr()
    begin
        Variable(0, 'N', 'v1', 'rr');
        Assert.AreEqual('open 1/4;left 1;shows 1;-;open 0/4;left 0;shows 0;-;', Log.Get(), 'S0N_v1_rr');
    end;
    [Test]
    [HandlerFunctions('ModalH')]
    procedure S0N_g3_mm()
    begin
        Variable(0, 'N', 'g3', 'mm');
        Assert.AreEqual('open 3/2;left 3;shows 2;-;open 2/2;left 2;shows 2;-;', Log.Get(), 'S0N_g3_mm');
    end;
    [Test]
    [HandlerFunctions('ModalH,RunH')]
    procedure S0N_fb_mr()
    begin
        Variable(0, 'N', 'fb', 'mr');
        Assert.AreEqual('open 0/3;left 0;shows 1;-;open 1/3;left 1;shows 1;-;', Log.Get(), 'S0N_fb_mr');
    end;
    [Test]
    [HandlerFunctions('RunH')]
    procedure S0N_r1f_rr()
    begin
        Variable(0, 'N', 'r1f', 'rr');
        Assert.AreEqual('open 1/3;left 1;shows 1;-;open 0/4;left 0;shows 0;-;', Log.Get(), 'S0N_r1f_rr');
    end;
    [Test]
    [HandlerFunctions('ModalH')]
    procedure S0N_s0_m()
    begin
        Static(0, 'N', 's0', 'm');
        Assert.AreEqual('open 0/4;left 0;shows 0;-;', Log.Get(), 'S0N_s0_m');
    end;
    [Test]
    [HandlerFunctions('RunH')]
    procedure S0N_sf1_r()
    begin
        Static(0, 'N', 'sf1', 'r');
        Assert.AreEqual('open 1/3;left 1;shows 1;-;', Log.Get(), 'S0N_sf1_r');
    end;
    [Test]
    [HandlerFunctions('ModalH')]
    procedure S0N_sg3_m()
    begin
        Static(0, 'N', 'sg3', 'm');
        Assert.AreEqual('open 3/2;left 3;shows 2;-;', Log.Get(), 'S0N_sg3_m');
    end;
    [Test]
    [HandlerFunctions('ModalH,RunH')]
    procedure S1L_v_mr()
    begin
        Variable(1, 'L', 'v', 'mr');
        Assert.AreEqual('open 0/3;left 3;shows 3;-;open 3/3;left 3;shows 3;-;', Log.Get(), 'S1L_v_mr');
    end;
    [Test]
    [HandlerFunctions('ModalH,RunH')]
    procedure S1L_vp_mr()
    begin
        Variable(1, 'L', 'vp', 'mr');
        Assert.AreEqual('open 0/3;left 3;shows 3;-;open 3/3;left 3;shows 3;-;', Log.Get(), 'S1L_vp_mr');
    end;
    [Test]
    [HandlerFunctions('ModalH')]
    procedure S1L_f_mm()
    begin
        Variable(1, 'L', 'f', 'mm');
        Assert.AreEqual('open 0/3;left 3;shows 3;-;open 3/3;left 3;shows 3;-;', Log.Get(), 'S1L_f_mm');
    end;
    [Test]
    [HandlerFunctions('ModalH')]
    procedure S1L_b_mm()
    begin
        Variable(1, 'L', 'b', 'mm');
        Assert.AreEqual('open 0/3;left 3;shows 3;-;open 3/3;left 3;shows 3;-;', Log.Get(), 'S1L_b_mm');
    end;
    [Test]
    [HandlerFunctions('ModalH,RunH')]
    procedure S1L_f1_mkr()
    begin
        Variable(1, 'L', 'f1', 'mkr');
        Assert.AreEqual('open 1/3;left 3;shows 1;-;open 1/3;left 1;shows 1;-;', Log.Get(), 'S1L_f1_mkr');
    end;
    [Test]
    [HandlerFunctions('ModalH,RunH')]
    procedure S1L_g3_mr()
    begin
        Variable(1, 'L', 'g3', 'mr');
        Assert.AreEqual('open 3/2;left 2;shows 2;-;open 2/2;left 2;shows 2;-;', Log.Get(), 'S1L_g3_mr');
    end;
    [Test]
    [HandlerFunctions('ModalH')]
    procedure S1L_k2_mm()
    begin
        Variable(1, 'L', 'k2', 'mm');
        Assert.AreEqual('open 2/3;left 1;shows 2;-;open 2/3;left 1;shows 2;-;', Log.Get(), 'S1L_k2_mm');
    end;
    [Test]
    [HandlerFunctions('RunH')]
    procedure S1L_rk2_rr()
    begin
        Variable(1, 'L', 'rk2', 'rr');
        Assert.AreEqual('open 2/3;left 3;shows 2;-;open 0/3;left 3;shows 3;-;', Log.Get(), 'S1L_rk2_rr');
    end;
    [Test]
    [HandlerFunctions('ModalH')]
    procedure S1L_sf0_m()
    begin
        Static(1, 'L', 'sf0', 'm');
        Assert.AreEqual('open 0/3;left 3;shows 3;-;', Log.Get(), 'S1L_sf0_m');
    end;
    [Test]
    [HandlerFunctions('ModalH')]
    procedure S1L_sf1_m()
    begin
        Static(1, 'L', 'sf1', 'm');
        Assert.AreEqual('open 1/3;left 3;shows 1;-;', Log.Get(), 'S1L_sf1_m');
    end;
    [Test]
    [HandlerFunctions('ModalH')]
    procedure S1L_sk2_m()
    begin
        Static(1, 'L', 'sk2', 'm');
        Assert.AreEqual('open 2/3;left 1;shows 2;-;', Log.Get(), 'S1L_sk2_m');
    end;
    [Test]
    [HandlerFunctions('ModalH')]
    procedure S1N_v_mkm()
    begin
        Variable(1, 'N', 'v', 'mkm');
        Assert.AreEqual('open 0/3;left 0;shows 1;-;open 1/3;left 1;shows 1;-;', Log.Get(), 'S1N_v_mkm');
    end;
    [Test]
    [HandlerFunctions('ModalH')]
    procedure S1N_k_mm()
    begin
        Variable(1, 'N', 'k', 'mm');
        Assert.AreEqual('open 0/3;left 0;shows 3;-;open 3/3;left 3;shows 3;-;', Log.Get(), 'S1N_k_mm');
    end;
    [Test]
    [HandlerFunctions('ModalH,RunH')]
    procedure S1N_f_mr()
    begin
        Variable(1, 'N', 'f', 'mr');
        Assert.AreEqual('open 0/3;left 0;shows 1;-;open 1/3;left 1;shows 1;-;', Log.Get(), 'S1N_f_mr');
    end;
    [Test]
    [HandlerFunctions('ModalH')]
    procedure S1N_kf_mm()
    begin
        Variable(1, 'N', 'kf', 'mm');
        Assert.AreEqual('open 0/3;left 0;shows 3;-;open 3/3;left 3;shows 3;-;', Log.Get(), 'S1N_kf_mm');
    end;
    [Test]
    [HandlerFunctions('ModalH,RunH')]
    procedure S1N_f1_mr()
    begin
        Variable(1, 'N', 'f1', 'mr');
        Assert.AreEqual('open 1/3;left 1;shows 1;-;open 1/3;left 1;shows 1;-;', Log.Get(), 'S1N_f1_mr');
    end;
    [Test]
    [HandlerFunctions('ModalH')]
    procedure S1N_fb_mm()
    begin
        Variable(1, 'N', 'fb', 'mm');
        Assert.AreEqual('open 0/3;left 0;shows 1;-;open 1/3;left 1;shows 1;-;', Log.Get(), 'S1N_fb_mm');
    end;
    [Test]
    [HandlerFunctions('RunH')]
    procedure S1N_k2_rr()
    begin
        Variable(1, 'N', 'k2', 'rr');
        Assert.AreEqual('open 2/3;left 2;shows 2;-;open 0/3;left 0;shows 1;-;', Log.Get(), 'S1N_k2_rr');
    end;
    [Test]
    [HandlerFunctions('RunH')]
    procedure S1N_rf1_rr()
    begin
        Variable(1, 'N', 'rf1', 'rr');
        Assert.AreEqual('open 1/3;left 1;shows 1;-;open 0/3;left 0;shows 1;-;', Log.Get(), 'S1N_rf1_rr');
    end;
    [Test]
    [HandlerFunctions('ModalH')]
    procedure S1N_sf0_m()
    begin
        Static(1, 'N', 'sf0', 'm');
        Assert.AreEqual('open 0/3;left 0;shows 1;-;', Log.Get(), 'S1N_sf0_m');
    end;
    [Test]
    [HandlerFunctions('ModalH')]
    procedure S1N_sg3_m()
    begin
        Static(1, 'N', 'sg3', 'm');
        Assert.AreEqual('open 3/2;left 3;shows 2;-;', Log.Get(), 'S1N_sg3_m');
    end;
    [Test]
    [HandlerFunctions('ModalH')]
    procedure S1N_sk2_m()
    begin
        Static(1, 'N', 'sk2', 'm');
        Assert.AreEqual('open 2/3;left 2;shows 2;-;', Log.Get(), 'S1N_sk2_m');
    end;
    local procedure Seed(FirstId: Integer; Move: Text)
    var
        Row: Record "PVP Pos Row";
        i: Integer;
    begin
        Row.DeleteAll();
        for i := FirstId to 3 do begin
            Log.Fill(Row, i);
            Row.Insert();
        end;
        Log.Start(Move, FirstId);
    end;
    local procedure Variable(FirstId: Integer; Move: Text; Given: Text; Runs: Text)
    var
        P: Page "PVP Pos S";
        Row: Record "PVP Pos Row";
        i: Integer;
    begin
        Seed(FirstId, Move);
        case Given of
            'v': P.SetTableView(Row);
            'vp': begin Log.Fill(Row, 2); P.SetTableView(Row); end;
            'k': begin Row.SetCurrentKey(Grp); P.SetTableView(Row); end;
            'f': begin Row.SetRange(Id, 1, 3); P.SetTableView(Row); end;
            'g': begin Row.SetRange(Id, 1, 2); P.SetTableView(Row); end;
            'kf': begin Row.SetCurrentKey(Grp); Row.SetRange(Id, 1, 3); P.SetTableView(Row); end;
            'b': P.SetRecord(Row);
            'v1': begin P.SetTableView(Row); Log.Fill(Row, 1); P.SetRecord(Row); end;
            'f1': begin Row.SetRange(Id, 1, 3); P.SetTableView(Row); Log.Fill(Row, 1); P.SetRecord(Row); end;
            'g3': begin Row.SetRange(Id, 1, 2); P.SetTableView(Row); Log.Fill(Row, 3); P.SetRecord(Row); end;
            'fb': begin Row.SetRange(Id, 1, 3); P.SetTableView(Row); P.SetRecord(Row); end;
            'k2': begin Row.SetCurrentKey(Grp); P.SetTableView(Row); Log.Fill(Row, 2); P.SetRecord(Row); end;
            'r1f': begin Log.Fill(Row, 1); P.SetRecord(Row); Row.SetRange(Id, 1, 3); P.SetTableView(Row); end;
            'rf1': begin Row.SetRange(Id, 1, 3); Log.Fill(Row, 1); P.SetRecord(Row); end;
            'rk2': begin Row.SetCurrentKey(Grp); Log.Fill(Row, 2); P.SetRecord(Row); end;
        end;
        for i := 1 to StrLen(Runs) do
            case CopyStr(Runs, i, 1) of
                'm': begin P.RunModal(); Log.Add('-'); end;
                'r': begin P.Run(); Log.Add('-'); end;
                'k': begin Clear(Row); Row.SetCurrentKey(Grp); P.SetTableView(Row); end;
            end;
    end;
    local procedure Static(FirstId: Integer; Move: Text; Given: Text; Runs: Text)
    var
        Row: Record "PVP Pos Row";
    begin
        Seed(FirstId, Move);
        case Given of
            'sf0': Row.SetRange(Id, 1, 3);
            'sf1': begin Row.SetRange(Id, 1, 3); Log.Fill(Row, 1); end;
            'sg3': begin Row.SetRange(Id, 1, 2); Log.Fill(Row, 3); end;
            'sk2': begin Row.SetCurrentKey(Grp); Log.Fill(Row, 2); end;
        end;
        if Runs = 'm' then
            Page.RunModal(Page::"PVP Pos S", Row)
        else
            Page.Run(Page::"PVP Pos S", Row);
        Log.Add('-');
    end;
    [ModalPageHandler]
    procedure ModalH(var P: TestPage "PVP Pos S")
    begin
        Log.Add('shows ' + P.IdCtl.Value());
    end;
    [PageHandler]
    procedure RunH(var P: TestPage "PVP Pos S")
    begin
        Log.Add('shows ' + P.IdCtl.Value());
    end;
}
// S: a stored source; ST: SourceTableTemporary; TT: a temporary table. Then the first Id (0: with a row on the blank key), what
// OnOpenPage does (L: FindLast, F: FindFirst, N: no find), what the page is given, and the runs (m: RunModal, r: Run, k: SetTableView).
codeunit 96279 "PVP Pos ST Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;
    var
        Log: Codeunit "PVP Pos Log";
        Assert: Codeunit Assert;
    [Test]
    [HandlerFunctions('ModalH,RunH')]
    procedure ST0L_v_mr()
    begin
        Variable(0, 'L', 'v', 'mr');
        Assert.AreEqual('open 0/0;left 3;shows 0;-;open 0/4;left 3;shows 0;-;', Log.Get(), 'ST0L_v_mr');
    end;
    [Test]
    [HandlerFunctions('ModalH,RunH')]
    procedure ST0L_v_mkr()
    begin
        Variable(0, 'L', 'v', 'mkr');
        Assert.AreEqual('open 0/0;left 3;shows 0;-;open 0/4;left 1;shows 0;-;', Log.Get(), 'ST0L_v_mkr');
    end;
    [Test]
    [HandlerFunctions('ModalH')]
    procedure ST0L_vp_mm()
    begin
        Variable(0, 'L', 'vp', 'mm');
        Assert.AreEqual('open 0/0;left 3;shows 0;-;open 0/4;left 3;shows 0;-;', Log.Get(), 'ST0L_vp_mm');
    end;
    [Test]
    [HandlerFunctions('ModalH')]
    procedure ST0L_f_mm()
    begin
        Variable(0, 'L', 'f', 'mm');
        Assert.AreEqual('open 0/0;left 3;shows 1;-;open 1/3;left 3;shows 1;-;', Log.Get(), 'ST0L_f_mm');
    end;
    [Test]
    [HandlerFunctions('ModalH')]
    procedure ST0L_g_mm()
    begin
        Variable(0, 'L', 'g', 'mm');
        Assert.AreEqual('open 0/0;left 2;shows 1;-;open 1/2;left 2;shows 1;-;', Log.Get(), 'ST0L_g_mm');
    end;
    [Test]
    [HandlerFunctions('ModalH')]
    procedure ST0L_b_mkm()
    begin
        Variable(0, 'L', 'b', 'mkm');
        Assert.AreEqual('open 0/0;left 3;shows 0;-;open 0/4;left 1;shows 0;-;', Log.Get(), 'ST0L_b_mkm');
    end;
    [Test]
    [HandlerFunctions('ModalH,RunH')]
    procedure ST0L_g3_mr()
    begin
        Variable(0, 'L', 'g3', 'mr');
        Assert.AreEqual('open 3/0;left 2;shows 2;-;open 2/2;left 2;shows 2;-;', Log.Get(), 'ST0L_g3_mr');
    end;
    [Test]
    [HandlerFunctions('ModalH')]
    procedure ST0L_k2_mm()
    begin
        Variable(0, 'L', 'k2', 'mm');
        Assert.AreEqual('open 2/0;left 1;shows 2;-;open 2/4;left 1;shows 2;-;', Log.Get(), 'ST0L_k2_mm');
    end;
    [Test]
    [HandlerFunctions('ModalH')]
    procedure ST0L_r1f_mm()
    begin
        Variable(0, 'L', 'r1f', 'mm');
        Assert.AreEqual('open 1/0;left 3;shows 1;-;open 1/3;left 3;shows 1;-;', Log.Get(), 'ST0L_r1f_mm');
    end;
    [Test]
    [HandlerFunctions('ModalH')]
    procedure ST0L_rk2_mm()
    begin
        Variable(0, 'L', 'rk2', 'mm');
        Assert.AreEqual('open 2/0;left 3;shows 2;-;open 2/4;left 3;shows 2;-;', Log.Get(), 'ST0L_rk2_mm');
    end;
    [Test]
    [HandlerFunctions('ModalH')]
    procedure ST0L_sf1_m()
    begin
        Static(0, 'L', 'sf1', 'm');
        Assert.AreEqual('open 1/3;left 3;shows 1;-;', Log.Get(), 'ST0L_sf1_m');
    end;
    [Test]
    [HandlerFunctions('ModalH')]
    procedure ST0L_sk2_m()
    begin
        Static(0, 'L', 'sk2', 'm');
        Assert.AreEqual('open 2/4;left 1;shows 2;-;', Log.Get(), 'ST0L_sk2_m');
    end;
    [Test]
    [HandlerFunctions('ModalH')]
    procedure ST0N_v_mkm()
    begin
        Variable(0, 'N', 'v', 'mkm');
        Assert.AreEqual('open 0/0;left 3;shows 0;-;open 0/4;left 0;shows 0;-;', Log.Get(), 'ST0N_v_mkm');
    end;
    [Test]
    [HandlerFunctions('ModalH,RunH')]
    procedure ST0N_f_mkr()
    begin
        Variable(0, 'N', 'f', 'mkr');
        Assert.AreEqual('open 0/0;left 3;shows 1;-;open 1/4;left 1;shows 1;-;', Log.Get(), 'ST0N_f_mkr');
    end;
    [Test]
    [HandlerFunctions('ModalH,RunH')]
    procedure ST0N_kf_mr()
    begin
        Variable(0, 'N', 'kf', 'mr');
        Assert.AreEqual('open 0/0;left 3;shows 1;-;open 1/3;left 1;shows 1;-;', Log.Get(), 'ST0N_kf_mr');
    end;
    [Test]
    [HandlerFunctions('ModalH')]
    procedure ST0N_b_mm()
    begin
        Variable(0, 'N', 'b', 'mm');
        Assert.AreEqual('open 0/0;left 3;shows 0;-;open 0/4;left 0;shows 0;-;', Log.Get(), 'ST0N_b_mm');
    end;
    [Test]
    [HandlerFunctions('ModalH,RunH')]
    procedure ST0N_f1_mr()
    begin
        Variable(0, 'N', 'f1', 'mr');
        Assert.AreEqual('open 1/0;left 3;shows 1;-;open 1/3;left 1;shows 1;-;', Log.Get(), 'ST0N_f1_mr');
    end;
    [Test]
    [HandlerFunctions('ModalH')]
    procedure ST0N_k2_mm()
    begin
        Variable(0, 'N', 'k2', 'mm');
        Assert.AreEqual('open 2/0;left 3;shows 2;-;open 2/4;left 2;shows 2;-;', Log.Get(), 'ST0N_k2_mm');
    end;
    [Test]
    [HandlerFunctions('ModalH,RunH')]
    procedure ST0N_rf1_mr()
    begin
        Variable(0, 'N', 'rf1', 'mr');
        Assert.AreEqual('open 1/0;left 3;shows 1;-;open 1/4;left 1;shows 1;-;', Log.Get(), 'ST0N_rf1_mr');
    end;
    [Test]
    [HandlerFunctions('ModalH')]
    procedure ST0N_rk2_mm()
    begin
        Variable(0, 'N', 'rk2', 'mm');
        Assert.AreEqual('open 2/0;left 3;shows 2;-;open 2/4;left 2;shows 2;-;', Log.Get(), 'ST0N_rk2_mm');
    end;
    [Test]
    [HandlerFunctions('ModalH')]
    procedure ST0N_sf0_m()
    begin
        Static(0, 'N', 'sf0', 'm');
        Assert.AreEqual('open 0/3;left 0;shows 1;-;', Log.Get(), 'ST0N_sf0_m');
    end;
    [Test]
    [HandlerFunctions('RunH')]
    procedure ST0N_sk2_r()
    begin
        Static(0, 'N', 'sk2', 'r');
        Assert.AreEqual('open 2/4;left 2;shows 2;-;', Log.Get(), 'ST0N_sk2_r');
    end;
    [Test]
    [HandlerFunctions('ModalH,RunH')]
    procedure ST1L_k_mr()
    begin
        Variable(1, 'L', 'k', 'mr');
        Assert.AreEqual('open 0/0;left 1;shows 1;-;open 1/3;left 1;shows 1;-;', Log.Get(), 'ST1L_k_mr');
    end;
    [Test]
    [HandlerFunctions('ModalH')]
    procedure ST1L_g_mm()
    begin
        Variable(1, 'L', 'g', 'mm');
        Assert.AreEqual('open 0/0;left 2;shows 2;-;open 2/2;left 2;shows 2;-;', Log.Get(), 'ST1L_g_mm');
    end;
    [Test]
    [HandlerFunctions('ModalH')]
    procedure ST1L_kf_mm()
    begin
        Variable(1, 'L', 'kf', 'mm');
        Assert.AreEqual('open 0/0;left 1;shows 1;-;open 1/3;left 1;shows 1;-;', Log.Get(), 'ST1L_kf_mm');
    end;
    [Test]
    [HandlerFunctions('ModalH')]
    procedure ST1L_v1_mkm()
    begin
        Variable(1, 'L', 'v1', 'mkm');
        Assert.AreEqual('open 1/0;left 3;shows 1;-;open 1/3;left 1;shows 1;-;', Log.Get(), 'ST1L_v1_mkm');
    end;
    [Test]
    [HandlerFunctions('ModalH')]
    procedure ST1L_fb_mm()
    begin
        Variable(1, 'L', 'fb', 'mm');
        Assert.AreEqual('open 0/0;left 3;shows 3;-;open 3/3;left 3;shows 3;-;', Log.Get(), 'ST1L_fb_mm');
    end;
    [Test]
    [HandlerFunctions('RunH')]
    procedure ST1L_r1f_rr()
    begin
        Variable(1, 'L', 'r1f', 'rr');
        Assert.AreEqual('open 1/0;left 3;shows 3;-;open 0/0;left 3;shows 3;-;', Log.Get(), 'ST1L_r1f_rr');
    end;
    [Test]
    [HandlerFunctions('ModalH')]
    procedure ST1L_rf1_mm()
    begin
        Variable(1, 'L', 'rf1', 'mm');
        Assert.AreEqual('open 1/0;left 3;shows 1;-;open 1/3;left 3;shows 1;-;', Log.Get(), 'ST1L_rf1_mm');
    end;
    [Test]
    [HandlerFunctions('ModalH')]
    procedure ST1L_s0_m()
    begin
        Static(1, 'L', 's0', 'm');
        Assert.AreEqual('open 0/3;left 3;shows 3;-;', Log.Get(), 'ST1L_s0_m');
    end;
    [Test]
    [HandlerFunctions('ModalH')]
    procedure ST1L_sg3_m()
    begin
        Static(1, 'L', 'sg3', 'm');
        Assert.AreEqual('open 3/2;left 2;shows 2;-;', Log.Get(), 'ST1L_sg3_m');
    end;
    [Test]
    [HandlerFunctions('ModalH,RunH')]
    procedure ST1N_vp_mr()
    begin
        Variable(1, 'N', 'vp', 'mr');
        Assert.AreEqual('open 0/0;left 3;shows 3;-;open 3/3;left 3;shows 3;-;', Log.Get(), 'ST1N_vp_mr');
    end;
    [Test]
    [HandlerFunctions('ModalH')]
    procedure ST1N_g_mm()
    begin
        Variable(1, 'N', 'g', 'mm');
        Assert.AreEqual('open 0/0;left 3;shows 2;-;open 2/2;left 2;shows 2;-;', Log.Get(), 'ST1N_g_mm');
    end;
    [Test]
    [HandlerFunctions('ModalH')]
    procedure ST1N_b_mkm()
    begin
        Variable(1, 'N', 'b', 'mkm');
        Assert.AreEqual('open 0/0;left 3;shows 3;-;open 3/3;left 3;shows 3;-;', Log.Get(), 'ST1N_b_mkm');
    end;
    [Test]
    [HandlerFunctions('ModalH')]
    procedure ST1N_v1_mm()
    begin
        Variable(1, 'N', 'v1', 'mm');
        Assert.AreEqual('open 1/0;left 3;shows 1;-;open 1/3;left 1;shows 1;-;', Log.Get(), 'ST1N_v1_mm');
    end;
    [Test]
    [HandlerFunctions('ModalH')]
    procedure ST1N_g3_mm()
    begin
        Variable(1, 'N', 'g3', 'mm');
        Assert.AreEqual('open 3/0;left 3;shows 2;-;open 2/2;left 2;shows 2;-;', Log.Get(), 'ST1N_g3_mm');
    end;
    [Test]
    [HandlerFunctions('ModalH')]
    procedure ST1N_r1f_mm()
    begin
        Variable(1, 'N', 'r1f', 'mm');
        Assert.AreEqual('open 1/0;left 3;shows 1;-;open 1/3;left 1;shows 1;-;', Log.Get(), 'ST1N_r1f_mm');
    end;
    [Test]
    [HandlerFunctions('ModalH,RunH')]
    procedure ST1N_rk2_mr()
    begin
        Variable(1, 'N', 'rk2', 'mr');
        Assert.AreEqual('open 2/0;left 3;shows 2;-;open 2/3;left 2;shows 2;-;', Log.Get(), 'ST1N_rk2_mr');
    end;
    [Test]
    [HandlerFunctions('ModalH')]
    procedure ST1N_s0_m()
    begin
        Static(1, 'N', 's0', 'm');
        Assert.AreEqual('open 0/3;left 0;shows 1;-;', Log.Get(), 'ST1N_s0_m');
    end;
    [Test]
    [HandlerFunctions('ModalH')]
    procedure ST1N_sf1_m()
    begin
        Static(1, 'N', 'sf1', 'm');
        Assert.AreEqual('open 1/3;left 1;shows 1;-;', Log.Get(), 'ST1N_sf1_m');
    end;
    local procedure Seed(FirstId: Integer; Move: Text)
    var
        Row: Record "PVP Pos Row";
        i: Integer;
    begin
        Row.DeleteAll();
        for i := FirstId to 3 do begin
            Log.Fill(Row, i);
            Row.Insert();
        end;
        Log.Start(Move, FirstId);
    end;
    local procedure Variable(FirstId: Integer; Move: Text; Given: Text; Runs: Text)
    var
        P: Page "PVP Pos ST";
        Row: Record "PVP Pos Row";
        i: Integer;
    begin
        Seed(FirstId, Move);
        case Given of
            'v': P.SetTableView(Row);
            'vp': begin Log.Fill(Row, 2); P.SetTableView(Row); end;
            'k': begin Row.SetCurrentKey(Grp); P.SetTableView(Row); end;
            'f': begin Row.SetRange(Id, 1, 3); P.SetTableView(Row); end;
            'g': begin Row.SetRange(Id, 1, 2); P.SetTableView(Row); end;
            'kf': begin Row.SetCurrentKey(Grp); Row.SetRange(Id, 1, 3); P.SetTableView(Row); end;
            'b': P.SetRecord(Row);
            'v1': begin P.SetTableView(Row); Log.Fill(Row, 1); P.SetRecord(Row); end;
            'f1': begin Row.SetRange(Id, 1, 3); P.SetTableView(Row); Log.Fill(Row, 1); P.SetRecord(Row); end;
            'g3': begin Row.SetRange(Id, 1, 2); P.SetTableView(Row); Log.Fill(Row, 3); P.SetRecord(Row); end;
            'fb': begin Row.SetRange(Id, 1, 3); P.SetTableView(Row); P.SetRecord(Row); end;
            'k2': begin Row.SetCurrentKey(Grp); P.SetTableView(Row); Log.Fill(Row, 2); P.SetRecord(Row); end;
            'r1f': begin Log.Fill(Row, 1); P.SetRecord(Row); Row.SetRange(Id, 1, 3); P.SetTableView(Row); end;
            'rf1': begin Row.SetRange(Id, 1, 3); Log.Fill(Row, 1); P.SetRecord(Row); end;
            'rk2': begin Row.SetCurrentKey(Grp); Log.Fill(Row, 2); P.SetRecord(Row); end;
        end;
        for i := 1 to StrLen(Runs) do
            case CopyStr(Runs, i, 1) of
                'm': begin P.RunModal(); Log.Add('-'); end;
                'r': begin P.Run(); Log.Add('-'); end;
                'k': begin Clear(Row); Row.SetCurrentKey(Grp); P.SetTableView(Row); end;
            end;
    end;
    local procedure Static(FirstId: Integer; Move: Text; Given: Text; Runs: Text)
    var
        Row: Record "PVP Pos Row";
    begin
        Seed(FirstId, Move);
        case Given of
            'sf0': Row.SetRange(Id, 1, 3);
            'sf1': begin Row.SetRange(Id, 1, 3); Log.Fill(Row, 1); end;
            'sg3': begin Row.SetRange(Id, 1, 2); Log.Fill(Row, 3); end;
            'sk2': begin Row.SetCurrentKey(Grp); Log.Fill(Row, 2); end;
        end;
        if Runs = 'm' then
            Page.RunModal(Page::"PVP Pos ST", Row)
        else
            Page.Run(Page::"PVP Pos ST", Row);
        Log.Add('-');
    end;
    [ModalPageHandler]
    procedure ModalH(var P: TestPage "PVP Pos ST")
    begin
        Log.Add('shows ' + P.IdCtl.Value());
    end;
    [PageHandler]
    procedure RunH(var P: TestPage "PVP Pos ST")
    begin
        Log.Add('shows ' + P.IdCtl.Value());
    end;
}
// S: a stored source; ST: SourceTableTemporary; TT: a temporary table. Then the first Id (0: with a row on the blank key), what
// OnOpenPage does (L: FindLast, F: FindFirst, N: no find), what the page is given, and the runs (m: RunModal, r: Run, k: SetTableView).
codeunit 96280 "PVP Pos TT Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;
    var
        Log: Codeunit "PVP Pos Log";
        Assert: Codeunit Assert;
    [Test]
    [HandlerFunctions('ModalH')]
    procedure TT1L_v_mm()
    begin
        Variable(1, 'L', 'v', 'mm');
        Assert.AreEqual('open 0/0;left 3;shows 3;-;open 3/3;left 3;shows 3;-;', Log.Get(), 'TT1L_v_mm');
    end;
    [Test]
    [HandlerFunctions('ModalH,RunH')]
    procedure TT1L_g_mr()
    begin
        Variable(1, 'L', 'g', 'mr');
        Assert.AreEqual('open 0/0;left 2;shows 2;-;open 2/2;left 2;shows 2;-;', Log.Get(), 'TT1L_g_mr');
    end;
    [Test]
    [HandlerFunctions('ModalH')]
    procedure TT1L_f1_mm()
    begin
        Variable(1, 'L', 'f1', 'mm');
        Assert.AreEqual('open 1/0;left 3;shows 1;-;open 1/3;left 3;shows 1;-;', Log.Get(), 'TT1L_f1_mm');
    end;
    [Test]
    [HandlerFunctions('RunH')]
    procedure TT1L_r1f_rr()
    begin
        Variable(1, 'L', 'r1f', 'rr');
        Assert.AreEqual('open 1/0;left 3;shows 3;-;open 0/0;left 3;shows 3;-;', Log.Get(), 'TT1L_r1f_rr');
    end;
    local procedure Seed(FirstId: Integer; Move: Text)
    var
        Row: Record "PVP Pos Row";
        i: Integer;
    begin
        Row.DeleteAll();
        for i := FirstId to 3 do begin
            Log.Fill(Row, i);
            Row.Insert();
        end;
        Log.Start(Move, FirstId);
    end;
    local procedure Variable(FirstId: Integer; Move: Text; Given: Text; Runs: Text)
    var
        P: Page "PVP Pos TT";
        Row: Record "PVP Pos TRow";
        i: Integer;
    begin
        Seed(FirstId, Move);
        case Given of
            'v': P.SetTableView(Row);
            'g': begin Row.SetRange(Id, 1, 2); P.SetTableView(Row); end;
            'f1': begin Row.SetRange(Id, 1, 3); P.SetTableView(Row); Log.Fill(Row, 1); P.SetRecord(Row); end;
            'r1f': begin Log.Fill(Row, 1); P.SetRecord(Row); Row.SetRange(Id, 1, 3); P.SetTableView(Row); end;
        end;
        for i := 1 to StrLen(Runs) do
            case CopyStr(Runs, i, 1) of
                'm': begin P.RunModal(); Log.Add('-'); end;
                'r': begin P.Run(); Log.Add('-'); end;
                'k': begin Clear(Row); Row.SetCurrentKey(Grp); P.SetTableView(Row); end;
            end;
    end;
    local procedure Static(FirstId: Integer; Move: Text; Given: Text; Runs: Text)
    var
        Row: Record "PVP Pos TRow";
    begin
        Seed(FirstId, Move);
        case Given of
        end;
        if Runs = 'm' then
            Page.RunModal(Page::"PVP Pos TT", Row)
        else
            Page.Run(Page::"PVP Pos TT", Row);
        Log.Add('-');
    end;
    [ModalPageHandler]
    procedure ModalH(var P: TestPage "PVP Pos TT")
    begin
        Log.Add('shows ' + P.IdCtl.Value());
    end;
    [PageHandler]
    procedure RunH(var P: TestPage "PVP Pos TT")
    begin
        Log.Add('shows ' + P.IdCtl.Value());
    end;
}
