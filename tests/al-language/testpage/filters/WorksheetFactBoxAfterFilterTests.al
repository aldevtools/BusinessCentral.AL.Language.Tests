// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testfilter/testfilter-setfilter-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); WorksheetFactBoxAfterFilterFixtures.al
// Probe: a FactBox part with record triggers on a Worksheet host after TestPage.Filter.SetFilter (al-runner issues
//   8230 and 6924). Part and trigger codes: see WorksheetFactBoxAfterFilterFixtures.al.
// BC versions: 27.5, 28.5, 29.0
codeunit 86402 "WGP Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Log: Codeunit "WGP Log";
        Observer: Codeunit "Probe Observer";

    local procedure Initialize()
    var
        Line: Record "WGP Line";
        Info: Record "WGP Info";
    begin
        Line.DeleteAll();
        Info.DeleteAll();
        Log.Take();
        ClearLastError();
    end;

    local procedure YN(Value: Boolean): Text
    begin
        if Value then
            exit('Y');
        exit('N');
    end;

    [TryFunction]
    local procedure SetCc(var P: TestPage "WGP Host Cc"; OnBool: Boolean; Txt: Text)
    begin
        if OnBool then
            P.Filter.SetFilter(IsHist, Txt)
        else
            P.Filter.SetFilter(DocType, Txt);
    end;

    local procedure CellCc(Edit: Boolean; Start: Integer; OnBool: Boolean; Txt: Text)
    var
        P: TestPage "WGP Host Cc";
        Ok: Boolean;
        Ids: Text;
        Guard: Integer;
    begin
        Initialize();
        if Edit then
            P.OpenEdit()
        else
            P.OpenView();
        P.Fill.Invoke();
        if Start = 1 then
            P.First()
        else
            P.GoToKey(Start);
        Observer.Observe('before', P.IdCtl.Value() + ',' + P.InfoPart.CodeCtl.Value());
        Observer.Observe('open', Log.Take());
        Ok := SetCc(P, OnBool, Txt);
        Observer.Observe('set', YN(Ok) + ':' + Log.Take());
        if not Ok then
            Observer.ObserveError('err');
        Observer.Observe('get', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('id', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.CodeCtl.Value() + ':' + Log.Take());
        Ok := P.First();
        Observer.Observe('first', YN(Ok) + ',' + P.IdCtl.Value() + ',' + P.InfoPart.CodeCtl.Value() + ':' + Log.Take());
        Ok := P.Next();
        Observer.Observe('next', YN(Ok) + ',' + P.IdCtl.Value() + ',' + P.InfoPart.CodeCtl.Value() + ':' + Log.Take());
        if P.First() then
            repeat
                Ids += P.IdCtl.Value() + ',';
                Guard += 1;
            until (Guard > 9) or not P.Next();
        Observer.Observe('ids', Ids + ':' + Log.Take());
        P.Close();
    end;

    [TryFunction]
    local procedure SetCf(var P: TestPage "WGP Host Cf"; OnBool: Boolean; Txt: Text)
    begin
        if OnBool then
            P.Filter.SetFilter(IsHist, Txt)
        else
            P.Filter.SetFilter(DocType, Txt);
    end;

    local procedure CellCf(Edit: Boolean; Start: Integer; OnBool: Boolean; Txt: Text)
    var
        P: TestPage "WGP Host Cf";
        Ok: Boolean;
        Ids: Text;
        Guard: Integer;
    begin
        Initialize();
        if Edit then
            P.OpenEdit()
        else
            P.OpenView();
        P.Fill.Invoke();
        if Start = 1 then
            P.First()
        else
            P.GoToKey(Start);
        Observer.Observe('before', P.IdCtl.Value() + ',' + P.InfoPart.CodeCtl.Value());
        Observer.Observe('open', Log.Take());
        Ok := SetCf(P, OnBool, Txt);
        Observer.Observe('set', YN(Ok) + ':' + Log.Take());
        if not Ok then
            Observer.ObserveError('err');
        Observer.Observe('get', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('id', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.CodeCtl.Value() + ':' + Log.Take());
        Ok := P.First();
        Observer.Observe('first', YN(Ok) + ',' + P.IdCtl.Value() + ',' + P.InfoPart.CodeCtl.Value() + ':' + Log.Take());
        Ok := P.Next();
        Observer.Observe('next', YN(Ok) + ',' + P.IdCtl.Value() + ',' + P.InfoPart.CodeCtl.Value() + ':' + Log.Take());
        if P.First() then
            repeat
                Ids += P.IdCtl.Value() + ',';
                Guard += 1;
            until (Guard > 9) or not P.Next();
        Observer.Observe('ids', Ids + ':' + Log.Take());
        P.Close();
    end;

    [TryFunction]
    local procedure SetCoaf(var P: TestPage "WGP Host Coaf"; OnBool: Boolean; Txt: Text)
    begin
        if OnBool then
            P.Filter.SetFilter(IsHist, Txt)
        else
            P.Filter.SetFilter(DocType, Txt);
    end;

    local procedure CellCoaf(Edit: Boolean; Start: Integer; OnBool: Boolean; Txt: Text)
    var
        P: TestPage "WGP Host Coaf";
        Ok: Boolean;
        Ids: Text;
        Guard: Integer;
    begin
        Initialize();
        if Edit then
            P.OpenEdit()
        else
            P.OpenView();
        P.Fill.Invoke();
        if Start = 1 then
            P.First()
        else
            P.GoToKey(Start);
        Observer.Observe('before', P.IdCtl.Value() + ',' + P.InfoPart.CodeCtl.Value());
        Observer.Observe('open', Log.Take());
        Ok := SetCoaf(P, OnBool, Txt);
        Observer.Observe('set', YN(Ok) + ':' + Log.Take());
        if not Ok then
            Observer.ObserveError('err');
        Observer.Observe('get', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('id', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.CodeCtl.Value() + ':' + Log.Take());
        Ok := P.First();
        Observer.Observe('first', YN(Ok) + ',' + P.IdCtl.Value() + ',' + P.InfoPart.CodeCtl.Value() + ':' + Log.Take());
        Ok := P.Next();
        Observer.Observe('next', YN(Ok) + ',' + P.IdCtl.Value() + ',' + P.InfoPart.CodeCtl.Value() + ':' + Log.Take());
        if P.First() then
            repeat
                Ids += P.IdCtl.Value() + ',';
                Guard += 1;
            until (Guard > 9) or not P.Next();
        Observer.Observe('ids', Ids + ':' + Log.Take());
        P.Close();
    end;

    [TryFunction]
    local procedure SetCt(var P: TestPage "WGP Host Ct"; OnBool: Boolean; Txt: Text)
    begin
        if OnBool then
            P.Filter.SetFilter(IsHist, Txt)
        else
            P.Filter.SetFilter(DocType, Txt);
    end;

    local procedure CellCt(Edit: Boolean; Start: Integer; OnBool: Boolean; Txt: Text)
    var
        P: TestPage "WGP Host Ct";
        Ok: Boolean;
        Ids: Text;
        Guard: Integer;
    begin
        Initialize();
        if Edit then
            P.OpenEdit()
        else
            P.OpenView();
        P.Fill.Invoke();
        if Start = 1 then
            P.First()
        else
            P.GoToKey(Start);
        Observer.Observe('before', P.IdCtl.Value() + ',' + P.InfoPart.CodeCtl.Value());
        Observer.Observe('open', Log.Take());
        Ok := SetCt(P, OnBool, Txt);
        Observer.Observe('set', YN(Ok) + ':' + Log.Take());
        if not Ok then
            Observer.ObserveError('err');
        Observer.Observe('get', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('id', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.CodeCtl.Value() + ':' + Log.Take());
        Ok := P.First();
        Observer.Observe('first', YN(Ok) + ',' + P.IdCtl.Value() + ',' + P.InfoPart.CodeCtl.Value() + ':' + Log.Take());
        Ok := P.Next();
        Observer.Observe('next', YN(Ok) + ',' + P.IdCtl.Value() + ',' + P.InfoPart.CodeCtl.Value() + ':' + Log.Take());
        if P.First() then
            repeat
                Ids += P.IdCtl.Value() + ',';
                Guard += 1;
            until (Guard > 9) or not P.Next();
        Observer.Observe('ids', Ids + ':' + Log.Take());
        P.Close();
    end;

    [TryFunction]
    local procedure SetLc(var P: TestPage "WGP Host Lc"; OnBool: Boolean; Txt: Text)
    begin
        if OnBool then
            P.Filter.SetFilter(IsHist, Txt)
        else
            P.Filter.SetFilter(DocType, Txt);
    end;

    local procedure CellLc(Edit: Boolean; Start: Integer; OnBool: Boolean; Txt: Text)
    var
        P: TestPage "WGP Host Lc";
        Ok: Boolean;
        Ids: Text;
        Guard: Integer;
    begin
        Initialize();
        if Edit then
            P.OpenEdit()
        else
            P.OpenView();
        P.Fill.Invoke();
        if Start = 1 then
            P.First()
        else
            P.GoToKey(Start);
        Observer.Observe('before', P.IdCtl.Value() + ',' + P.InfoPart.CodeCtl.Value());
        Observer.Observe('open', Log.Take());
        Ok := SetLc(P, OnBool, Txt);
        Observer.Observe('set', YN(Ok) + ':' + Log.Take());
        if not Ok then
            Observer.ObserveError('err');
        Observer.Observe('get', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('id', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.CodeCtl.Value() + ':' + Log.Take());
        Ok := P.First();
        Observer.Observe('first', YN(Ok) + ',' + P.IdCtl.Value() + ',' + P.InfoPart.CodeCtl.Value() + ':' + Log.Take());
        Ok := P.Next();
        Observer.Observe('next', YN(Ok) + ',' + P.IdCtl.Value() + ',' + P.InfoPart.CodeCtl.Value() + ':' + Log.Take());
        if P.First() then
            repeat
                Ids += P.IdCtl.Value() + ',';
                Guard += 1;
            until (Guard > 9) or not P.Next();
        Observer.Observe('ids', Ids + ':' + Log.Take());
        P.Close();
    end;

    [TryFunction]
    local procedure SetLf(var P: TestPage "WGP Host Lf"; OnBool: Boolean; Txt: Text)
    begin
        if OnBool then
            P.Filter.SetFilter(IsHist, Txt)
        else
            P.Filter.SetFilter(DocType, Txt);
    end;

    local procedure CellLf(Edit: Boolean; Start: Integer; OnBool: Boolean; Txt: Text)
    var
        P: TestPage "WGP Host Lf";
        Ok: Boolean;
        Ids: Text;
        Guard: Integer;
    begin
        Initialize();
        if Edit then
            P.OpenEdit()
        else
            P.OpenView();
        P.Fill.Invoke();
        if Start = 1 then
            P.First()
        else
            P.GoToKey(Start);
        Observer.Observe('before', P.IdCtl.Value() + ',' + P.InfoPart.CodeCtl.Value());
        Observer.Observe('open', Log.Take());
        Ok := SetLf(P, OnBool, Txt);
        Observer.Observe('set', YN(Ok) + ':' + Log.Take());
        if not Ok then
            Observer.ObserveError('err');
        Observer.Observe('get', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('id', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.CodeCtl.Value() + ':' + Log.Take());
        Ok := P.First();
        Observer.Observe('first', YN(Ok) + ',' + P.IdCtl.Value() + ',' + P.InfoPart.CodeCtl.Value() + ':' + Log.Take());
        Ok := P.Next();
        Observer.Observe('next', YN(Ok) + ',' + P.IdCtl.Value() + ',' + P.InfoPart.CodeCtl.Value() + ':' + Log.Take());
        if P.First() then
            repeat
                Ids += P.IdCtl.Value() + ',';
                Guard += 1;
            until (Guard > 9) or not P.Next();
        Observer.Observe('ids', Ids + ':' + Log.Take());
        P.Close();
    end;

    [Test]
    procedure Cc_Edit_S1_Bool0()
    begin
        CellCc(true, 1, true, '=0');
        Observer.Expect('before', '1,R1');
        Observer.Expect('open', 'C:;C:R1;C:R1;');
        Observer.Expect('set', 'Y:');
        Observer.Expect('get', '&');
        Observer.Expect('id', '1:');
        Observer.Expect('part', 'R1:');
        Observer.Expect('first', 'Y,1,R1:');
        Observer.Expect('next', 'Y,2,R2:C:R2;');
        Observer.Expect('ids', '1,2,3,4,5,6,:C:R1;C:R2;C:R3;C:R4;C:R5;C:R6;');
        Observer.Verify();
    end;

    [Test]
    procedure Cc_Edit_S1_EqOrder()
    begin
        CellCc(true, 1, false, '=Order');
        Observer.Expect('before', '1,R1');
        Observer.Expect('open', 'C:;C:R1;C:R1;');
        Observer.Expect('set', 'Y:');
        Observer.Expect('get', '&');
        Observer.Expect('id', '1:');
        Observer.Expect('part', 'R1:');
        Observer.Expect('first', 'Y,1,R1:');
        Observer.Expect('next', 'Y,2,R2:C:R2;');
        Observer.Expect('ids', '1,2,3,4,5,6,:C:R1;C:R2;C:R3;C:R4;C:R5;C:R6;');
        Observer.Verify();
    end;

    [Test]
    procedure Cc_Edit_S1_Order()
    begin
        CellCc(true, 1, false, 'Order');
        Observer.Expect('before', '1,R1');
        Observer.Expect('open', 'C:;C:R1;C:R1;');
        Observer.Expect('set', 'Y:C:R2;');
        Observer.Expect('get', 'Order&');
        Observer.Expect('id', '2:');
        Observer.Expect('part', 'R2:');
        Observer.Expect('first', 'Y,2,R2:');
        Observer.Expect('next', 'Y,5,R5:C:R5;');
        Observer.Expect('ids', '2,5,:C:R2;C:R5;');
        Observer.Verify();
    end;

    [Test]
    procedure Cc_Edit_S1_Blanket()
    begin
        CellCc(true, 1, false, 'Blanket Order');
        Observer.Expect('before', '1,R1');
        Observer.Expect('open', 'C:;C:R1;C:R1;');
        Observer.Expect('set', 'Y:C:;');
        Observer.Expect('get', 'Blanket Order&');
        Observer.Expect('id', ':');
        Observer.Expect('part', ':');
        Observer.Expect('first', 'N,,:');
        Observer.Expect('next', 'N,,:');
        Observer.Expect('ids', ':');
        Observer.Verify();
    end;

    [Test]
    procedure Cc_Edit_S3_Bool0()
    begin
        CellCc(true, 3, true, '=0');
        Observer.Expect('before', '3,R3');
        Observer.Expect('open', 'C:;C:R1;C:R1;C:R2;C:R3;');
        Observer.Expect('set', 'Y:C:R1;');
        Observer.Expect('get', '&');
        Observer.Expect('id', '1:');
        Observer.Expect('part', 'R1:');
        Observer.Expect('first', 'Y,1,R1:');
        Observer.Expect('next', 'Y,2,R2:C:R2;');
        Observer.Expect('ids', '1,2,3,4,5,6,:C:R1;C:R2;C:R3;C:R4;C:R5;C:R6;');
        Observer.Verify();
    end;

    [Test]
    procedure Cc_Edit_S3_EqOrder()
    begin
        CellCc(true, 3, false, '=Order');
        Observer.Expect('before', '3,R3');
        Observer.Expect('open', 'C:;C:R1;C:R1;C:R2;C:R3;');
        Observer.Expect('set', 'Y:C:R1;');
        Observer.Expect('get', '&');
        Observer.Expect('id', '1:');
        Observer.Expect('part', 'R1:');
        Observer.Expect('first', 'Y,1,R1:');
        Observer.Expect('next', 'Y,2,R2:C:R2;');
        Observer.Expect('ids', '1,2,3,4,5,6,:C:R1;C:R2;C:R3;C:R4;C:R5;C:R6;');
        Observer.Verify();
    end;

    [Test]
    procedure Cc_Edit_S3_Order()
    begin
        CellCc(true, 3, false, 'Order');
        Observer.Expect('before', '3,R3');
        Observer.Expect('open', 'C:;C:R1;C:R1;C:R2;C:R3;');
        Observer.Expect('set', 'Y:C:R2;');
        Observer.Expect('get', 'Order&');
        Observer.Expect('id', '2:');
        Observer.Expect('part', 'R2:');
        Observer.Expect('first', 'Y,2,R2:');
        Observer.Expect('next', 'Y,5,R5:C:R5;');
        Observer.Expect('ids', '2,5,:C:R2;C:R5;');
        Observer.Verify();
    end;

    [Test]
    procedure Cc_Edit_S3_Blanket()
    begin
        CellCc(true, 3, false, 'Blanket Order');
        Observer.Expect('before', '3,R3');
        Observer.Expect('open', 'C:;C:R1;C:R1;C:R2;C:R3;');
        Observer.Expect('set', 'Y:C:;');
        Observer.Expect('get', 'Blanket Order&');
        Observer.Expect('id', ':');
        Observer.Expect('part', ':');
        Observer.Expect('first', 'N,,:');
        Observer.Expect('next', 'N,,:');
        Observer.Expect('ids', ':');
        Observer.Verify();
    end;

    [Test]
    procedure Cc_View_S1_Bool0()
    begin
        CellCc(false, 1, true, '=0');
        Observer.Expect('before', '1,R1');
        Observer.Expect('open', 'C:;C:R1;C:R1;');
        Observer.Expect('set', 'Y:');
        Observer.Expect('get', '&');
        Observer.Expect('id', '1:');
        Observer.Expect('part', 'R1:');
        Observer.Expect('first', 'Y,1,R1:');
        Observer.Expect('next', 'Y,2,R2:C:R2;');
        Observer.Expect('ids', '1,2,3,4,5,6,:C:R1;C:R2;C:R3;C:R4;C:R5;C:R6;');
        Observer.Verify();
    end;

    [Test]
    procedure Cc_View_S1_EqOrder()
    begin
        CellCc(false, 1, false, '=Order');
        Observer.Expect('before', '1,R1');
        Observer.Expect('open', 'C:;C:R1;C:R1;');
        Observer.Expect('set', 'Y:');
        Observer.Expect('get', '&');
        Observer.Expect('id', '1:');
        Observer.Expect('part', 'R1:');
        Observer.Expect('first', 'Y,1,R1:');
        Observer.Expect('next', 'Y,2,R2:C:R2;');
        Observer.Expect('ids', '1,2,3,4,5,6,:C:R1;C:R2;C:R3;C:R4;C:R5;C:R6;');
        Observer.Verify();
    end;

    [Test]
    procedure Cc_View_S1_Order()
    begin
        CellCc(false, 1, false, 'Order');
        Observer.Expect('before', '1,R1');
        Observer.Expect('open', 'C:;C:R1;C:R1;');
        Observer.Expect('set', 'Y:C:R2;');
        Observer.Expect('get', 'Order&');
        Observer.Expect('id', '2:');
        Observer.Expect('part', 'R2:');
        Observer.Expect('first', 'Y,2,R2:');
        Observer.Expect('next', 'Y,5,R5:C:R5;');
        Observer.Expect('ids', '2,5,:C:R2;C:R5;');
        Observer.Verify();
    end;

    [Test]
    procedure Cc_View_S1_Blanket()
    begin
        CellCc(false, 1, false, 'Blanket Order');
        Observer.Expect('before', '1,R1');
        Observer.Expect('open', 'C:;C:R1;C:R1;');
        Observer.Expect('set', 'Y:C:;');
        Observer.Expect('get', 'Blanket Order&');
        Observer.Expect('id', ':');
        Observer.Expect('part', ':');
        Observer.Expect('first', 'N,,:');
        Observer.Expect('next', 'N,,:');
        Observer.Expect('ids', ':');
        Observer.Verify();
    end;

    [Test]
    procedure Cc_View_S3_Bool0()
    begin
        CellCc(false, 3, true, '=0');
        Observer.Expect('before', '3,R3');
        Observer.Expect('open', 'C:;C:R1;C:R1;C:R2;C:R3;');
        Observer.Expect('set', 'Y:C:R1;');
        Observer.Expect('get', '&');
        Observer.Expect('id', '1:');
        Observer.Expect('part', 'R1:');
        Observer.Expect('first', 'Y,1,R1:');
        Observer.Expect('next', 'Y,2,R2:C:R2;');
        Observer.Expect('ids', '1,2,3,4,5,6,:C:R1;C:R2;C:R3;C:R4;C:R5;C:R6;');
        Observer.Verify();
    end;

    [Test]
    procedure Cc_View_S3_EqOrder()
    begin
        CellCc(false, 3, false, '=Order');
        Observer.Expect('before', '3,R3');
        Observer.Expect('open', 'C:;C:R1;C:R1;C:R2;C:R3;');
        Observer.Expect('set', 'Y:C:R1;');
        Observer.Expect('get', '&');
        Observer.Expect('id', '1:');
        Observer.Expect('part', 'R1:');
        Observer.Expect('first', 'Y,1,R1:');
        Observer.Expect('next', 'Y,2,R2:C:R2;');
        Observer.Expect('ids', '1,2,3,4,5,6,:C:R1;C:R2;C:R3;C:R4;C:R5;C:R6;');
        Observer.Verify();
    end;

    [Test]
    procedure Cc_View_S3_Order()
    begin
        CellCc(false, 3, false, 'Order');
        Observer.Expect('before', '3,R3');
        Observer.Expect('open', 'C:;C:R1;C:R1;C:R2;C:R3;');
        Observer.Expect('set', 'Y:C:R2;');
        Observer.Expect('get', 'Order&');
        Observer.Expect('id', '2:');
        Observer.Expect('part', 'R2:');
        Observer.Expect('first', 'Y,2,R2:');
        Observer.Expect('next', 'Y,5,R5:C:R5;');
        Observer.Expect('ids', '2,5,:C:R2;C:R5;');
        Observer.Verify();
    end;

    [Test]
    procedure Cc_View_S3_Blanket()
    begin
        CellCc(false, 3, false, 'Blanket Order');
        Observer.Expect('before', '3,R3');
        Observer.Expect('open', 'C:;C:R1;C:R1;C:R2;C:R3;');
        Observer.Expect('set', 'Y:C:;');
        Observer.Expect('get', 'Blanket Order&');
        Observer.Expect('id', ':');
        Observer.Expect('part', ':');
        Observer.Expect('first', 'N,,:');
        Observer.Expect('next', 'N,,:');
        Observer.Expect('ids', ':');
        Observer.Verify();
    end;

    [Test]
    procedure Cf_Edit_S1_Bool0()
    begin
        CellCf(true, 1, true, '=0');
        Observer.Expect('before', '1,R1');
        Observer.Expect('open', 'F=><>R1;F=>R1;');
        Observer.Expect('set', 'Y:');
        Observer.Expect('get', '&');
        Observer.Expect('id', '1:');
        Observer.Expect('part', 'R1:');
        Observer.Expect('first', 'Y,1,R1:');
        Observer.Expect('next', 'Y,2,R2:F->R2;');
        Observer.Expect('ids', '1,2,3,4,5,6,:F->R1;F->R2;F->R3;F->R4;F->R5;F->R6;');
        Observer.Verify();
    end;

    [Test]
    procedure Cf_Edit_S1_EqOrder()
    begin
        CellCf(true, 1, false, '=Order');
        Observer.Expect('before', '1,R1');
        Observer.Expect('open', 'F=><>R1;F=>R1;');
        Observer.Expect('set', 'Y:');
        Observer.Expect('get', '&');
        Observer.Expect('id', '1:');
        Observer.Expect('part', 'R1:');
        Observer.Expect('first', 'Y,1,R1:');
        Observer.Expect('next', 'Y,2,R2:F->R2;');
        Observer.Expect('ids', '1,2,3,4,5,6,:F->R1;F->R2;F->R3;F->R4;F->R5;F->R6;');
        Observer.Verify();
    end;

    [Test]
    procedure Cf_Edit_S1_Order()
    begin
        CellCf(true, 1, false, 'Order');
        Observer.Expect('before', '1,R1');
        Observer.Expect('open', 'F=><>R1;F=>R1;');
        Observer.Expect('set', 'Y:F->R2;');
        Observer.Expect('get', 'Order&');
        Observer.Expect('id', '2:');
        Observer.Expect('part', 'R2:');
        Observer.Expect('first', 'Y,2,R2:');
        Observer.Expect('next', 'Y,5,R5:F->R5;');
        Observer.Expect('ids', '2,5,:F->R2;F->R5;');
        Observer.Verify();
    end;

    [Test]
    procedure Cf_Edit_S1_Blanket()
    begin
        CellCf(true, 1, false, 'Blanket Order');
        Observer.Expect('before', '1,R1');
        Observer.Expect('open', 'F=><>R1;F=>R1;');
        Observer.Expect('set', 'Y:');
        Observer.Expect('get', 'Blanket Order&');
        Observer.Expect('id', ':');
        Observer.Expect('part', ':');
        Observer.Expect('first', 'N,,:');
        Observer.Expect('next', 'N,,:');
        Observer.Expect('ids', ':');
        Observer.Verify();
    end;

    [Test]
    procedure Cf_Edit_S3_Bool0()
    begin
        CellCf(true, 3, true, '=0');
        Observer.Expect('before', '3,R3');
        Observer.Expect('open', 'F=><>R1;F=>R1;F->R2;F->R3;');
        Observer.Expect('set', 'Y:F->R1;');
        Observer.Expect('get', '&');
        Observer.Expect('id', '1:');
        Observer.Expect('part', 'R1:');
        Observer.Expect('first', 'Y,1,R1:');
        Observer.Expect('next', 'Y,2,R2:F->R2;');
        Observer.Expect('ids', '1,2,3,4,5,6,:F->R1;F->R2;F->R3;F->R4;F->R5;F->R6;');
        Observer.Verify();
    end;

    [Test]
    procedure Cf_Edit_S3_EqOrder()
    begin
        CellCf(true, 3, false, '=Order');
        Observer.Expect('before', '3,R3');
        Observer.Expect('open', 'F=><>R1;F=>R1;F->R2;F->R3;');
        Observer.Expect('set', 'Y:F->R1;');
        Observer.Expect('get', '&');
        Observer.Expect('id', '1:');
        Observer.Expect('part', 'R1:');
        Observer.Expect('first', 'Y,1,R1:');
        Observer.Expect('next', 'Y,2,R2:F->R2;');
        Observer.Expect('ids', '1,2,3,4,5,6,:F->R1;F->R2;F->R3;F->R4;F->R5;F->R6;');
        Observer.Verify();
    end;

    [Test]
    procedure Cf_Edit_S3_Order()
    begin
        CellCf(true, 3, false, 'Order');
        Observer.Expect('before', '3,R3');
        Observer.Expect('open', 'F=><>R1;F=>R1;F->R2;F->R3;');
        Observer.Expect('set', 'Y:F->R2;');
        Observer.Expect('get', 'Order&');
        Observer.Expect('id', '2:');
        Observer.Expect('part', 'R2:');
        Observer.Expect('first', 'Y,2,R2:');
        Observer.Expect('next', 'Y,5,R5:F->R5;');
        Observer.Expect('ids', '2,5,:F->R2;F->R5;');
        Observer.Verify();
    end;

    [Test]
    procedure Cf_Edit_S3_Blanket()
    begin
        CellCf(true, 3, false, 'Blanket Order');
        Observer.Expect('before', '3,R3');
        Observer.Expect('open', 'F=><>R1;F=>R1;F->R2;F->R3;');
        Observer.Expect('set', 'Y:');
        Observer.Expect('get', 'Blanket Order&');
        Observer.Expect('id', ':');
        Observer.Expect('part', ':');
        Observer.Expect('first', 'N,,:');
        Observer.Expect('next', 'N,,:');
        Observer.Expect('ids', ':');
        Observer.Verify();
    end;

    [Test]
    procedure Cf_View_S1_Bool0()
    begin
        CellCf(false, 1, true, '=0');
        Observer.Expect('before', '1,R1');
        Observer.Expect('open', 'F=><>R1;F=>R1;');
        Observer.Expect('set', 'Y:');
        Observer.Expect('get', '&');
        Observer.Expect('id', '1:');
        Observer.Expect('part', 'R1:');
        Observer.Expect('first', 'Y,1,R1:');
        Observer.Expect('next', 'Y,2,R2:F->R2;');
        Observer.Expect('ids', '1,2,3,4,5,6,:F->R1;F->R2;F->R3;F->R4;F->R5;F->R6;');
        Observer.Verify();
    end;

    [Test]
    procedure Cf_View_S1_EqOrder()
    begin
        CellCf(false, 1, false, '=Order');
        Observer.Expect('before', '1,R1');
        Observer.Expect('open', 'F=><>R1;F=>R1;');
        Observer.Expect('set', 'Y:');
        Observer.Expect('get', '&');
        Observer.Expect('id', '1:');
        Observer.Expect('part', 'R1:');
        Observer.Expect('first', 'Y,1,R1:');
        Observer.Expect('next', 'Y,2,R2:F->R2;');
        Observer.Expect('ids', '1,2,3,4,5,6,:F->R1;F->R2;F->R3;F->R4;F->R5;F->R6;');
        Observer.Verify();
    end;

    [Test]
    procedure Cf_View_S1_Order()
    begin
        CellCf(false, 1, false, 'Order');
        Observer.Expect('before', '1,R1');
        Observer.Expect('open', 'F=><>R1;F=>R1;');
        Observer.Expect('set', 'Y:F->R2;');
        Observer.Expect('get', 'Order&');
        Observer.Expect('id', '2:');
        Observer.Expect('part', 'R2:');
        Observer.Expect('first', 'Y,2,R2:');
        Observer.Expect('next', 'Y,5,R5:F->R5;');
        Observer.Expect('ids', '2,5,:F->R2;F->R5;');
        Observer.Verify();
    end;

    [Test]
    procedure Cf_View_S1_Blanket()
    begin
        CellCf(false, 1, false, 'Blanket Order');
        Observer.Expect('before', '1,R1');
        Observer.Expect('open', 'F=><>R1;F=>R1;');
        Observer.Expect('set', 'Y:');
        Observer.Expect('get', 'Blanket Order&');
        Observer.Expect('id', ':');
        Observer.Expect('part', ':');
        Observer.Expect('first', 'N,,:');
        Observer.Expect('next', 'N,,:');
        Observer.Expect('ids', ':');
        Observer.Verify();
    end;

    [Test]
    procedure Cf_View_S3_Bool0()
    begin
        CellCf(false, 3, true, '=0');
        Observer.Expect('before', '3,R3');
        Observer.Expect('open', 'F=><>R1;F=>R1;F->R2;F->R3;');
        Observer.Expect('set', 'Y:F->R1;');
        Observer.Expect('get', '&');
        Observer.Expect('id', '1:');
        Observer.Expect('part', 'R1:');
        Observer.Expect('first', 'Y,1,R1:');
        Observer.Expect('next', 'Y,2,R2:F->R2;');
        Observer.Expect('ids', '1,2,3,4,5,6,:F->R1;F->R2;F->R3;F->R4;F->R5;F->R6;');
        Observer.Verify();
    end;

    [Test]
    procedure Cf_View_S3_EqOrder()
    begin
        CellCf(false, 3, false, '=Order');
        Observer.Expect('before', '3,R3');
        Observer.Expect('open', 'F=><>R1;F=>R1;F->R2;F->R3;');
        Observer.Expect('set', 'Y:F->R1;');
        Observer.Expect('get', '&');
        Observer.Expect('id', '1:');
        Observer.Expect('part', 'R1:');
        Observer.Expect('first', 'Y,1,R1:');
        Observer.Expect('next', 'Y,2,R2:F->R2;');
        Observer.Expect('ids', '1,2,3,4,5,6,:F->R1;F->R2;F->R3;F->R4;F->R5;F->R6;');
        Observer.Verify();
    end;

    [Test]
    procedure Cf_View_S3_Order()
    begin
        CellCf(false, 3, false, 'Order');
        Observer.Expect('before', '3,R3');
        Observer.Expect('open', 'F=><>R1;F=>R1;F->R2;F->R3;');
        Observer.Expect('set', 'Y:F->R2;');
        Observer.Expect('get', 'Order&');
        Observer.Expect('id', '2:');
        Observer.Expect('part', 'R2:');
        Observer.Expect('first', 'Y,2,R2:');
        Observer.Expect('next', 'Y,5,R5:F->R5;');
        Observer.Expect('ids', '2,5,:F->R2;F->R5;');
        Observer.Verify();
    end;

    [Test]
    procedure Cf_View_S3_Blanket()
    begin
        CellCf(false, 3, false, 'Blanket Order');
        Observer.Expect('before', '3,R3');
        Observer.Expect('open', 'F=><>R1;F=>R1;F->R2;F->R3;');
        Observer.Expect('set', 'Y:');
        Observer.Expect('get', 'Blanket Order&');
        Observer.Expect('id', ':');
        Observer.Expect('part', ':');
        Observer.Expect('first', 'N,,:');
        Observer.Expect('next', 'N,,:');
        Observer.Expect('ids', ':');
        Observer.Verify();
    end;

    [Test]
    procedure Coaf_Edit_S1_Bool0()
    begin
        CellCoaf(true, 1, true, '=0');
        Observer.Expect('before', '1,R1');
        Observer.Expect('open', 'open;F=><>R1;A:R1;F=>R1;A:R1;');
        Observer.Expect('set', 'Y:');
        Observer.Expect('get', '&');
        Observer.Expect('id', '1:');
        Observer.Expect('part', 'R1:');
        Observer.Expect('first', 'Y,1,R1:');
        Observer.Expect('next', 'Y,2,R2:F->R2;A:R2;');
        Observer.Expect('ids', '1,2,3,4,5,6,:F->R1;A:R1;F->R2;A:R2;F->R3;A:R3;F->R4;A:R4;F->R5;A:R5;F->R6;A:R6;');
        Observer.Verify();
    end;

    [Test]
    procedure Coaf_Edit_S1_EqOrder()
    begin
        CellCoaf(true, 1, false, '=Order');
        Observer.Expect('before', '1,R1');
        Observer.Expect('open', 'open;F=><>R1;A:R1;F=>R1;A:R1;');
        Observer.Expect('set', 'Y:');
        Observer.Expect('get', '&');
        Observer.Expect('id', '1:');
        Observer.Expect('part', 'R1:');
        Observer.Expect('first', 'Y,1,R1:');
        Observer.Expect('next', 'Y,2,R2:F->R2;A:R2;');
        Observer.Expect('ids', '1,2,3,4,5,6,:F->R1;A:R1;F->R2;A:R2;F->R3;A:R3;F->R4;A:R4;F->R5;A:R5;F->R6;A:R6;');
        Observer.Verify();
    end;

    [Test]
    procedure Coaf_Edit_S1_Order()
    begin
        CellCoaf(true, 1, false, 'Order');
        Observer.Expect('before', '1,R1');
        Observer.Expect('open', 'open;F=><>R1;A:R1;F=>R1;A:R1;');
        Observer.Expect('set', 'Y:F->R2;A:R2;');
        Observer.Expect('get', 'Order&');
        Observer.Expect('id', '2:');
        Observer.Expect('part', 'R2:');
        Observer.Expect('first', 'Y,2,R2:');
        Observer.Expect('next', 'Y,5,R5:F->R5;A:R5;');
        Observer.Expect('ids', '2,5,:F->R2;A:R2;F->R5;A:R5;');
        Observer.Verify();
    end;

    [Test]
    procedure Coaf_Edit_S1_Blanket()
    begin
        CellCoaf(true, 1, false, 'Blanket Order');
        Observer.Expect('before', '1,R1');
        Observer.Expect('open', 'open;F=><>R1;A:R1;F=>R1;A:R1;');
        Observer.Expect('set', 'Y:');
        Observer.Expect('get', 'Blanket Order&');
        Observer.Expect('id', ':');
        Observer.Expect('part', ':');
        Observer.Expect('first', 'N,,:');
        Observer.Expect('next', 'N,,:');
        Observer.Expect('ids', ':');
        Observer.Verify();
    end;

    [Test]
    procedure Coaf_Edit_S3_Bool0()
    begin
        CellCoaf(true, 3, true, '=0');
        Observer.Expect('before', '3,R3');
        Observer.Expect('open', 'open;F=><>R1;A:R1;F=>R1;A:R1;F->R2;A:R2;F->R3;A:R3;');
        Observer.Expect('set', 'Y:F->R1;A:R1;');
        Observer.Expect('get', '&');
        Observer.Expect('id', '1:');
        Observer.Expect('part', 'R1:');
        Observer.Expect('first', 'Y,1,R1:');
        Observer.Expect('next', 'Y,2,R2:F->R2;A:R2;');
        Observer.Expect('ids', '1,2,3,4,5,6,:F->R1;A:R1;F->R2;A:R2;F->R3;A:R3;F->R4;A:R4;F->R5;A:R5;F->R6;A:R6;');
        Observer.Verify();
    end;

    [Test]
    procedure Coaf_Edit_S3_EqOrder()
    begin
        CellCoaf(true, 3, false, '=Order');
        Observer.Expect('before', '3,R3');
        Observer.Expect('open', 'open;F=><>R1;A:R1;F=>R1;A:R1;F->R2;A:R2;F->R3;A:R3;');
        Observer.Expect('set', 'Y:F->R1;A:R1;');
        Observer.Expect('get', '&');
        Observer.Expect('id', '1:');
        Observer.Expect('part', 'R1:');
        Observer.Expect('first', 'Y,1,R1:');
        Observer.Expect('next', 'Y,2,R2:F->R2;A:R2;');
        Observer.Expect('ids', '1,2,3,4,5,6,:F->R1;A:R1;F->R2;A:R2;F->R3;A:R3;F->R4;A:R4;F->R5;A:R5;F->R6;A:R6;');
        Observer.Verify();
    end;

    [Test]
    procedure Coaf_Edit_S3_Order()
    begin
        CellCoaf(true, 3, false, 'Order');
        Observer.Expect('before', '3,R3');
        Observer.Expect('open', 'open;F=><>R1;A:R1;F=>R1;A:R1;F->R2;A:R2;F->R3;A:R3;');
        Observer.Expect('set', 'Y:F->R2;A:R2;');
        Observer.Expect('get', 'Order&');
        Observer.Expect('id', '2:');
        Observer.Expect('part', 'R2:');
        Observer.Expect('first', 'Y,2,R2:');
        Observer.Expect('next', 'Y,5,R5:F->R5;A:R5;');
        Observer.Expect('ids', '2,5,:F->R2;A:R2;F->R5;A:R5;');
        Observer.Verify();
    end;

    [Test]
    procedure Coaf_Edit_S3_Blanket()
    begin
        CellCoaf(true, 3, false, 'Blanket Order');
        Observer.Expect('before', '3,R3');
        Observer.Expect('open', 'open;F=><>R1;A:R1;F=>R1;A:R1;F->R2;A:R2;F->R3;A:R3;');
        Observer.Expect('set', 'Y:');
        Observer.Expect('get', 'Blanket Order&');
        Observer.Expect('id', ':');
        Observer.Expect('part', ':');
        Observer.Expect('first', 'N,,:');
        Observer.Expect('next', 'N,,:');
        Observer.Expect('ids', ':');
        Observer.Verify();
    end;

    [Test]
    procedure Coaf_View_S1_Bool0()
    begin
        CellCoaf(false, 1, true, '=0');
        Observer.Expect('before', '1,R1');
        Observer.Expect('open', 'open;F=><>R1;A:R1;F=>R1;A:R1;');
        Observer.Expect('set', 'Y:');
        Observer.Expect('get', '&');
        Observer.Expect('id', '1:');
        Observer.Expect('part', 'R1:');
        Observer.Expect('first', 'Y,1,R1:');
        Observer.Expect('next', 'Y,2,R2:F->R2;A:R2;');
        Observer.Expect('ids', '1,2,3,4,5,6,:F->R1;A:R1;F->R2;A:R2;F->R3;A:R3;F->R4;A:R4;F->R5;A:R5;F->R6;A:R6;');
        Observer.Verify();
    end;

    [Test]
    procedure Coaf_View_S1_EqOrder()
    begin
        CellCoaf(false, 1, false, '=Order');
        Observer.Expect('before', '1,R1');
        Observer.Expect('open', 'open;F=><>R1;A:R1;F=>R1;A:R1;');
        Observer.Expect('set', 'Y:');
        Observer.Expect('get', '&');
        Observer.Expect('id', '1:');
        Observer.Expect('part', 'R1:');
        Observer.Expect('first', 'Y,1,R1:');
        Observer.Expect('next', 'Y,2,R2:F->R2;A:R2;');
        Observer.Expect('ids', '1,2,3,4,5,6,:F->R1;A:R1;F->R2;A:R2;F->R3;A:R3;F->R4;A:R4;F->R5;A:R5;F->R6;A:R6;');
        Observer.Verify();
    end;

    [Test]
    procedure Coaf_View_S1_Order()
    begin
        CellCoaf(false, 1, false, 'Order');
        Observer.Expect('before', '1,R1');
        Observer.Expect('open', 'open;F=><>R1;A:R1;F=>R1;A:R1;');
        Observer.Expect('set', 'Y:F->R2;A:R2;');
        Observer.Expect('get', 'Order&');
        Observer.Expect('id', '2:');
        Observer.Expect('part', 'R2:');
        Observer.Expect('first', 'Y,2,R2:');
        Observer.Expect('next', 'Y,5,R5:F->R5;A:R5;');
        Observer.Expect('ids', '2,5,:F->R2;A:R2;F->R5;A:R5;');
        Observer.Verify();
    end;

    [Test]
    procedure Coaf_View_S1_Blanket()
    begin
        CellCoaf(false, 1, false, 'Blanket Order');
        Observer.Expect('before', '1,R1');
        Observer.Expect('open', 'open;F=><>R1;A:R1;F=>R1;A:R1;');
        Observer.Expect('set', 'Y:');
        Observer.Expect('get', 'Blanket Order&');
        Observer.Expect('id', ':');
        Observer.Expect('part', ':');
        Observer.Expect('first', 'N,,:');
        Observer.Expect('next', 'N,,:');
        Observer.Expect('ids', ':');
        Observer.Verify();
    end;

    [Test]
    procedure Coaf_View_S3_Bool0()
    begin
        CellCoaf(false, 3, true, '=0');
        Observer.Expect('before', '3,R3');
        Observer.Expect('open', 'open;F=><>R1;A:R1;F=>R1;A:R1;F->R2;A:R2;F->R3;A:R3;');
        Observer.Expect('set', 'Y:F->R1;A:R1;');
        Observer.Expect('get', '&');
        Observer.Expect('id', '1:');
        Observer.Expect('part', 'R1:');
        Observer.Expect('first', 'Y,1,R1:');
        Observer.Expect('next', 'Y,2,R2:F->R2;A:R2;');
        Observer.Expect('ids', '1,2,3,4,5,6,:F->R1;A:R1;F->R2;A:R2;F->R3;A:R3;F->R4;A:R4;F->R5;A:R5;F->R6;A:R6;');
        Observer.Verify();
    end;

    [Test]
    procedure Coaf_View_S3_EqOrder()
    begin
        CellCoaf(false, 3, false, '=Order');
        Observer.Expect('before', '3,R3');
        Observer.Expect('open', 'open;F=><>R1;A:R1;F=>R1;A:R1;F->R2;A:R2;F->R3;A:R3;');
        Observer.Expect('set', 'Y:F->R1;A:R1;');
        Observer.Expect('get', '&');
        Observer.Expect('id', '1:');
        Observer.Expect('part', 'R1:');
        Observer.Expect('first', 'Y,1,R1:');
        Observer.Expect('next', 'Y,2,R2:F->R2;A:R2;');
        Observer.Expect('ids', '1,2,3,4,5,6,:F->R1;A:R1;F->R2;A:R2;F->R3;A:R3;F->R4;A:R4;F->R5;A:R5;F->R6;A:R6;');
        Observer.Verify();
    end;

    [Test]
    procedure Coaf_View_S3_Order()
    begin
        CellCoaf(false, 3, false, 'Order');
        Observer.Expect('before', '3,R3');
        Observer.Expect('open', 'open;F=><>R1;A:R1;F=>R1;A:R1;F->R2;A:R2;F->R3;A:R3;');
        Observer.Expect('set', 'Y:F->R2;A:R2;');
        Observer.Expect('get', 'Order&');
        Observer.Expect('id', '2:');
        Observer.Expect('part', 'R2:');
        Observer.Expect('first', 'Y,2,R2:');
        Observer.Expect('next', 'Y,5,R5:F->R5;A:R5;');
        Observer.Expect('ids', '2,5,:F->R2;A:R2;F->R5;A:R5;');
        Observer.Verify();
    end;

    [Test]
    procedure Coaf_View_S3_Blanket()
    begin
        CellCoaf(false, 3, false, 'Blanket Order');
        Observer.Expect('before', '3,R3');
        Observer.Expect('open', 'open;F=><>R1;A:R1;F=>R1;A:R1;F->R2;A:R2;F->R3;A:R3;');
        Observer.Expect('set', 'Y:');
        Observer.Expect('get', 'Blanket Order&');
        Observer.Expect('id', ':');
        Observer.Expect('part', ':');
        Observer.Expect('first', 'N,,:');
        Observer.Expect('next', 'N,,:');
        Observer.Expect('ids', ':');
        Observer.Verify();
    end;

    [Test]
    procedure Ct_Edit_S1_Bool0()
    begin
        CellCt(true, 1, true, '=0');
        Observer.Expect('before', '1,R1');
        Observer.Expect('open', 'C:;Done:;Enq;C:R1;Done:R1;Enq;C:R1;Done:R1;Enq;');
        Observer.Expect('set', 'Y:');
        Observer.Expect('get', '&');
        Observer.Expect('id', '1:');
        Observer.Expect('part', 'R1:');
        Observer.Expect('first', 'Y,1,R1:');
        Observer.Expect('next', 'Y,2,R2:C:R2;Done:R2;Enq;');
        Observer.Expect('ids', '1,2,3,4,5,6,:C:R1;Done:R1;Enq;C:R2;Done:R2;Enq;C:R3;Done:R3;Enq;C:R4;Done:R4;Enq;C:R5;Done:R5;Enq;C:R6;Done:R6;Enq;');
        Observer.Verify();
    end;

    [Test]
    procedure Ct_Edit_S1_EqOrder()
    begin
        CellCt(true, 1, false, '=Order');
        Observer.Expect('before', '1,R1');
        Observer.Expect('open', 'C:;Done:;Enq;C:R1;Done:R1;Enq;C:R1;Done:R1;Enq;');
        Observer.Expect('set', 'Y:');
        Observer.Expect('get', '&');
        Observer.Expect('id', '1:');
        Observer.Expect('part', 'R1:');
        Observer.Expect('first', 'Y,1,R1:');
        Observer.Expect('next', 'Y,2,R2:C:R2;Done:R2;Enq;');
        Observer.Expect('ids', '1,2,3,4,5,6,:C:R1;Done:R1;Enq;C:R2;Done:R2;Enq;C:R3;Done:R3;Enq;C:R4;Done:R4;Enq;C:R5;Done:R5;Enq;C:R6;Done:R6;Enq;');
        Observer.Verify();
    end;

    [Test]
    procedure Ct_Edit_S1_Order()
    begin
        CellCt(true, 1, false, 'Order');
        Observer.Expect('before', '1,R1');
        Observer.Expect('open', 'C:;Done:;Enq;C:R1;Done:R1;Enq;C:R1;Done:R1;Enq;');
        Observer.Expect('set', 'Y:C:R2;Done:R2;Enq;');
        Observer.Expect('get', 'Order&');
        Observer.Expect('id', '2:');
        Observer.Expect('part', 'R2:');
        Observer.Expect('first', 'Y,2,R2:');
        Observer.Expect('next', 'Y,5,R5:C:R5;Done:R5;Enq;');
        Observer.Expect('ids', '2,5,:C:R2;Done:R2;Enq;C:R5;Done:R5;Enq;');
        Observer.Verify();
    end;

    [Test]
    procedure Ct_Edit_S1_Blanket()
    begin
        CellCt(true, 1, false, 'Blanket Order');
        Observer.Expect('before', '1,R1');
        Observer.Expect('open', 'C:;Done:;Enq;C:R1;Done:R1;Enq;C:R1;Done:R1;Enq;');
        Observer.Expect('set', 'Y:C:;Done:;Enq;');
        Observer.Expect('get', 'Blanket Order&');
        Observer.Expect('id', ':');
        Observer.Expect('part', ':');
        Observer.Expect('first', 'N,,:');
        Observer.Expect('next', 'N,,:');
        Observer.Expect('ids', ':');
        Observer.Verify();
    end;

    [Test]
    procedure Ct_Edit_S3_Bool0()
    begin
        CellCt(true, 3, true, '=0');
        Observer.Expect('before', '3,R3');
        Observer.Expect('open', 'C:;Done:;Enq;C:R1;Done:R1;Enq;C:R1;Done:R1;Enq;C:R2;Done:R2;Enq;C:R3;Done:R3;Enq;');
        Observer.Expect('set', 'Y:C:R1;Done:R1;Enq;');
        Observer.Expect('get', '&');
        Observer.Expect('id', '1:');
        Observer.Expect('part', 'R1:');
        Observer.Expect('first', 'Y,1,R1:');
        Observer.Expect('next', 'Y,2,R2:C:R2;Done:R2;Enq;');
        Observer.Expect('ids', '1,2,3,4,5,6,:C:R1;Done:R1;Enq;C:R2;Done:R2;Enq;C:R3;Done:R3;Enq;C:R4;Done:R4;Enq;C:R5;Done:R5;Enq;C:R6;Done:R6;Enq;');
        Observer.Verify();
    end;

    [Test]
    procedure Ct_Edit_S3_EqOrder()
    begin
        CellCt(true, 3, false, '=Order');
        Observer.Expect('before', '3,R3');
        Observer.Expect('open', 'C:;Done:;Enq;C:R1;Done:R1;Enq;C:R1;Done:R1;Enq;C:R2;Done:R2;Enq;C:R3;Done:R3;Enq;');
        Observer.Expect('set', 'Y:C:R1;Done:R1;Enq;');
        Observer.Expect('get', '&');
        Observer.Expect('id', '1:');
        Observer.Expect('part', 'R1:');
        Observer.Expect('first', 'Y,1,R1:');
        Observer.Expect('next', 'Y,2,R2:C:R2;Done:R2;Enq;');
        Observer.Expect('ids', '1,2,3,4,5,6,:C:R1;Done:R1;Enq;C:R2;Done:R2;Enq;C:R3;Done:R3;Enq;C:R4;Done:R4;Enq;C:R5;Done:R5;Enq;C:R6;Done:R6;Enq;');
        Observer.Verify();
    end;

    [Test]
    procedure Ct_Edit_S3_Order()
    begin
        CellCt(true, 3, false, 'Order');
        Observer.Expect('before', '3,R3');
        Observer.Expect('open', 'C:;Done:;Enq;C:R1;Done:R1;Enq;C:R1;Done:R1;Enq;C:R2;Done:R2;Enq;C:R3;Done:R3;Enq;');
        Observer.Expect('set', 'Y:C:R2;Done:R2;Enq;');
        Observer.Expect('get', 'Order&');
        Observer.Expect('id', '2:');
        Observer.Expect('part', 'R2:');
        Observer.Expect('first', 'Y,2,R2:');
        Observer.Expect('next', 'Y,5,R5:C:R5;Done:R5;Enq;');
        Observer.Expect('ids', '2,5,:C:R2;Done:R2;Enq;C:R5;Done:R5;Enq;');
        Observer.Verify();
    end;

    [Test]
    procedure Ct_Edit_S3_Blanket()
    begin
        CellCt(true, 3, false, 'Blanket Order');
        Observer.Expect('before', '3,R3');
        Observer.Expect('open', 'C:;Done:;Enq;C:R1;Done:R1;Enq;C:R1;Done:R1;Enq;C:R2;Done:R2;Enq;C:R3;Done:R3;Enq;');
        Observer.Expect('set', 'Y:C:;Done:;Enq;');
        Observer.Expect('get', 'Blanket Order&');
        Observer.Expect('id', ':');
        Observer.Expect('part', ':');
        Observer.Expect('first', 'N,,:');
        Observer.Expect('next', 'N,,:');
        Observer.Expect('ids', ':');
        Observer.Verify();
    end;

    [Test]
    procedure Ct_View_S1_Bool0()
    begin
        CellCt(false, 1, true, '=0');
        Observer.Expect('before', '1,R1');
        Observer.Expect('open', 'C:;Done:;Enq;C:R1;Done:R1;Enq;C:R1;Done:R1;Enq;');
        Observer.Expect('set', 'Y:');
        Observer.Expect('get', '&');
        Observer.Expect('id', '1:');
        Observer.Expect('part', 'R1:');
        Observer.Expect('first', 'Y,1,R1:');
        Observer.Expect('next', 'Y,2,R2:C:R2;Done:R2;Enq;');
        Observer.Expect('ids', '1,2,3,4,5,6,:C:R1;Done:R1;Enq;C:R2;Done:R2;Enq;C:R3;Done:R3;Enq;C:R4;Done:R4;Enq;C:R5;Done:R5;Enq;C:R6;Done:R6;Enq;');
        Observer.Verify();
    end;

    [Test]
    procedure Ct_View_S1_EqOrder()
    begin
        CellCt(false, 1, false, '=Order');
        Observer.Expect('before', '1,R1');
        Observer.Expect('open', 'C:;Done:;Enq;C:R1;Done:R1;Enq;C:R1;Done:R1;Enq;');
        Observer.Expect('set', 'Y:');
        Observer.Expect('get', '&');
        Observer.Expect('id', '1:');
        Observer.Expect('part', 'R1:');
        Observer.Expect('first', 'Y,1,R1:');
        Observer.Expect('next', 'Y,2,R2:C:R2;Done:R2;Enq;');
        Observer.Expect('ids', '1,2,3,4,5,6,:C:R1;Done:R1;Enq;C:R2;Done:R2;Enq;C:R3;Done:R3;Enq;C:R4;Done:R4;Enq;C:R5;Done:R5;Enq;C:R6;Done:R6;Enq;');
        Observer.Verify();
    end;

    [Test]
    procedure Ct_View_S1_Order()
    begin
        CellCt(false, 1, false, 'Order');
        Observer.Expect('before', '1,R1');
        Observer.Expect('open', 'C:;Done:;Enq;C:R1;Done:R1;Enq;C:R1;Done:R1;Enq;');
        Observer.Expect('set', 'Y:C:R2;Done:R2;Enq;');
        Observer.Expect('get', 'Order&');
        Observer.Expect('id', '2:');
        Observer.Expect('part', 'R2:');
        Observer.Expect('first', 'Y,2,R2:');
        Observer.Expect('next', 'Y,5,R5:C:R5;Done:R5;Enq;');
        Observer.Expect('ids', '2,5,:C:R2;Done:R2;Enq;C:R5;Done:R5;Enq;');
        Observer.Verify();
    end;

    [Test]
    procedure Ct_View_S1_Blanket()
    begin
        CellCt(false, 1, false, 'Blanket Order');
        Observer.Expect('before', '1,R1');
        Observer.Expect('open', 'C:;Done:;Enq;C:R1;Done:R1;Enq;C:R1;Done:R1;Enq;');
        Observer.Expect('set', 'Y:C:;Done:;Enq;');
        Observer.Expect('get', 'Blanket Order&');
        Observer.Expect('id', ':');
        Observer.Expect('part', ':');
        Observer.Expect('first', 'N,,:');
        Observer.Expect('next', 'N,,:');
        Observer.Expect('ids', ':');
        Observer.Verify();
    end;

    [Test]
    procedure Ct_View_S3_Bool0()
    begin
        CellCt(false, 3, true, '=0');
        Observer.Expect('before', '3,R3');
        Observer.Expect('open', 'C:;Done:;Enq;C:R1;Done:R1;Enq;C:R1;Done:R1;Enq;C:R2;Done:R2;Enq;C:R3;Done:R3;Enq;');
        Observer.Expect('set', 'Y:C:R1;Done:R1;Enq;');
        Observer.Expect('get', '&');
        Observer.Expect('id', '1:');
        Observer.Expect('part', 'R1:');
        Observer.Expect('first', 'Y,1,R1:');
        Observer.Expect('next', 'Y,2,R2:C:R2;Done:R2;Enq;');
        Observer.Expect('ids', '1,2,3,4,5,6,:C:R1;Done:R1;Enq;C:R2;Done:R2;Enq;C:R3;Done:R3;Enq;C:R4;Done:R4;Enq;C:R5;Done:R5;Enq;C:R6;Done:R6;Enq;');
        Observer.Verify();
    end;

    [Test]
    procedure Ct_View_S3_EqOrder()
    begin
        CellCt(false, 3, false, '=Order');
        Observer.Expect('before', '3,R3');
        Observer.Expect('open', 'C:;Done:;Enq;C:R1;Done:R1;Enq;C:R1;Done:R1;Enq;C:R2;Done:R2;Enq;C:R3;Done:R3;Enq;');
        Observer.Expect('set', 'Y:C:R1;Done:R1;Enq;');
        Observer.Expect('get', '&');
        Observer.Expect('id', '1:');
        Observer.Expect('part', 'R1:');
        Observer.Expect('first', 'Y,1,R1:');
        Observer.Expect('next', 'Y,2,R2:C:R2;Done:R2;Enq;');
        Observer.Expect('ids', '1,2,3,4,5,6,:C:R1;Done:R1;Enq;C:R2;Done:R2;Enq;C:R3;Done:R3;Enq;C:R4;Done:R4;Enq;C:R5;Done:R5;Enq;C:R6;Done:R6;Enq;');
        Observer.Verify();
    end;

    [Test]
    procedure Ct_View_S3_Order()
    begin
        CellCt(false, 3, false, 'Order');
        Observer.Expect('before', '3,R3');
        Observer.Expect('open', 'C:;Done:;Enq;C:R1;Done:R1;Enq;C:R1;Done:R1;Enq;C:R2;Done:R2;Enq;C:R3;Done:R3;Enq;');
        Observer.Expect('set', 'Y:C:R2;Done:R2;Enq;');
        Observer.Expect('get', 'Order&');
        Observer.Expect('id', '2:');
        Observer.Expect('part', 'R2:');
        Observer.Expect('first', 'Y,2,R2:');
        Observer.Expect('next', 'Y,5,R5:C:R5;Done:R5;Enq;');
        Observer.Expect('ids', '2,5,:C:R2;Done:R2;Enq;C:R5;Done:R5;Enq;');
        Observer.Verify();
    end;

    [Test]
    procedure Ct_View_S3_Blanket()
    begin
        CellCt(false, 3, false, 'Blanket Order');
        Observer.Expect('before', '3,R3');
        Observer.Expect('open', 'C:;Done:;Enq;C:R1;Done:R1;Enq;C:R1;Done:R1;Enq;C:R2;Done:R2;Enq;C:R3;Done:R3;Enq;');
        Observer.Expect('set', 'Y:C:;Done:;Enq;');
        Observer.Expect('get', 'Blanket Order&');
        Observer.Expect('id', ':');
        Observer.Expect('part', ':');
        Observer.Expect('first', 'N,,:');
        Observer.Expect('next', 'N,,:');
        Observer.Expect('ids', ':');
        Observer.Verify();
    end;

    [Test]
    procedure Lc_Edit_S1_Bool0()
    begin
        CellLc(true, 1, true, '=0');
        Observer.Expect('before', '1,R1');
        Observer.Expect('open', 'C:;C:R1;C:R1;');
        Observer.Expect('set', 'Y:');
        Observer.Expect('get', '&');
        Observer.Expect('id', '1:');
        Observer.Expect('part', 'R1:');
        Observer.Expect('first', 'Y,1,R1:');
        Observer.Expect('next', 'Y,2,R2:C:R2;');
        Observer.Expect('ids', '1,2,3,4,5,6,:C:R1;C:R2;C:R3;C:R4;C:R5;C:R6;');
        Observer.Verify();
    end;

    [Test]
    procedure Lc_Edit_S1_EqOrder()
    begin
        CellLc(true, 1, false, '=Order');
        Observer.Expect('before', '1,R1');
        Observer.Expect('open', 'C:;C:R1;C:R1;');
        Observer.Expect('set', 'Y:');
        Observer.Expect('get', '&');
        Observer.Expect('id', '1:');
        Observer.Expect('part', 'R1:');
        Observer.Expect('first', 'Y,1,R1:');
        Observer.Expect('next', 'Y,2,R2:C:R2;');
        Observer.Expect('ids', '1,2,3,4,5,6,:C:R1;C:R2;C:R3;C:R4;C:R5;C:R6;');
        Observer.Verify();
    end;

    [Test]
    procedure Lc_Edit_S1_Order()
    begin
        CellLc(true, 1, false, 'Order');
        Observer.Expect('before', '1,R1');
        Observer.Expect('open', 'C:;C:R1;C:R1;');
        Observer.Expect('set', 'Y:C:R2;');
        Observer.Expect('get', 'Order&');
        Observer.Expect('id', '2:');
        Observer.Expect('part', 'R2:');
        Observer.Expect('first', 'Y,2,R2:');
        Observer.Expect('next', 'Y,5,R5:C:R5;');
        Observer.Expect('ids', '2,5,:C:R2;C:R5;');
        Observer.Verify();
    end;

    [Test]
    procedure Lc_Edit_S1_Blanket()
    begin
        CellLc(true, 1, false, 'Blanket Order');
        Observer.Expect('before', '1,R1');
        Observer.Expect('open', 'C:;C:R1;C:R1;');
        Observer.Expect('set', 'Y:C:;');
        Observer.Expect('get', 'Blanket Order&');
        Observer.Expect('id', ':');
        Observer.Expect('part', ':');
        Observer.Expect('first', 'N,,:');
        Observer.Expect('next', 'N,,:');
        Observer.Expect('ids', ':');
        Observer.Verify();
    end;

    [Test]
    procedure Lc_Edit_S3_Bool0()
    begin
        CellLc(true, 3, true, '=0');
        Observer.Expect('before', '3,R3');
        Observer.Expect('open', 'C:;C:R1;C:R1;C:R2;C:R3;');
        Observer.Expect('set', 'Y:C:R1;');
        Observer.Expect('get', '&');
        Observer.Expect('id', '1:');
        Observer.Expect('part', 'R1:');
        Observer.Expect('first', 'Y,1,R1:');
        Observer.Expect('next', 'Y,2,R2:C:R2;');
        Observer.Expect('ids', '1,2,3,4,5,6,:C:R1;C:R2;C:R3;C:R4;C:R5;C:R6;');
        Observer.Verify();
    end;

    [Test]
    procedure Lc_Edit_S3_EqOrder()
    begin
        CellLc(true, 3, false, '=Order');
        Observer.Expect('before', '3,R3');
        Observer.Expect('open', 'C:;C:R1;C:R1;C:R2;C:R3;');
        Observer.Expect('set', 'Y:C:R1;');
        Observer.Expect('get', '&');
        Observer.Expect('id', '1:');
        Observer.Expect('part', 'R1:');
        Observer.Expect('first', 'Y,1,R1:');
        Observer.Expect('next', 'Y,2,R2:C:R2;');
        Observer.Expect('ids', '1,2,3,4,5,6,:C:R1;C:R2;C:R3;C:R4;C:R5;C:R6;');
        Observer.Verify();
    end;

    [Test]
    procedure Lc_Edit_S3_Order()
    begin
        CellLc(true, 3, false, 'Order');
        Observer.Expect('before', '3,R3');
        Observer.Expect('open', 'C:;C:R1;C:R1;C:R2;C:R3;');
        Observer.Expect('set', 'Y:C:R2;');
        Observer.Expect('get', 'Order&');
        Observer.Expect('id', '2:');
        Observer.Expect('part', 'R2:');
        Observer.Expect('first', 'Y,2,R2:');
        Observer.Expect('next', 'Y,5,R5:C:R5;');
        Observer.Expect('ids', '2,5,:C:R2;C:R5;');
        Observer.Verify();
    end;

    [Test]
    procedure Lc_Edit_S3_Blanket()
    begin
        CellLc(true, 3, false, 'Blanket Order');
        Observer.Expect('before', '3,R3');
        Observer.Expect('open', 'C:;C:R1;C:R1;C:R2;C:R3;');
        Observer.Expect('set', 'Y:C:;');
        Observer.Expect('get', 'Blanket Order&');
        Observer.Expect('id', ':');
        Observer.Expect('part', ':');
        Observer.Expect('first', 'N,,:');
        Observer.Expect('next', 'N,,:');
        Observer.Expect('ids', ':');
        Observer.Verify();
    end;

    [Test]
    procedure Lc_View_S1_Bool0()
    begin
        CellLc(false, 1, true, '=0');
        Observer.Expect('before', '1,R1');
        Observer.Expect('open', 'C:;C:R1;C:R1;');
        Observer.Expect('set', 'Y:');
        Observer.Expect('get', '&');
        Observer.Expect('id', '1:');
        Observer.Expect('part', 'R1:');
        Observer.Expect('first', 'Y,1,R1:');
        Observer.Expect('next', 'Y,2,R2:C:R2;');
        Observer.Expect('ids', '1,2,3,4,5,6,:C:R1;C:R2;C:R3;C:R4;C:R5;C:R6;');
        Observer.Verify();
    end;

    [Test]
    procedure Lc_View_S1_EqOrder()
    begin
        CellLc(false, 1, false, '=Order');
        Observer.Expect('before', '1,R1');
        Observer.Expect('open', 'C:;C:R1;C:R1;');
        Observer.Expect('set', 'Y:');
        Observer.Expect('get', '&');
        Observer.Expect('id', '1:');
        Observer.Expect('part', 'R1:');
        Observer.Expect('first', 'Y,1,R1:');
        Observer.Expect('next', 'Y,2,R2:C:R2;');
        Observer.Expect('ids', '1,2,3,4,5,6,:C:R1;C:R2;C:R3;C:R4;C:R5;C:R6;');
        Observer.Verify();
    end;

    [Test]
    procedure Lc_View_S1_Order()
    begin
        CellLc(false, 1, false, 'Order');
        Observer.Expect('before', '1,R1');
        Observer.Expect('open', 'C:;C:R1;C:R1;');
        Observer.Expect('set', 'Y:C:R2;');
        Observer.Expect('get', 'Order&');
        Observer.Expect('id', '2:');
        Observer.Expect('part', 'R2:');
        Observer.Expect('first', 'Y,2,R2:');
        Observer.Expect('next', 'Y,5,R5:C:R5;');
        Observer.Expect('ids', '2,5,:C:R2;C:R5;');
        Observer.Verify();
    end;

    [Test]
    procedure Lc_View_S1_Blanket()
    begin
        CellLc(false, 1, false, 'Blanket Order');
        Observer.Expect('before', '1,R1');
        Observer.Expect('open', 'C:;C:R1;C:R1;');
        Observer.Expect('set', 'Y:C:;');
        Observer.Expect('get', 'Blanket Order&');
        Observer.Expect('id', ':');
        Observer.Expect('part', ':');
        Observer.Expect('first', 'N,,:');
        Observer.Expect('next', 'N,,:');
        Observer.Expect('ids', ':');
        Observer.Verify();
    end;

    [Test]
    procedure Lc_View_S3_Bool0()
    begin
        CellLc(false, 3, true, '=0');
        Observer.Expect('before', '3,R3');
        Observer.Expect('open', 'C:;C:R1;C:R1;C:R2;C:R3;');
        Observer.Expect('set', 'Y:C:R1;');
        Observer.Expect('get', '&');
        Observer.Expect('id', '1:');
        Observer.Expect('part', 'R1:');
        Observer.Expect('first', 'Y,1,R1:');
        Observer.Expect('next', 'Y,2,R2:C:R2;');
        Observer.Expect('ids', '1,2,3,4,5,6,:C:R1;C:R2;C:R3;C:R4;C:R5;C:R6;');
        Observer.Verify();
    end;

    [Test]
    procedure Lc_View_S3_EqOrder()
    begin
        CellLc(false, 3, false, '=Order');
        Observer.Expect('before', '3,R3');
        Observer.Expect('open', 'C:;C:R1;C:R1;C:R2;C:R3;');
        Observer.Expect('set', 'Y:C:R1;');
        Observer.Expect('get', '&');
        Observer.Expect('id', '1:');
        Observer.Expect('part', 'R1:');
        Observer.Expect('first', 'Y,1,R1:');
        Observer.Expect('next', 'Y,2,R2:C:R2;');
        Observer.Expect('ids', '1,2,3,4,5,6,:C:R1;C:R2;C:R3;C:R4;C:R5;C:R6;');
        Observer.Verify();
    end;

    [Test]
    procedure Lc_View_S3_Order()
    begin
        CellLc(false, 3, false, 'Order');
        Observer.Expect('before', '3,R3');
        Observer.Expect('open', 'C:;C:R1;C:R1;C:R2;C:R3;');
        Observer.Expect('set', 'Y:C:R2;');
        Observer.Expect('get', 'Order&');
        Observer.Expect('id', '2:');
        Observer.Expect('part', 'R2:');
        Observer.Expect('first', 'Y,2,R2:');
        Observer.Expect('next', 'Y,5,R5:C:R5;');
        Observer.Expect('ids', '2,5,:C:R2;C:R5;');
        Observer.Verify();
    end;

    [Test]
    procedure Lc_View_S3_Blanket()
    begin
        CellLc(false, 3, false, 'Blanket Order');
        Observer.Expect('before', '3,R3');
        Observer.Expect('open', 'C:;C:R1;C:R1;C:R2;C:R3;');
        Observer.Expect('set', 'Y:C:;');
        Observer.Expect('get', 'Blanket Order&');
        Observer.Expect('id', ':');
        Observer.Expect('part', ':');
        Observer.Expect('first', 'N,,:');
        Observer.Expect('next', 'N,,:');
        Observer.Expect('ids', ':');
        Observer.Verify();
    end;

    [Test]
    procedure Lf_Edit_S1_Bool0()
    begin
        CellLf(true, 1, true, '=0');
        Observer.Expect('before', '1,R1');
        Observer.Expect('open', 'F=><>R1;F=>>R1;');
        Observer.Expect('set', 'Y:');
        Observer.Expect('get', '&');
        Observer.Expect('id', '1:');
        Observer.Expect('part', 'R1:');
        Observer.Expect('first', 'Y,1,R1:');
        Observer.Expect('next', 'Y,2,R2:F=><>R2;');
        Observer.Expect('ids', '1,2,3,4,5,6,:F=><>R1;F=><>R2;F=><>R3;F=><>R4;F=><>R5;F=><>R6;');
        Observer.Verify();
    end;

    [Test]
    procedure Lf_Edit_S1_EqOrder()
    begin
        CellLf(true, 1, false, '=Order');
        Observer.Expect('before', '1,R1');
        Observer.Expect('open', 'F=><>R1;F=>>R1;');
        Observer.Expect('set', 'Y:');
        Observer.Expect('get', '&');
        Observer.Expect('id', '1:');
        Observer.Expect('part', 'R1:');
        Observer.Expect('first', 'Y,1,R1:');
        Observer.Expect('next', 'Y,2,R2:F=><>R2;');
        Observer.Expect('ids', '1,2,3,4,5,6,:F=><>R1;F=><>R2;F=><>R3;F=><>R4;F=><>R5;F=><>R6;');
        Observer.Verify();
    end;

    [Test]
    procedure Lf_Edit_S1_Order()
    begin
        CellLf(true, 1, false, 'Order');
        Observer.Expect('before', '1,R1');
        Observer.Expect('open', 'F=><>R1;F=>>R1;');
        Observer.Expect('set', 'Y:F=><>R2;');
        Observer.Expect('get', 'Order&');
        Observer.Expect('id', '2:');
        Observer.Expect('part', 'R2:');
        Observer.Expect('first', 'Y,2,R2:');
        Observer.Expect('next', 'Y,5,R5:F=><>R5;');
        Observer.Expect('ids', '2,5,:F=><>R2;F=><>R5;');
        Observer.Verify();
    end;

    [Test]
    procedure Lf_Edit_S1_Blanket()
    begin
        CellLf(true, 1, false, 'Blanket Order');
        Observer.Expect('before', '1,R1');
        Observer.Expect('open', 'F=><>R1;F=>>R1;');
        Observer.Expect('set', 'Y:');
        Observer.Expect('get', 'Blanket Order&');
        Observer.Expect('id', ':');
        Observer.Expect('part', ':');
        Observer.Expect('first', 'N,,:');
        Observer.Expect('next', 'N,,:');
        Observer.Expect('ids', ':');
        Observer.Verify();
    end;

    [Test]
    procedure Lf_Edit_S3_Bool0()
    begin
        CellLf(true, 3, true, '=0');
        Observer.Expect('before', '3,R3');
        Observer.Expect('open', 'F=><>R1;F=>>R1;F=><>R2;F=><>R3;');
        Observer.Expect('set', 'Y:F=><>R1;');
        Observer.Expect('get', '&');
        Observer.Expect('id', '1:');
        Observer.Expect('part', 'R1:');
        Observer.Expect('first', 'Y,1,R1:');
        Observer.Expect('next', 'Y,2,R2:F=><>R2;');
        Observer.Expect('ids', '1,2,3,4,5,6,:F=><>R1;F=><>R2;F=><>R3;F=><>R4;F=><>R5;F=><>R6;');
        Observer.Verify();
    end;

    [Test]
    procedure Lf_Edit_S3_EqOrder()
    begin
        CellLf(true, 3, false, '=Order');
        Observer.Expect('before', '3,R3');
        Observer.Expect('open', 'F=><>R1;F=>>R1;F=><>R2;F=><>R3;');
        Observer.Expect('set', 'Y:F=><>R1;');
        Observer.Expect('get', '&');
        Observer.Expect('id', '1:');
        Observer.Expect('part', 'R1:');
        Observer.Expect('first', 'Y,1,R1:');
        Observer.Expect('next', 'Y,2,R2:F=><>R2;');
        Observer.Expect('ids', '1,2,3,4,5,6,:F=><>R1;F=><>R2;F=><>R3;F=><>R4;F=><>R5;F=><>R6;');
        Observer.Verify();
    end;

    [Test]
    procedure Lf_Edit_S3_Order()
    begin
        CellLf(true, 3, false, 'Order');
        Observer.Expect('before', '3,R3');
        Observer.Expect('open', 'F=><>R1;F=>>R1;F=><>R2;F=><>R3;');
        Observer.Expect('set', 'Y:F=><>R2;');
        Observer.Expect('get', 'Order&');
        Observer.Expect('id', '2:');
        Observer.Expect('part', 'R2:');
        Observer.Expect('first', 'Y,2,R2:');
        Observer.Expect('next', 'Y,5,R5:F=><>R5;');
        Observer.Expect('ids', '2,5,:F=><>R2;F=><>R5;');
        Observer.Verify();
    end;

    [Test]
    procedure Lf_Edit_S3_Blanket()
    begin
        CellLf(true, 3, false, 'Blanket Order');
        Observer.Expect('before', '3,R3');
        Observer.Expect('open', 'F=><>R1;F=>>R1;F=><>R2;F=><>R3;');
        Observer.Expect('set', 'Y:');
        Observer.Expect('get', 'Blanket Order&');
        Observer.Expect('id', ':');
        Observer.Expect('part', ':');
        Observer.Expect('first', 'N,,:');
        Observer.Expect('next', 'N,,:');
        Observer.Expect('ids', ':');
        Observer.Verify();
    end;

    [Test]
    procedure Lf_View_S1_Bool0()
    begin
        CellLf(false, 1, true, '=0');
        Observer.Expect('before', '1,R1');
        Observer.Expect('open', 'F=><>R1;F=>>R1;');
        Observer.Expect('set', 'Y:');
        Observer.Expect('get', '&');
        Observer.Expect('id', '1:');
        Observer.Expect('part', 'R1:');
        Observer.Expect('first', 'Y,1,R1:');
        Observer.Expect('next', 'Y,2,R2:F=><>R2;');
        Observer.Expect('ids', '1,2,3,4,5,6,:F=><>R1;F=><>R2;F=><>R3;F=><>R4;F=><>R5;F=><>R6;');
        Observer.Verify();
    end;

    [Test]
    procedure Lf_View_S1_EqOrder()
    begin
        CellLf(false, 1, false, '=Order');
        Observer.Expect('before', '1,R1');
        Observer.Expect('open', 'F=><>R1;F=>>R1;');
        Observer.Expect('set', 'Y:');
        Observer.Expect('get', '&');
        Observer.Expect('id', '1:');
        Observer.Expect('part', 'R1:');
        Observer.Expect('first', 'Y,1,R1:');
        Observer.Expect('next', 'Y,2,R2:F=><>R2;');
        Observer.Expect('ids', '1,2,3,4,5,6,:F=><>R1;F=><>R2;F=><>R3;F=><>R4;F=><>R5;F=><>R6;');
        Observer.Verify();
    end;

    [Test]
    procedure Lf_View_S1_Order()
    begin
        CellLf(false, 1, false, 'Order');
        Observer.Expect('before', '1,R1');
        Observer.Expect('open', 'F=><>R1;F=>>R1;');
        Observer.Expect('set', 'Y:F=><>R2;');
        Observer.Expect('get', 'Order&');
        Observer.Expect('id', '2:');
        Observer.Expect('part', 'R2:');
        Observer.Expect('first', 'Y,2,R2:');
        Observer.Expect('next', 'Y,5,R5:F=><>R5;');
        Observer.Expect('ids', '2,5,:F=><>R2;F=><>R5;');
        Observer.Verify();
    end;

    [Test]
    procedure Lf_View_S1_Blanket()
    begin
        CellLf(false, 1, false, 'Blanket Order');
        Observer.Expect('before', '1,R1');
        Observer.Expect('open', 'F=><>R1;F=>>R1;');
        Observer.Expect('set', 'Y:');
        Observer.Expect('get', 'Blanket Order&');
        Observer.Expect('id', ':');
        Observer.Expect('part', ':');
        Observer.Expect('first', 'N,,:');
        Observer.Expect('next', 'N,,:');
        Observer.Expect('ids', ':');
        Observer.Verify();
    end;

    [Test]
    procedure Lf_View_S3_Bool0()
    begin
        CellLf(false, 3, true, '=0');
        Observer.Expect('before', '3,R3');
        Observer.Expect('open', 'F=><>R1;F=>>R1;F=><>R2;F=><>R3;');
        Observer.Expect('set', 'Y:F=><>R1;');
        Observer.Expect('get', '&');
        Observer.Expect('id', '1:');
        Observer.Expect('part', 'R1:');
        Observer.Expect('first', 'Y,1,R1:');
        Observer.Expect('next', 'Y,2,R2:F=><>R2;');
        Observer.Expect('ids', '1,2,3,4,5,6,:F=><>R1;F=><>R2;F=><>R3;F=><>R4;F=><>R5;F=><>R6;');
        Observer.Verify();
    end;

    [Test]
    procedure Lf_View_S3_EqOrder()
    begin
        CellLf(false, 3, false, '=Order');
        Observer.Expect('before', '3,R3');
        Observer.Expect('open', 'F=><>R1;F=>>R1;F=><>R2;F=><>R3;');
        Observer.Expect('set', 'Y:F=><>R1;');
        Observer.Expect('get', '&');
        Observer.Expect('id', '1:');
        Observer.Expect('part', 'R1:');
        Observer.Expect('first', 'Y,1,R1:');
        Observer.Expect('next', 'Y,2,R2:F=><>R2;');
        Observer.Expect('ids', '1,2,3,4,5,6,:F=><>R1;F=><>R2;F=><>R3;F=><>R4;F=><>R5;F=><>R6;');
        Observer.Verify();
    end;

    [Test]
    procedure Lf_View_S3_Order()
    begin
        CellLf(false, 3, false, 'Order');
        Observer.Expect('before', '3,R3');
        Observer.Expect('open', 'F=><>R1;F=>>R1;F=><>R2;F=><>R3;');
        Observer.Expect('set', 'Y:F=><>R2;');
        Observer.Expect('get', 'Order&');
        Observer.Expect('id', '2:');
        Observer.Expect('part', 'R2:');
        Observer.Expect('first', 'Y,2,R2:');
        Observer.Expect('next', 'Y,5,R5:F=><>R5;');
        Observer.Expect('ids', '2,5,:F=><>R2;F=><>R5;');
        Observer.Verify();
    end;

    [Test]
    procedure Lf_View_S3_Blanket()
    begin
        CellLf(false, 3, false, 'Blanket Order');
        Observer.Expect('before', '3,R3');
        Observer.Expect('open', 'F=><>R1;F=>>R1;F=><>R2;F=><>R3;');
        Observer.Expect('set', 'Y:');
        Observer.Expect('get', 'Blanket Order&');
        Observer.Expect('id', ':');
        Observer.Expect('part', ':');
        Observer.Expect('first', 'N,,:');
        Observer.Expect('next', 'N,,:');
        Observer.Expect('ids', ':');
        Observer.Verify();
    end;
}
