// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/page/page-setrecord-method
// Scope: in-scope
// Fixtures used: Assert
//
// Probe: values measured on BC 28.5 with a standalone app. One test per cell, each asserting the whole log of the cell.
// Topic: the row a Card opens on when it is given a record and its OnOpenPage moves Rec (al-runner issue 11561).
// BC versions: 27, 28, 29
// local object: the pages, their triggers and the log are the thing under test (standing rule 2).
// singleinstance-shared-on-purpose: every test resets the log before it uses it.

table 96263 "PVH Card Row"
{
    fields { field(1; Id; Integer) { } }
    keys { key(PK; Id) { Clustered = true; } }
}
table 96264 "PVH Card TRow"
{
    TableType = Temporary;
    fields { field(1; Id; Integer) { } }
    keys { key(PK; Id) { Clustered = true; } }
}
codeunit 96265 "PVH Card Log"
{
    SingleInstance = true;
    var
        T: Text;
    procedure Start() begin T := ''; end;
    procedure Add(S: Text) begin T += S + ';'; end;
    procedure Get(): Text begin exit(T); end;
}
page 96266 "PVH Card ST"
{
    PageType = Card;
    SourceTable = "PVH Card Row";
    SourceTableTemporary = true;
    layout { area(Content) { field(IdCtl; Rec.Id) { ApplicationArea = All; } } }
    trigger OnOpenPage()
    var
        Log: Codeunit "PVH Card Log";
        i: Integer;
    begin
        Log.Add(StrSubstNo('open %1/%2', Rec.Id, Rec.Count()));
        if Rec.IsEmpty() then
            for i := 1 to 3 do begin
                Rec.Id := i;
                Rec.Insert();
            end;
        Log.Add(StrSubstNo('left %1', Rec.Id));
    end;
}
codeunit 96269 "PVH Handed ST Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;
    var
        Log: Codeunit "PVH Card Log";
        Assert: Codeunit Assert;
    local procedure Seed()
    var
        Row: Record "PVH Card Row";
        i: Integer;
    begin
        Row.DeleteAll();
        for i := 1 to 3 do begin
            Row.Id := i;
            Row.Insert();
        end;
        Log.Start();
    end;
    [Test]
    [HandlerFunctions('MST,RST')]
    procedure ST_g0_m()
    var
        P: Page "PVH Card ST";
        Row: Record "PVH Card Row";
    begin
        Seed();
        P.RunModal();
        Log.Add('-');
        Assert.AreEqual('open 0/0;left 3;shows 3;-;', Log.Get(), 'ST_g0_m');
    end;
    [Test]
    [HandlerFunctions('MST,RST')]
    procedure ST_g0_r()
    var
        P: Page "PVH Card ST";
        Row: Record "PVH Card Row";
    begin
        Seed();
        P.Run();
        Log.Add('-');
        Assert.AreEqual('open 0/0;left 3;shows 3;-;', Log.Get(), 'ST_g0_r');
    end;
    [Test]
    [HandlerFunctions('MST,RST')]
    procedure ST_g0_mm()
    var
        P: Page "PVH Card ST";
        Row: Record "PVH Card Row";
    begin
        Seed();
        P.RunModal();
        Log.Add('-');
        P.RunModal();
        Log.Add('-');
        Assert.AreEqual('open 0/0;left 3;shows 3;-;open 3/3;left 3;shows 3;-;', Log.Get(), 'ST_g0_mm');
    end;
    [Test]
    [HandlerFunctions('MST,RST')]
    procedure ST_g0_mr()
    var
        P: Page "PVH Card ST";
        Row: Record "PVH Card Row";
    begin
        Seed();
        P.RunModal();
        Log.Add('-');
        P.Run();
        Log.Add('-');
        Assert.AreEqual('open 0/0;left 3;shows 3;-;open 3/3;left 3;shows 3;-;', Log.Get(), 'ST_g0_mr');
    end;
    [Test]
    [HandlerFunctions('MST,RST')]
    procedure ST_g0_rr()
    var
        P: Page "PVH Card ST";
        Row: Record "PVH Card Row";
    begin
        Seed();
        P.Run();
        Log.Add('-');
        P.Run();
        Log.Add('-');
        Assert.AreEqual('open 0/0;left 3;shows 3;-;open 0/0;left 3;shows 3;-;', Log.Get(), 'ST_g0_rr');
    end;
    [Test]
    [HandlerFunctions('MST,RST')]
    procedure ST_g1_m()
    var
        P: Page "PVH Card ST";
        Row: Record "PVH Card Row";
    begin
        Seed();
        Row.Id := 1;
        P.SetRecord(Row);
        P.RunModal();
        Log.Add('-');
        Assert.AreEqual('open 1/0;left 3;shows 1;-;', Log.Get(), 'ST_g1_m');
    end;
    [Test]
    [HandlerFunctions('MST,RST')]
    procedure ST_g1_r()
    var
        P: Page "PVH Card ST";
        Row: Record "PVH Card Row";
    begin
        Seed();
        Row.Id := 1;
        P.SetRecord(Row);
        P.Run();
        Log.Add('-');
        Assert.AreEqual('open 1/0;left 3;shows 3;-;', Log.Get(), 'ST_g1_r');
    end;
    [Test]
    [HandlerFunctions('MST,RST')]
    procedure ST_g1_mm()
    var
        P: Page "PVH Card ST";
        Row: Record "PVH Card Row";
    begin
        Seed();
        Row.Id := 1;
        P.SetRecord(Row);
        P.RunModal();
        Log.Add('-');
        P.RunModal();
        Log.Add('-');
        Assert.AreEqual('open 1/0;left 3;shows 1;-;open 1/3;left 1;shows 1;-;', Log.Get(), 'ST_g1_mm');
    end;
    [Test]
    [HandlerFunctions('MST,RST')]
    procedure ST_g1_mr()
    var
        P: Page "PVH Card ST";
        Row: Record "PVH Card Row";
    begin
        Seed();
        Row.Id := 1;
        P.SetRecord(Row);
        P.RunModal();
        Log.Add('-');
        P.Run();
        Log.Add('-');
        Assert.AreEqual('open 1/0;left 3;shows 1;-;open 1/3;left 1;shows 1;-;', Log.Get(), 'ST_g1_mr');
    end;
    [Test]
    [HandlerFunctions('MST,RST')]
    procedure ST_g1_rr()
    var
        P: Page "PVH Card ST";
        Row: Record "PVH Card Row";
    begin
        Seed();
        Row.Id := 1;
        P.SetRecord(Row);
        P.Run();
        Log.Add('-');
        P.Run();
        Log.Add('-');
        Assert.AreEqual('open 1/0;left 3;shows 3;-;open 0/0;left 3;shows 3;-;', Log.Get(), 'ST_g1_rr');
    end;
    [Test]
    [HandlerFunctions('MST,RST')]
    procedure ST_g2_m()
    var
        P: Page "PVH Card ST";
        Row: Record "PVH Card Row";
    begin
        Seed();
        Row.Id := 2;
        P.SetRecord(Row);
        P.RunModal();
        Log.Add('-');
        Assert.AreEqual('open 2/0;left 3;shows 2;-;', Log.Get(), 'ST_g2_m');
    end;
    [Test]
    [HandlerFunctions('MST,RST')]
    procedure ST_g2_r()
    var
        P: Page "PVH Card ST";
        Row: Record "PVH Card Row";
    begin
        Seed();
        Row.Id := 2;
        P.SetRecord(Row);
        P.Run();
        Log.Add('-');
        Assert.AreEqual('open 2/0;left 3;shows 3;-;', Log.Get(), 'ST_g2_r');
    end;
    [Test]
    [HandlerFunctions('MST,RST')]
    procedure ST_g2_mm()
    var
        P: Page "PVH Card ST";
        Row: Record "PVH Card Row";
    begin
        Seed();
        Row.Id := 2;
        P.SetRecord(Row);
        P.RunModal();
        Log.Add('-');
        P.RunModal();
        Log.Add('-');
        Assert.AreEqual('open 2/0;left 3;shows 2;-;open 2/3;left 2;shows 2;-;', Log.Get(), 'ST_g2_mm');
    end;
    [Test]
    [HandlerFunctions('MST,RST')]
    procedure ST_g9_m()
    var
        P: Page "PVH Card ST";
        Row: Record "PVH Card Row";
    begin
        Seed();
        Row.Id := 9;
        P.SetRecord(Row);
        P.RunModal();
        Log.Add('-');
        Assert.AreEqual('open 9/0;left 3;shows 3;-;', Log.Get(), 'ST_g9_m');
    end;
    [Test]
    [HandlerFunctions('MST,RST')]
    procedure ST_g9_r()
    var
        P: Page "PVH Card ST";
        Row: Record "PVH Card Row";
    begin
        Seed();
        Row.Id := 9;
        P.SetRecord(Row);
        P.Run();
        Log.Add('-');
        Assert.AreEqual('open 9/0;left 3;shows 3;-;', Log.Get(), 'ST_g9_r');
    end;
    [Test]
    [HandlerFunctions('MST,RST')]
    procedure ST_g9_mm()
    var
        P: Page "PVH Card ST";
        Row: Record "PVH Card Row";
    begin
        Seed();
        Row.Id := 9;
        P.SetRecord(Row);
        P.RunModal();
        Log.Add('-');
        P.RunModal();
        Log.Add('-');
        Assert.AreEqual('open 9/0;left 3;shows 3;-;open 3/3;left 3;shows 3;-;', Log.Get(), 'ST_g9_mm');
    end;
    [Test]
    [HandlerFunctions('MST,RST')]
    procedure ST_static1_m()
    var
        P: Page "PVH Card ST";
        Row: Record "PVH Card Row";
    begin
        Seed();
        Row.Id := 1;
        Page.RunModal(Page::"PVH Card ST", Row);
        Log.Add('-');
        Assert.AreEqual('open 1/3;left 1;shows 1;-;', Log.Get(), 'ST_static1_m');
    end;
    [Test]
    [HandlerFunctions('MST,RST')]
    procedure ST_static1_r()
    var
        P: Page "PVH Card ST";
        Row: Record "PVH Card Row";
    begin
        Seed();
        Row.Id := 1;
        Page.Run(Page::"PVH Card ST", Row);
        Log.Add('-');
        Assert.AreEqual('open 1/3;left 1;shows 1;-;', Log.Get(), 'ST_static1_r');
    end;
    [Test]
    [HandlerFunctions('MST,RST')]
    procedure ST_static2_m()
    var
        P: Page "PVH Card ST";
        Row: Record "PVH Card Row";
    begin
        Seed();
        Row.Id := 2;
        Page.RunModal(Page::"PVH Card ST", Row);
        Log.Add('-');
        Assert.AreEqual('open 2/3;left 2;shows 2;-;', Log.Get(), 'ST_static2_m');
    end;
    [Test]
    [HandlerFunctions('MST,RST')]
    procedure ST_static2_r()
    var
        P: Page "PVH Card ST";
        Row: Record "PVH Card Row";
    begin
        Seed();
        Row.Id := 2;
        Page.Run(Page::"PVH Card ST", Row);
        Log.Add('-');
        Assert.AreEqual('open 2/3;left 2;shows 2;-;', Log.Get(), 'ST_static2_r');
    end;
    [ModalPageHandler]
    procedure MST(var P: TestPage "PVH Card ST")
    begin
        Log.Add('shows ' + P.IdCtl.Value());
    end;
    [PageHandler]
    procedure RST(var P: TestPage "PVH Card ST")
    begin
        Log.Add('shows ' + P.IdCtl.Value());
    end;
}
page 96267 "PVH Card TT"
{
    PageType = Card;
    SourceTable = "PVH Card TRow";
    layout { area(Content) { field(IdCtl; Rec.Id) { ApplicationArea = All; } } }
    trigger OnOpenPage()
    var
        Log: Codeunit "PVH Card Log";
        i: Integer;
    begin
        Log.Add(StrSubstNo('open %1/%2', Rec.Id, Rec.Count()));
        if Rec.IsEmpty() then
            for i := 1 to 3 do begin
                Rec.Id := i;
                Rec.Insert();
            end;
        Log.Add(StrSubstNo('left %1', Rec.Id));
    end;
}
codeunit 96270 "PVH Handed TT Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;
    var
        Log: Codeunit "PVH Card Log";
        Assert: Codeunit Assert;
    local procedure Seed()
    var
        Row: Record "PVH Card Row";
        i: Integer;
    begin
        Row.DeleteAll();
        for i := 1 to 3 do begin
            Row.Id := i;
            Row.Insert();
        end;
        Log.Start();
    end;
    [Test]
    [HandlerFunctions('MTT,RTT')]
    procedure TT_g0_m()
    var
        P: Page "PVH Card TT";
        Row: Record "PVH Card TRow";
    begin
        Seed();
        P.RunModal();
        Log.Add('-');
        Assert.AreEqual('open 0/0;left 3;shows 3;-;', Log.Get(), 'TT_g0_m');
    end;
    [Test]
    [HandlerFunctions('MTT,RTT')]
    procedure TT_g0_r()
    var
        P: Page "PVH Card TT";
        Row: Record "PVH Card TRow";
    begin
        Seed();
        P.Run();
        Log.Add('-');
        Assert.AreEqual('open 0/0;left 3;shows 3;-;', Log.Get(), 'TT_g0_r');
    end;
    [Test]
    [HandlerFunctions('MTT,RTT')]
    procedure TT_g0_mm()
    var
        P: Page "PVH Card TT";
        Row: Record "PVH Card TRow";
    begin
        Seed();
        P.RunModal();
        Log.Add('-');
        P.RunModal();
        Log.Add('-');
        Assert.AreEqual('open 0/0;left 3;shows 3;-;open 3/3;left 3;shows 3;-;', Log.Get(), 'TT_g0_mm');
    end;
    [Test]
    [HandlerFunctions('MTT,RTT')]
    procedure TT_g0_mr()
    var
        P: Page "PVH Card TT";
        Row: Record "PVH Card TRow";
    begin
        Seed();
        P.RunModal();
        Log.Add('-');
        P.Run();
        Log.Add('-');
        Assert.AreEqual('open 0/0;left 3;shows 3;-;open 3/3;left 3;shows 3;-;', Log.Get(), 'TT_g0_mr');
    end;
    [Test]
    [HandlerFunctions('MTT,RTT')]
    procedure TT_g0_rr()
    var
        P: Page "PVH Card TT";
        Row: Record "PVH Card TRow";
    begin
        Seed();
        P.Run();
        Log.Add('-');
        P.Run();
        Log.Add('-');
        Assert.AreEqual('open 0/0;left 3;shows 3;-;open 0/0;left 3;shows 3;-;', Log.Get(), 'TT_g0_rr');
    end;
    [Test]
    [HandlerFunctions('MTT,RTT')]
    procedure TT_g1_m()
    var
        P: Page "PVH Card TT";
        Row: Record "PVH Card TRow";
    begin
        Seed();
        Row.Id := 1;
        P.SetRecord(Row);
        P.RunModal();
        Log.Add('-');
        Assert.AreEqual('open 1/0;left 3;shows 1;-;', Log.Get(), 'TT_g1_m');
    end;
    [Test]
    [HandlerFunctions('MTT,RTT')]
    procedure TT_g1_r()
    var
        P: Page "PVH Card TT";
        Row: Record "PVH Card TRow";
    begin
        Seed();
        Row.Id := 1;
        P.SetRecord(Row);
        P.Run();
        Log.Add('-');
        Assert.AreEqual('open 1/0;left 3;shows 3;-;', Log.Get(), 'TT_g1_r');
    end;
    [Test]
    [HandlerFunctions('MTT,RTT')]
    procedure TT_g1_mm()
    var
        P: Page "PVH Card TT";
        Row: Record "PVH Card TRow";
    begin
        Seed();
        Row.Id := 1;
        P.SetRecord(Row);
        P.RunModal();
        Log.Add('-');
        P.RunModal();
        Log.Add('-');
        Assert.AreEqual('open 1/0;left 3;shows 1;-;open 1/3;left 1;shows 1;-;', Log.Get(), 'TT_g1_mm');
    end;
    [Test]
    [HandlerFunctions('MTT,RTT')]
    procedure TT_g1_mr()
    var
        P: Page "PVH Card TT";
        Row: Record "PVH Card TRow";
    begin
        Seed();
        Row.Id := 1;
        P.SetRecord(Row);
        P.RunModal();
        Log.Add('-');
        P.Run();
        Log.Add('-');
        Assert.AreEqual('open 1/0;left 3;shows 1;-;open 1/3;left 1;shows 1;-;', Log.Get(), 'TT_g1_mr');
    end;
    [Test]
    [HandlerFunctions('MTT,RTT')]
    procedure TT_g1_rr()
    var
        P: Page "PVH Card TT";
        Row: Record "PVH Card TRow";
    begin
        Seed();
        Row.Id := 1;
        P.SetRecord(Row);
        P.Run();
        Log.Add('-');
        P.Run();
        Log.Add('-');
        Assert.AreEqual('open 1/0;left 3;shows 3;-;open 0/0;left 3;shows 3;-;', Log.Get(), 'TT_g1_rr');
    end;
    [Test]
    [HandlerFunctions('MTT,RTT')]
    procedure TT_g2_m()
    var
        P: Page "PVH Card TT";
        Row: Record "PVH Card TRow";
    begin
        Seed();
        Row.Id := 2;
        P.SetRecord(Row);
        P.RunModal();
        Log.Add('-');
        Assert.AreEqual('open 2/0;left 3;shows 2;-;', Log.Get(), 'TT_g2_m');
    end;
    [Test]
    [HandlerFunctions('MTT,RTT')]
    procedure TT_g2_r()
    var
        P: Page "PVH Card TT";
        Row: Record "PVH Card TRow";
    begin
        Seed();
        Row.Id := 2;
        P.SetRecord(Row);
        P.Run();
        Log.Add('-');
        Assert.AreEqual('open 2/0;left 3;shows 3;-;', Log.Get(), 'TT_g2_r');
    end;
    [Test]
    [HandlerFunctions('MTT,RTT')]
    procedure TT_g2_mm()
    var
        P: Page "PVH Card TT";
        Row: Record "PVH Card TRow";
    begin
        Seed();
        Row.Id := 2;
        P.SetRecord(Row);
        P.RunModal();
        Log.Add('-');
        P.RunModal();
        Log.Add('-');
        Assert.AreEqual('open 2/0;left 3;shows 2;-;open 2/3;left 2;shows 2;-;', Log.Get(), 'TT_g2_mm');
    end;
    [Test]
    [HandlerFunctions('MTT,RTT')]
    procedure TT_g9_m()
    var
        P: Page "PVH Card TT";
        Row: Record "PVH Card TRow";
    begin
        Seed();
        Row.Id := 9;
        P.SetRecord(Row);
        P.RunModal();
        Log.Add('-');
        Assert.AreEqual('open 9/0;left 3;shows 3;-;', Log.Get(), 'TT_g9_m');
    end;
    [Test]
    [HandlerFunctions('MTT,RTT')]
    procedure TT_g9_r()
    var
        P: Page "PVH Card TT";
        Row: Record "PVH Card TRow";
    begin
        Seed();
        Row.Id := 9;
        P.SetRecord(Row);
        P.Run();
        Log.Add('-');
        Assert.AreEqual('open 9/0;left 3;shows 3;-;', Log.Get(), 'TT_g9_r');
    end;
    [Test]
    [HandlerFunctions('MTT,RTT')]
    procedure TT_g9_mm()
    var
        P: Page "PVH Card TT";
        Row: Record "PVH Card TRow";
    begin
        Seed();
        Row.Id := 9;
        P.SetRecord(Row);
        P.RunModal();
        Log.Add('-');
        P.RunModal();
        Log.Add('-');
        Assert.AreEqual('open 9/0;left 3;shows 3;-;open 3/3;left 3;shows 3;-;', Log.Get(), 'TT_g9_mm');
    end;
    [Test]
    [HandlerFunctions('MTT,RTT')]
    procedure TT_static1_m()
    var
        P: Page "PVH Card TT";
        Row: Record "PVH Card TRow";
    begin
        Seed();
        Row.Id := 1;
        Page.RunModal(Page::"PVH Card TT", Row);
        Log.Add('-');
        Assert.AreEqual('open 1/0;left 3;shows 1;-;', Log.Get(), 'TT_static1_m');
    end;
    [Test]
    [HandlerFunctions('MTT,RTT')]
    procedure TT_static1_r()
    var
        P: Page "PVH Card TT";
        Row: Record "PVH Card TRow";
    begin
        Seed();
        Row.Id := 1;
        Page.Run(Page::"PVH Card TT", Row);
        Log.Add('-');
        Assert.AreEqual('open 1/0;left 3;shows 3;-;', Log.Get(), 'TT_static1_r');
    end;
    [Test]
    [HandlerFunctions('MTT,RTT')]
    procedure TT_static2_m()
    var
        P: Page "PVH Card TT";
        Row: Record "PVH Card TRow";
    begin
        Seed();
        Row.Id := 2;
        Page.RunModal(Page::"PVH Card TT", Row);
        Log.Add('-');
        Assert.AreEqual('open 2/0;left 3;shows 2;-;', Log.Get(), 'TT_static2_m');
    end;
    [Test]
    [HandlerFunctions('MTT,RTT')]
    procedure TT_static2_r()
    var
        P: Page "PVH Card TT";
        Row: Record "PVH Card TRow";
    begin
        Seed();
        Row.Id := 2;
        Page.Run(Page::"PVH Card TT", Row);
        Log.Add('-');
        Assert.AreEqual('open 2/0;left 3;shows 3;-;', Log.Get(), 'TT_static2_r');
    end;
    [ModalPageHandler]
    procedure MTT(var P: TestPage "PVH Card TT")
    begin
        Log.Add('shows ' + P.IdCtl.Value());
    end;
    [PageHandler]
    procedure RTT(var P: TestPage "PVH Card TT")
    begin
        Log.Add('shows ' + P.IdCtl.Value());
    end;
}
page 96268 "PVH Card S"
{
    PageType = Card;
    SourceTable = "PVH Card Row";
    layout { area(Content) { field(IdCtl; Rec.Id) { ApplicationArea = All; } } }
    trigger OnOpenPage()
    var
        Log: Codeunit "PVH Card Log";
        i: Integer;
    begin
        Log.Add(StrSubstNo('open %1/%2', Rec.Id, Rec.Count()));
        if Rec.FindLast() then;
        Log.Add(StrSubstNo('left %1', Rec.Id));
    end;
}
codeunit 96271 "PVH Handed S Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;
    var
        Log: Codeunit "PVH Card Log";
        Assert: Codeunit Assert;
    local procedure Seed()
    var
        Row: Record "PVH Card Row";
        i: Integer;
    begin
        Row.DeleteAll();
        for i := 1 to 3 do begin
            Row.Id := i;
            Row.Insert();
        end;
        Log.Start();
    end;
    [Test]
    [HandlerFunctions('MS,RS')]
    procedure S_g0_m()
    var
        P: Page "PVH Card S";
        Row: Record "PVH Card Row";
    begin
        Seed();
        P.RunModal();
        Log.Add('-');
        Assert.AreEqual('open 0/3;left 3;shows 3;-;', Log.Get(), 'S_g0_m');
    end;
    [Test]
    [HandlerFunctions('MS,RS')]
    procedure S_g0_r()
    var
        P: Page "PVH Card S";
        Row: Record "PVH Card Row";
    begin
        Seed();
        P.Run();
        Log.Add('-');
        Assert.AreEqual('open 0/3;left 3;shows 3;-;', Log.Get(), 'S_g0_r');
    end;
    [Test]
    [HandlerFunctions('MS,RS')]
    procedure S_g0_mm()
    var
        P: Page "PVH Card S";
        Row: Record "PVH Card Row";
    begin
        Seed();
        P.RunModal();
        Log.Add('-');
        P.RunModal();
        Log.Add('-');
        Assert.AreEqual('open 0/3;left 3;shows 3;-;open 3/3;left 3;shows 3;-;', Log.Get(), 'S_g0_mm');
    end;
    [Test]
    [HandlerFunctions('MS,RS')]
    procedure S_g0_mr()
    var
        P: Page "PVH Card S";
        Row: Record "PVH Card Row";
    begin
        Seed();
        P.RunModal();
        Log.Add('-');
        P.Run();
        Log.Add('-');
        Assert.AreEqual('open 0/3;left 3;shows 3;-;open 3/3;left 3;shows 3;-;', Log.Get(), 'S_g0_mr');
    end;
    [Test]
    [HandlerFunctions('MS,RS')]
    procedure S_g0_rr()
    var
        P: Page "PVH Card S";
        Row: Record "PVH Card Row";
    begin
        Seed();
        P.Run();
        Log.Add('-');
        P.Run();
        Log.Add('-');
        Assert.AreEqual('open 0/3;left 3;shows 3;-;open 0/3;left 3;shows 3;-;', Log.Get(), 'S_g0_rr');
    end;
    [Test]
    [HandlerFunctions('MS,RS')]
    procedure S_g1_m()
    var
        P: Page "PVH Card S";
        Row: Record "PVH Card Row";
    begin
        Seed();
        Row.Id := 1;
        P.SetRecord(Row);
        P.RunModal();
        Log.Add('-');
        Assert.AreEqual('open 1/3;left 3;shows 1;-;', Log.Get(), 'S_g1_m');
    end;
    [Test]
    [HandlerFunctions('MS,RS')]
    procedure S_g1_r()
    var
        P: Page "PVH Card S";
        Row: Record "PVH Card Row";
    begin
        Seed();
        Row.Id := 1;
        P.SetRecord(Row);
        P.Run();
        Log.Add('-');
        Assert.AreEqual('open 1/3;left 3;shows 1;-;', Log.Get(), 'S_g1_r');
    end;
    [Test]
    [HandlerFunctions('MS,RS')]
    procedure S_g1_mm()
    var
        P: Page "PVH Card S";
        Row: Record "PVH Card Row";
    begin
        Seed();
        Row.Id := 1;
        P.SetRecord(Row);
        P.RunModal();
        Log.Add('-');
        P.RunModal();
        Log.Add('-');
        Assert.AreEqual('open 1/3;left 3;shows 1;-;open 1/3;left 3;shows 1;-;', Log.Get(), 'S_g1_mm');
    end;
    [Test]
    [HandlerFunctions('MS,RS')]
    procedure S_g1_mr()
    var
        P: Page "PVH Card S";
        Row: Record "PVH Card Row";
    begin
        Seed();
        Row.Id := 1;
        P.SetRecord(Row);
        P.RunModal();
        Log.Add('-');
        P.Run();
        Log.Add('-');
        Assert.AreEqual('open 1/3;left 3;shows 1;-;open 1/3;left 3;shows 1;-;', Log.Get(), 'S_g1_mr');
    end;
    [Test]
    [HandlerFunctions('MS,RS')]
    procedure S_g1_rr()
    var
        P: Page "PVH Card S";
        Row: Record "PVH Card Row";
    begin
        Seed();
        Row.Id := 1;
        P.SetRecord(Row);
        P.Run();
        Log.Add('-');
        P.Run();
        Log.Add('-');
        Assert.AreEqual('open 1/3;left 3;shows 1;-;open 0/3;left 3;shows 3;-;', Log.Get(), 'S_g1_rr');
    end;
    [Test]
    [HandlerFunctions('MS,RS')]
    procedure S_g2_m()
    var
        P: Page "PVH Card S";
        Row: Record "PVH Card Row";
    begin
        Seed();
        Row.Id := 2;
        P.SetRecord(Row);
        P.RunModal();
        Log.Add('-');
        Assert.AreEqual('open 2/3;left 3;shows 2;-;', Log.Get(), 'S_g2_m');
    end;
    [Test]
    [HandlerFunctions('MS,RS')]
    procedure S_g2_r()
    var
        P: Page "PVH Card S";
        Row: Record "PVH Card Row";
    begin
        Seed();
        Row.Id := 2;
        P.SetRecord(Row);
        P.Run();
        Log.Add('-');
        Assert.AreEqual('open 2/3;left 3;shows 2;-;', Log.Get(), 'S_g2_r');
    end;
    [Test]
    [HandlerFunctions('MS,RS')]
    procedure S_g2_mm()
    var
        P: Page "PVH Card S";
        Row: Record "PVH Card Row";
    begin
        Seed();
        Row.Id := 2;
        P.SetRecord(Row);
        P.RunModal();
        Log.Add('-');
        P.RunModal();
        Log.Add('-');
        Assert.AreEqual('open 2/3;left 3;shows 2;-;open 2/3;left 3;shows 2;-;', Log.Get(), 'S_g2_mm');
    end;
    [Test]
    [HandlerFunctions('MS,RS')]
    procedure S_g9_m()
    var
        P: Page "PVH Card S";
        Row: Record "PVH Card Row";
    begin
        Seed();
        Row.Id := 9;
        P.SetRecord(Row);
        P.RunModal();
        Log.Add('-');
        Assert.AreEqual('open 9/3;left 3;shows 3;-;', Log.Get(), 'S_g9_m');
    end;
    [Test]
    [HandlerFunctions('MS,RS')]
    procedure S_g9_r()
    var
        P: Page "PVH Card S";
        Row: Record "PVH Card Row";
    begin
        Seed();
        Row.Id := 9;
        P.SetRecord(Row);
        P.Run();
        Log.Add('-');
        Assert.AreEqual('open 9/3;left 3;shows 3;-;', Log.Get(), 'S_g9_r');
    end;
    [Test]
    [HandlerFunctions('MS,RS')]
    procedure S_g9_mm()
    var
        P: Page "PVH Card S";
        Row: Record "PVH Card Row";
    begin
        Seed();
        Row.Id := 9;
        P.SetRecord(Row);
        P.RunModal();
        Log.Add('-');
        P.RunModal();
        Log.Add('-');
        Assert.AreEqual('open 9/3;left 3;shows 3;-;open 3/3;left 3;shows 3;-;', Log.Get(), 'S_g9_mm');
    end;
    [Test]
    [HandlerFunctions('MS,RS')]
    procedure S_static1_m()
    var
        P: Page "PVH Card S";
        Row: Record "PVH Card Row";
    begin
        Seed();
        Row.Id := 1;
        Page.RunModal(Page::"PVH Card S", Row);
        Log.Add('-');
        Assert.AreEqual('open 1/3;left 3;shows 1;-;', Log.Get(), 'S_static1_m');
    end;
    [Test]
    [HandlerFunctions('MS,RS')]
    procedure S_static1_r()
    var
        P: Page "PVH Card S";
        Row: Record "PVH Card Row";
    begin
        Seed();
        Row.Id := 1;
        Page.Run(Page::"PVH Card S", Row);
        Log.Add('-');
        Assert.AreEqual('open 1/3;left 3;shows 1;-;', Log.Get(), 'S_static1_r');
    end;
    [Test]
    [HandlerFunctions('MS,RS')]
    procedure S_static2_m()
    var
        P: Page "PVH Card S";
        Row: Record "PVH Card Row";
    begin
        Seed();
        Row.Id := 2;
        Page.RunModal(Page::"PVH Card S", Row);
        Log.Add('-');
        Assert.AreEqual('open 2/3;left 3;shows 2;-;', Log.Get(), 'S_static2_m');
    end;
    [Test]
    [HandlerFunctions('MS,RS')]
    procedure S_static2_r()
    var
        P: Page "PVH Card S";
        Row: Record "PVH Card Row";
    begin
        Seed();
        Row.Id := 2;
        Page.Run(Page::"PVH Card S", Row);
        Log.Add('-');
        Assert.AreEqual('open 2/3;left 3;shows 2;-;', Log.Get(), 'S_static2_r');
    end;
    [ModalPageHandler]
    procedure MS(var P: TestPage "PVH Card S")
    begin
        Log.Add('shows ' + P.IdCtl.Value());
    end;
    [PageHandler]
    procedure RS(var P: TestPage "PVH Card S")
    begin
        Log.Add('shows ' + P.IdCtl.Value());
    end;
}
