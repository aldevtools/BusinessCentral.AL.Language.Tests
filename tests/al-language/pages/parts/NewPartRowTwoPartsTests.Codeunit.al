// Scope: in-scope. Fixtures used: Probe Observer (codeunit 69160); own fixtures in NewPartRowTwoPartsObjects.al.
// BC Documentation: https://learn.microsoft.com/dynamics365/business-central/dev-itpro/developer/methods-auto/page/page-update-method
// CurrPage.Update in the OnValidate of a control on a new row of a list part (al-runner 11498), on a Card host.
// Two, TwoBoth: the host has a second list part over the same lines and a FactBox. NC, NCBoth: the list part has no
// OnAfterGetCurrRecord. Both = UpdatePropagation Both on the list part. HostChanged: the OnValidate changes the host's stored row
// before the update. Cells: <host>_<stored rows>Rows[_On<row New() is called on>]_Update<argument>_<host row>[_<call before the close>].
// Follows NewPartRowNoReadTests.Codeunit.al and NewPartRowUpdateTests.Codeunit.al (one part on each host).
// Probe: measured on a local Business Central 28.5; the CI run measures 27.5, 28.5 and 29.0.
// BC versions: 27, 28, 29

codeunit 52542 "NPX Two Parts Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Log: Codeunit "NPX TP Log";
        Observer: Codeunit "Probe Observer";

    local procedure Initialize(Rows: Integer; SaveArg: Boolean; Caller: Text)
    var
        Head: Record "NPX TP Head";
        Line: Record "NPX TP Line";
        i: Integer;
    begin
        Clear(Observer);
        Line.DeleteAll(false);
        Head.DeleteAll(false);
        Head."No." := 'H1';
        Head.Total := 1;
        Head.Insert(false);
        for i := 1 to Rows do begin
            Line.Init();
            Line."Doc No." := 'H1';
            Line."Line No." := i * 10000;
            Line.Item := 'R' + Format(i);
            Line.Qty := i;
            Line.Insert(false);
        end;
        Log.Setup(SaveArg, Caller);
    end;

    local procedure Stored(): Text
    var
        Line: Record "NPX TP Line";
        Result: Text;
    begin
        if Line.FindSet() then
            repeat
                Result += ' ' + Format(Line."Line No.") + ':' + Line.Item + ':' + Format(Line.Qty);
            until Line.Next() = 0;
        exit('rows' + Result);
    end;

    local procedure ObserveStep(Step: Text; Succeeded: Boolean)
    begin
        Observer.Observe(Step + ' ok', Format(Succeeded, 0, 9));
        if not Succeeded then
            Observer.ObserveError(Step);
        Observer.Observe(Step + ' log', Log.Take());
        Observer.Observe(Step + ' stored', Stored());
    end;

    [TryFunction]
    local procedure TryNewTwo(var Host: TestPage "NPX TP Two")
    begin
        Host.Lines.New();
    end;

    [TryFunction]
    local procedure TryItemTwo(var Host: TestPage "NPX TP Two")
    begin
        Host.Lines.ItemF.SetValue('NEW');
    end;

    [TryFunction]
    local procedure TryQtyTwo(var Host: TestPage "NPX TP Two")
    begin
        Host.Lines.QtyF.SetValue(7);
    end;

    [TryFunction]
    local procedure TryShownTwo(var Host: TestPage "NPX TP Two"; var Shown: Text)
    begin
        Shown := 'line=' + Host.Lines.LineNoF.Value() + ' item=' + Host.Lines.ItemF.Value() + ' qty=' + Host.Lines.QtyF.Value();
    end;

    local procedure RunTwo(Row: Integer; Extra: Text)
    var
        Host: TestPage "NPX TP Two";
        Shown: Text;
    begin
        Host.OpenEdit();
        Host.GoToKey('H1');
        if Row > 1 then
            Host.Lines.Next();
        Log.Take();
        ObserveStep('new', TryNewTwo(Host));
        ObserveStep('item', TryItemTwo(Host));
        ObserveStep('item read', TryShownTwo(Host, Shown));
        Observer.Observe('item shown', Shown);
        Shown := '';
        case Extra of
            '':
                ObserveStep('qty', TryQtyTwo(Host));
            'First':
                Host.Lines.First();
            'Previous':
                Host.Lines.Previous();
            'New':
                Host.Lines.New();
            'Host':
                Host.TotalF.SetValue(9);
            'None':
                ;
        end;
        if Extra <> '' then
            ObserveStep('extra', true);
        ObserveStep('last read', TryShownTwo(Host, Shown));
        Observer.Observe('last shown', Shown);
        Host.Close();
        ObserveStep('close', true);
    end;

    [TryFunction]
    local procedure TryNewTwoBoth(var Host: TestPage "NPX TP Two Both")
    begin
        Host.Lines.New();
    end;

    [TryFunction]
    local procedure TryItemTwoBoth(var Host: TestPage "NPX TP Two Both")
    begin
        Host.Lines.ItemF.SetValue('NEW');
    end;

    [TryFunction]
    local procedure TryQtyTwoBoth(var Host: TestPage "NPX TP Two Both")
    begin
        Host.Lines.QtyF.SetValue(7);
    end;

    [TryFunction]
    local procedure TryShownTwoBoth(var Host: TestPage "NPX TP Two Both"; var Shown: Text)
    begin
        Shown := 'line=' + Host.Lines.LineNoF.Value() + ' item=' + Host.Lines.ItemF.Value() + ' qty=' + Host.Lines.QtyF.Value();
    end;

    local procedure RunTwoBoth(Row: Integer; Extra: Text)
    var
        Host: TestPage "NPX TP Two Both";
        Shown: Text;
    begin
        Host.OpenEdit();
        Host.GoToKey('H1');
        if Row > 1 then
            Host.Lines.Next();
        Log.Take();
        ObserveStep('new', TryNewTwoBoth(Host));
        ObserveStep('item', TryItemTwoBoth(Host));
        ObserveStep('item read', TryShownTwoBoth(Host, Shown));
        Observer.Observe('item shown', Shown);
        Shown := '';
        case Extra of
            '':
                ObserveStep('qty', TryQtyTwoBoth(Host));
            'First':
                Host.Lines.First();
            'Previous':
                Host.Lines.Previous();
            'New':
                Host.Lines.New();
            'Host':
                Host.TotalF.SetValue(9);
            'None':
                ;
        end;
        if Extra <> '' then
            ObserveStep('extra', true);
        ObserveStep('last read', TryShownTwoBoth(Host, Shown));
        Observer.Observe('last shown', Shown);
        Host.Close();
        ObserveStep('close', true);
    end;

    [TryFunction]
    local procedure TryNewNC(var Host: TestPage "NPX TP One")
    begin
        Host.Lines.New();
    end;

    [TryFunction]
    local procedure TryItemNC(var Host: TestPage "NPX TP One")
    begin
        Host.Lines.ItemF.SetValue('NEW');
    end;

    [TryFunction]
    local procedure TryQtyNC(var Host: TestPage "NPX TP One")
    begin
        Host.Lines.QtyF.SetValue(7);
    end;

    [TryFunction]
    local procedure TryShownNC(var Host: TestPage "NPX TP One"; var Shown: Text)
    begin
        Shown := 'line=' + Host.Lines.LineNoF.Value() + ' item=' + Host.Lines.ItemF.Value() + ' qty=' + Host.Lines.QtyF.Value();
    end;

    local procedure RunNC(Row: Integer; Extra: Text)
    var
        Host: TestPage "NPX TP One";
        Shown: Text;
    begin
        Host.OpenEdit();
        Host.GoToKey('H1');
        if Row > 1 then
            Host.Lines.Next();
        Log.Take();
        ObserveStep('new', TryNewNC(Host));
        ObserveStep('item', TryItemNC(Host));
        ObserveStep('item read', TryShownNC(Host, Shown));
        Observer.Observe('item shown', Shown);
        Shown := '';
        case Extra of
            '':
                ObserveStep('qty', TryQtyNC(Host));
            'First':
                Host.Lines.First();
            'Previous':
                Host.Lines.Previous();
            'New':
                Host.Lines.New();
            'Host':
                Host.TotalF.SetValue(9);
            'None':
                ;
        end;
        if Extra <> '' then
            ObserveStep('extra', true);
        ObserveStep('last read', TryShownNC(Host, Shown));
        Observer.Observe('last shown', Shown);
        Host.Close();
        ObserveStep('close', true);
    end;

    [TryFunction]
    local procedure TryNewNCBoth(var Host: TestPage "NPX TP One Both")
    begin
        Host.Lines.New();
    end;

    [TryFunction]
    local procedure TryItemNCBoth(var Host: TestPage "NPX TP One Both")
    begin
        Host.Lines.ItemF.SetValue('NEW');
    end;

    [TryFunction]
    local procedure TryQtyNCBoth(var Host: TestPage "NPX TP One Both")
    begin
        Host.Lines.QtyF.SetValue(7);
    end;

    [TryFunction]
    local procedure TryShownNCBoth(var Host: TestPage "NPX TP One Both"; var Shown: Text)
    begin
        Shown := 'line=' + Host.Lines.LineNoF.Value() + ' item=' + Host.Lines.ItemF.Value() + ' qty=' + Host.Lines.QtyF.Value();
    end;

    local procedure RunNCBoth(Row: Integer; Extra: Text)
    var
        Host: TestPage "NPX TP One Both";
        Shown: Text;
    begin
        Host.OpenEdit();
        Host.GoToKey('H1');
        if Row > 1 then
            Host.Lines.Next();
        Log.Take();
        ObserveStep('new', TryNewNCBoth(Host));
        ObserveStep('item', TryItemNCBoth(Host));
        ObserveStep('item read', TryShownNCBoth(Host, Shown));
        Observer.Observe('item shown', Shown);
        Shown := '';
        case Extra of
            '':
                ObserveStep('qty', TryQtyNCBoth(Host));
            'First':
                Host.Lines.First();
            'Previous':
                Host.Lines.Previous();
            'New':
                Host.Lines.New();
            'Host':
                Host.TotalF.SetValue(9);
            'None':
                ;
        end;
        if Extra <> '' then
            ObserveStep('extra', true);
        ObserveStep('last read', TryShownNCBoth(Host, Shown));
        Observer.Observe('last shown', Shown);
        Host.Close();
        ObserveStep('close', true);
    end;

    [Test]
    procedure Two_0Rows_UpdateTrue_HostSame()
    begin
        Initialize(0, true, '');
        RunTwo(1, '');
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'L.AGCR(0  q=0 x=0)');
        Observer.Expect('new stored', 'rows');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW x=) L.INSR(20000 NEW q=0) T.INS(20000 NEW q=0) L.V.end(20000 NEW) L.AGR(20000 NEW q=0 x=0) L.AGR(20000 NEW q=0 x=20000) L.AGCR(20000 NEW q=0 x=20000) O.AGR(20000 NEW x=0) O.AGR(20000 NEW x=20000) O.AGCR(20000 NEW x=0) O.AGR(20000 NEW x=20000) O.AGCR(20000 NEW x=0)');
        Observer.Expect('item stored', 'rows 20000:NEW:0');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'rows 20000:NEW:0');
        Observer.Expect('item shown', 'line=20000 item=NEW qty=0');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', '');
        Observer.Expect('qty stored', 'rows 20000:NEW:0');
        Observer.Expect('last read ok', 'true');
        Observer.Expect('last read log', '');
        Observer.Expect('last read stored', 'rows 20000:NEW:0');
        Observer.Expect('last shown', 'line=20000 item=NEW qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.MODR(20000 NEW q=7) T.MOD(20000 NEW q=7)');
        Observer.Expect('close stored', 'rows 20000:NEW:7');
        Observer.Verify();
    end;

    [Test]
    procedure Two_0Rows_UpdateTrue_HostChanged()
    begin
        Initialize(0, true, 'HOST');
        RunTwo(1, '');
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'L.AGCR(0  q=0 x=0)');
        Observer.Expect('new stored', 'rows');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW x=) L.INSR(20000 NEW q=0) T.INS(20000 NEW q=0) L.V.end(20000 NEW) L.AGR(20000 NEW q=0 x=0) L.AGR(20000 NEW q=0 x=20000) L.AGCR(20000 NEW q=0 x=20000) O.AGR(20000 NEW x=0) O.AGR(20000 NEW x=20000) O.AGCR(20000 NEW x=0) O.AGR(20000 NEW x=20000) O.AGCR(20000 NEW x=0) B.AGR(t=2 x.t=1) B.AGCR(t=2 x.t=0) H.AGR(t=2 x.t=1) H.AGCR(t=2 x.t=1)');
        Observer.Expect('item stored', 'rows 20000:NEW:0');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'rows 20000:NEW:0');
        Observer.Expect('item shown', 'line=20000 item=NEW qty=0');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', '');
        Observer.Expect('qty stored', 'rows 20000:NEW:0');
        Observer.Expect('last read ok', 'true');
        Observer.Expect('last read log', '');
        Observer.Expect('last read stored', 'rows 20000:NEW:0');
        Observer.Expect('last shown', 'line=20000 item=NEW qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.MODR(20000 NEW q=7) T.MOD(20000 NEW q=7)');
        Observer.Expect('close stored', 'rows 20000:NEW:7');
        Observer.Verify();
    end;

    [Test]
    procedure Two_0Rows_UpdateFalse_HostSame()
    begin
        Initialize(0, false, '');
        RunTwo(1, '');
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'L.AGCR(0  q=0 x=0)');
        Observer.Expect('new stored', 'rows');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW x=) L.V.end(0 NEW) L.AGCR(0  q=0 x=0) L.AGCR(0  q=0 x=0) L.AGCR(0  q=0 x=0)');
        Observer.Expect('item stored', 'rows');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'rows');
        Observer.Expect('item shown', 'line=0 item= qty=0');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', '');
        Observer.Expect('qty stored', 'rows');
        Observer.Expect('last read ok', 'true');
        Observer.Expect('last read log', '');
        Observer.Expect('last read stored', 'rows');
        Observer.Expect('last shown', 'line=0 item= qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.INSR(10000  q=7) T.INS(10000  q=7)');
        Observer.Expect('close stored', 'rows 10000::7');
        Observer.Verify();
    end;

    [Test]
    procedure Two_0Rows_UpdateFalse_HostChanged()
    begin
        Initialize(0, false, 'HOST');
        RunTwo(1, '');
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'L.AGCR(0  q=0 x=0)');
        Observer.Expect('new stored', 'rows');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW x=) L.V.end(0 NEW) L.AGCR(0  q=0 x=0) L.AGCR(0  q=0 x=0) L.AGCR(0  q=0 x=0) B.AGR(t=2 x.t=1) B.AGCR(t=2 x.t=0) H.AGR(t=2 x.t=1) H.AGCR(t=2 x.t=1)');
        Observer.Expect('item stored', 'rows');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'rows');
        Observer.Expect('item shown', 'line=0 item= qty=0');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', '');
        Observer.Expect('qty stored', 'rows');
        Observer.Expect('last read ok', 'true');
        Observer.Expect('last read log', '');
        Observer.Expect('last read stored', 'rows');
        Observer.Expect('last shown', 'line=0 item= qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.INSR(10000  q=7) T.INS(10000  q=7)');
        Observer.Expect('close stored', 'rows 10000::7');
        Observer.Verify();
    end;

    [Test]
    procedure Two_3Rows_UpdateTrue_HostSame()
    begin
        Initialize(3, true, '');
        RunTwo(1, '');
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'L.AGCR(0  q=0 x=0)');
        Observer.Expect('new stored', 'rows 10000:R1:1 20000:R2:2 30000:R3:3');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW x=) L.INSR(15000 NEW q=0) T.INS(15000 NEW q=0) L.V.end(15000 NEW) L.AGR(15000 NEW q=0 x=0) L.AGR(20000 R2 q=2 x=15000) L.AGR(30000 R3 q=3 x=20000) L.AGR(15000 NEW q=0 x=30000) L.AGR(10000 R1 q=1 x=15000) L.AGR(15000 NEW q=0 x=10000) L.AGR(15000 NEW q=0 x=15000) L.AGCR(15000 NEW q=0 x=15000) O.AGR(15000 NEW x=10000) O.AGR(15000 NEW x=15000) O.AGCR(15000 NEW x=0)');
        Observer.Expect('item stored', 'rows 10000:R1:1 15000:NEW:0 20000:R2:2 30000:R3:3');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'rows 10000:R1:1 15000:NEW:0 20000:R2:2 30000:R3:3');
        Observer.Expect('item shown', 'line=15000 item=NEW qty=0');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', '');
        Observer.Expect('qty stored', 'rows 10000:R1:1 15000:NEW:0 20000:R2:2 30000:R3:3');
        Observer.Expect('last read ok', 'true');
        Observer.Expect('last read log', '');
        Observer.Expect('last read stored', 'rows 10000:R1:1 15000:NEW:0 20000:R2:2 30000:R3:3');
        Observer.Expect('last shown', 'line=15000 item=NEW qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.MODR(15000 NEW q=7) T.MOD(15000 NEW q=7) O.AGR(10000 R1 x=15000)');
        Observer.Expect('close stored', 'rows 10000:R1:1 15000:NEW:7 20000:R2:2 30000:R3:3');
        Observer.Verify();
    end;

    [Test]
    procedure Two_3Rows_UpdateTrue_HostChanged()
    begin
        Initialize(3, true, 'HOST');
        RunTwo(1, '');
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'L.AGCR(0  q=0 x=0)');
        Observer.Expect('new stored', 'rows 10000:R1:1 20000:R2:2 30000:R3:3');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW x=) L.INSR(15000 NEW q=0) T.INS(15000 NEW q=0) L.V.end(15000 NEW) L.AGR(15000 NEW q=0 x=0) L.AGR(20000 R2 q=2 x=15000) L.AGR(30000 R3 q=3 x=20000) L.AGR(15000 NEW q=0 x=30000) L.AGR(10000 R1 q=1 x=15000) L.AGR(15000 NEW q=0 x=10000) L.AGR(15000 NEW q=0 x=15000) L.AGCR(15000 NEW q=0 x=15000) O.AGR(15000 NEW x=10000) O.AGR(15000 NEW x=15000) O.AGCR(15000 NEW x=0) B.AGR(t=2 x.t=1) B.AGCR(t=2 x.t=0) H.AGR(t=2 x.t=1) H.AGCR(t=2 x.t=1)');
        Observer.Expect('item stored', 'rows 10000:R1:1 15000:NEW:0 20000:R2:2 30000:R3:3');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'rows 10000:R1:1 15000:NEW:0 20000:R2:2 30000:R3:3');
        Observer.Expect('item shown', 'line=15000 item=NEW qty=0');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', '');
        Observer.Expect('qty stored', 'rows 10000:R1:1 15000:NEW:0 20000:R2:2 30000:R3:3');
        Observer.Expect('last read ok', 'true');
        Observer.Expect('last read log', '');
        Observer.Expect('last read stored', 'rows 10000:R1:1 15000:NEW:0 20000:R2:2 30000:R3:3');
        Observer.Expect('last shown', 'line=15000 item=NEW qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.MODR(15000 NEW q=7) T.MOD(15000 NEW q=7) O.AGR(10000 R1 x=15000)');
        Observer.Expect('close stored', 'rows 10000:R1:1 15000:NEW:7 20000:R2:2 30000:R3:3');
        Observer.Verify();
    end;

    [Test]
    procedure Two_3Rows_UpdateFalse_HostSame()
    begin
        Initialize(3, false, '');
        RunTwo(1, '');
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'L.AGCR(0  q=0 x=0)');
        Observer.Expect('new stored', 'rows 10000:R1:1 20000:R2:2 30000:R3:3');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW x=) L.V.end(0 NEW) L.AGR(10000 R1 q=1 x=0) L.AGR(10000 R1 q=1 x=10000) L.AGR(20000 R2 q=2 x=10000) L.AGR(30000 R3 q=3 x=20000) L.AGR(10000 R1 q=1 x=30000) L.AGR(10000 R1 q=1 x=10000) L.AGCR(10000 R1 q=1 x=10000) L.AGCR(0  q=0 x=0)');
        Observer.Expect('item stored', 'rows 10000:R1:1 20000:R2:2 30000:R3:3');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'rows 10000:R1:1 20000:R2:2 30000:R3:3');
        Observer.Expect('item shown', 'line=0 item= qty=0');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', '');
        Observer.Expect('qty stored', 'rows 10000:R1:1 20000:R2:2 30000:R3:3');
        Observer.Expect('last read ok', 'true');
        Observer.Expect('last read log', '');
        Observer.Expect('last read stored', 'rows 10000:R1:1 20000:R2:2 30000:R3:3');
        Observer.Expect('last shown', 'line=0 item= qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.INSR(40000  q=7) T.INS(40000  q=7)');
        Observer.Expect('close stored', 'rows 10000:R1:1 20000:R2:2 30000:R3:3 40000::7');
        Observer.Verify();
    end;

    [Test]
    procedure Two_3Rows_UpdateFalse_HostChanged()
    begin
        Initialize(3, false, 'HOST');
        RunTwo(1, '');
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'L.AGCR(0  q=0 x=0)');
        Observer.Expect('new stored', 'rows 10000:R1:1 20000:R2:2 30000:R3:3');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW x=) L.V.end(0 NEW) L.AGR(10000 R1 q=1 x=0) L.AGR(10000 R1 q=1 x=10000) L.AGR(20000 R2 q=2 x=10000) L.AGR(30000 R3 q=3 x=20000) L.AGR(10000 R1 q=1 x=30000) L.AGR(10000 R1 q=1 x=10000) L.AGCR(10000 R1 q=1 x=10000) L.AGCR(0  q=0 x=0) B.AGR(t=2 x.t=1) B.AGCR(t=2 x.t=0) H.AGR(t=2 x.t=1) H.AGCR(t=2 x.t=1)');
        Observer.Expect('item stored', 'rows 10000:R1:1 20000:R2:2 30000:R3:3');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'rows 10000:R1:1 20000:R2:2 30000:R3:3');
        Observer.Expect('item shown', 'line=0 item= qty=0');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', '');
        Observer.Expect('qty stored', 'rows 10000:R1:1 20000:R2:2 30000:R3:3');
        Observer.Expect('last read ok', 'true');
        Observer.Expect('last read log', '');
        Observer.Expect('last read stored', 'rows 10000:R1:1 20000:R2:2 30000:R3:3');
        Observer.Expect('last shown', 'line=0 item= qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.INSR(40000  q=7) T.INS(40000  q=7)');
        Observer.Expect('close stored', 'rows 10000:R1:1 20000:R2:2 30000:R3:3 40000::7');
        Observer.Verify();
    end;

    [Test]
    procedure TwoBoth_0Rows_UpdateTrue_HostSame()
    begin
        Initialize(0, true, '');
        RunTwoBoth(1, '');
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'L.AGCR(0  q=0 x=0)');
        Observer.Expect('new stored', 'rows');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW x=) L.INSR(20000 NEW q=0) T.INS(20000 NEW q=0) L.V.end(20000 NEW) H.AGR(t=1 x.t=1) H.AGCR(t=1 x.t=1) L.AGR(20000 NEW q=0 x=0) L.AGR(20000 NEW q=0 x=20000) L.AGCR(20000 NEW q=0 x=20000) O.AGR(20000 NEW x=0) O.AGR(20000 NEW x=20000) O.AGCR(20000 NEW x=0) O.AGCR(0  x=0) B.AGR(t=1 x.t=1) B.AGCR(t=1 x.t=1)');
        Observer.Expect('item stored', 'rows 20000:NEW:0');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'rows 20000:NEW:0');
        Observer.Expect('item shown', 'line=20000 item=NEW qty=0');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', '');
        Observer.Expect('qty stored', 'rows 20000:NEW:0');
        Observer.Expect('last read ok', 'true');
        Observer.Expect('last read log', '');
        Observer.Expect('last read stored', 'rows 20000:NEW:0');
        Observer.Expect('last shown', 'line=20000 item=NEW qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.MODR(20000 NEW q=7) T.MOD(20000 NEW q=7)');
        Observer.Expect('close stored', 'rows 20000:NEW:7');
        Observer.Verify();
    end;

    [Test]
    procedure TwoBoth_0Rows_UpdateTrue_HostChanged()
    begin
        Initialize(0, true, 'HOST');
        RunTwoBoth(1, '');
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'L.AGCR(0  q=0 x=0)');
        Observer.Expect('new stored', 'rows');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW x=) L.INSR(20000 NEW q=0) T.INS(20000 NEW q=0) L.V.end(20000 NEW) H.AGR(t=2 x.t=1) H.AGCR(t=2 x.t=1) L.AGR(20000 NEW q=0 x=0) L.AGR(20000 NEW q=0 x=20000) L.AGCR(20000 NEW q=0 x=20000) O.AGR(20000 NEW x=0) O.AGR(20000 NEW x=20000) O.AGCR(20000 NEW x=0) O.AGCR(0  x=0) B.AGR(t=2 x.t=1) B.AGCR(t=2 x.t=1)');
        Observer.Expect('item stored', 'rows 20000:NEW:0');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'rows 20000:NEW:0');
        Observer.Expect('item shown', 'line=20000 item=NEW qty=0');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', '');
        Observer.Expect('qty stored', 'rows 20000:NEW:0');
        Observer.Expect('last read ok', 'true');
        Observer.Expect('last read log', '');
        Observer.Expect('last read stored', 'rows 20000:NEW:0');
        Observer.Expect('last shown', 'line=20000 item=NEW qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.MODR(20000 NEW q=7) T.MOD(20000 NEW q=7)');
        Observer.Expect('close stored', 'rows 20000:NEW:7');
        Observer.Verify();
    end;

    [Test]
    procedure TwoBoth_0Rows_UpdateFalse_HostSame()
    begin
        Initialize(0, false, '');
        RunTwoBoth(1, '');
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'L.AGCR(0  q=0 x=0)');
        Observer.Expect('new stored', 'rows');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW x=) L.V.end(0 NEW) H.AGR(t=1 x.t=1) H.AGCR(t=1 x.t=1) O.AGCR(0  x=0) O.AGCR(0  x=0) O.AGCR(0  x=0) B.AGR(t=1 x.t=1) B.AGCR(t=1 x.t=1)');
        Observer.Expect('item stored', 'rows');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'rows');
        Observer.Expect('item shown', 'line=0 item=NEW qty=0');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', '');
        Observer.Expect('qty stored', 'rows');
        Observer.Expect('last read ok', 'true');
        Observer.Expect('last read log', '');
        Observer.Expect('last read stored', 'rows');
        Observer.Expect('last shown', 'line=0 item=NEW qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.INSR(20000 NEW q=7) T.INS(20000 NEW q=7)');
        Observer.Expect('close stored', 'rows 20000:NEW:7');
        Observer.Verify();
    end;

    [Test]
    procedure TwoBoth_0Rows_UpdateFalse_HostChanged()
    begin
        Initialize(0, false, 'HOST');
        RunTwoBoth(1, '');
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'L.AGCR(0  q=0 x=0)');
        Observer.Expect('new stored', 'rows');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW x=) L.V.end(0 NEW) H.AGR(t=2 x.t=1) H.AGCR(t=2 x.t=1) O.AGCR(0  x=0) O.AGCR(0  x=0) O.AGCR(0  x=0) B.AGR(t=2 x.t=1) B.AGCR(t=2 x.t=1)');
        Observer.Expect('item stored', 'rows');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'rows');
        Observer.Expect('item shown', 'line=0 item=NEW qty=0');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', '');
        Observer.Expect('qty stored', 'rows');
        Observer.Expect('last read ok', 'true');
        Observer.Expect('last read log', '');
        Observer.Expect('last read stored', 'rows');
        Observer.Expect('last shown', 'line=0 item=NEW qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.INSR(20000 NEW q=7) T.INS(20000 NEW q=7)');
        Observer.Expect('close stored', 'rows 20000:NEW:7');
        Observer.Verify();
    end;

    [Test]
    procedure TwoBoth_3Rows_UpdateTrue_HostSame()
    begin
        Initialize(3, true, '');
        RunTwoBoth(1, '');
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'L.AGCR(0  q=0 x=0)');
        Observer.Expect('new stored', 'rows 10000:R1:1 20000:R2:2 30000:R3:3');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW x=) L.INSR(15000 NEW q=0) T.INS(15000 NEW q=0) L.V.end(15000 NEW) H.AGR(t=1 x.t=1) H.AGCR(t=1 x.t=1) L.AGR(15000 NEW q=0 x=0) L.AGR(20000 R2 q=2 x=15000) L.AGR(30000 R3 q=3 x=20000) L.AGR(15000 NEW q=0 x=30000) L.AGR(10000 R1 q=1 x=15000) L.AGR(15000 NEW q=0 x=10000) L.AGR(15000 NEW q=0 x=15000) L.AGCR(15000 NEW q=0 x=15000) O.AGR(10000 R1 x=10000) O.AGR(15000 NEW x=10000) O.AGR(20000 R2 x=15000) O.AGR(30000 R3 x=20000) O.AGR(10000 R1 x=30000) O.AGR(10000 R1 x=10000) O.AGCR(10000 R1 x=10000) B.AGR(t=1 x.t=1) B.AGCR(t=1 x.t=1)');
        Observer.Expect('item stored', 'rows 10000:R1:1 15000:NEW:0 20000:R2:2 30000:R3:3');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'rows 10000:R1:1 15000:NEW:0 20000:R2:2 30000:R3:3');
        Observer.Expect('item shown', 'line=15000 item=NEW qty=0');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', '');
        Observer.Expect('qty stored', 'rows 10000:R1:1 15000:NEW:0 20000:R2:2 30000:R3:3');
        Observer.Expect('last read ok', 'true');
        Observer.Expect('last read log', '');
        Observer.Expect('last read stored', 'rows 10000:R1:1 15000:NEW:0 20000:R2:2 30000:R3:3');
        Observer.Expect('last shown', 'line=15000 item=NEW qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.MODR(15000 NEW q=7) T.MOD(15000 NEW q=7)');
        Observer.Expect('close stored', 'rows 10000:R1:1 15000:NEW:7 20000:R2:2 30000:R3:3');
        Observer.Verify();
    end;

    [Test]
    procedure TwoBoth_3Rows_UpdateTrue_HostChanged()
    begin
        Initialize(3, true, 'HOST');
        RunTwoBoth(1, '');
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'L.AGCR(0  q=0 x=0)');
        Observer.Expect('new stored', 'rows 10000:R1:1 20000:R2:2 30000:R3:3');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW x=) L.INSR(15000 NEW q=0) T.INS(15000 NEW q=0) L.V.end(15000 NEW) H.AGR(t=2 x.t=1) H.AGCR(t=2 x.t=1) L.AGR(15000 NEW q=0 x=0) L.AGR(20000 R2 q=2 x=15000) L.AGR(30000 R3 q=3 x=20000) L.AGR(15000 NEW q=0 x=30000) L.AGR(10000 R1 q=1 x=15000) L.AGR(15000 NEW q=0 x=10000) L.AGR(15000 NEW q=0 x=15000) L.AGCR(15000 NEW q=0 x=15000) O.AGR(10000 R1 x=10000) O.AGR(15000 NEW x=10000) O.AGR(20000 R2 x=15000) O.AGR(30000 R3 x=20000) O.AGR(10000 R1 x=30000) O.AGR(10000 R1 x=10000) O.AGCR(10000 R1 x=10000) B.AGR(t=2 x.t=1) B.AGCR(t=2 x.t=1)');
        Observer.Expect('item stored', 'rows 10000:R1:1 15000:NEW:0 20000:R2:2 30000:R3:3');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'rows 10000:R1:1 15000:NEW:0 20000:R2:2 30000:R3:3');
        Observer.Expect('item shown', 'line=15000 item=NEW qty=0');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', '');
        Observer.Expect('qty stored', 'rows 10000:R1:1 15000:NEW:0 20000:R2:2 30000:R3:3');
        Observer.Expect('last read ok', 'true');
        Observer.Expect('last read log', '');
        Observer.Expect('last read stored', 'rows 10000:R1:1 15000:NEW:0 20000:R2:2 30000:R3:3');
        Observer.Expect('last shown', 'line=15000 item=NEW qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.MODR(15000 NEW q=7) T.MOD(15000 NEW q=7)');
        Observer.Expect('close stored', 'rows 10000:R1:1 15000:NEW:7 20000:R2:2 30000:R3:3');
        Observer.Verify();
    end;

    [Test]
    procedure TwoBoth_3Rows_UpdateFalse_HostSame()
    begin
        Initialize(3, false, '');
        RunTwoBoth(1, '');
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'L.AGCR(0  q=0 x=0)');
        Observer.Expect('new stored', 'rows 10000:R1:1 20000:R2:2 30000:R3:3');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW x=) L.V.end(0 NEW) H.AGR(t=1 x.t=1) H.AGCR(t=1 x.t=1) O.AGR(10000 R1 x=10000) O.AGR(20000 R2 x=10000) O.AGR(30000 R3 x=20000) O.AGR(10000 R1 x=30000) O.AGR(10000 R1 x=10000) O.AGCR(10000 R1 x=10000) B.AGR(t=1 x.t=1) B.AGCR(t=1 x.t=1)');
        Observer.Expect('item stored', 'rows 10000:R1:1 20000:R2:2 30000:R3:3');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'rows 10000:R1:1 20000:R2:2 30000:R3:3');
        Observer.Expect('item shown', 'line=0 item=NEW qty=0');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', '');
        Observer.Expect('qty stored', 'rows 10000:R1:1 20000:R2:2 30000:R3:3');
        Observer.Expect('last read ok', 'true');
        Observer.Expect('last read log', '');
        Observer.Expect('last read stored', 'rows 10000:R1:1 20000:R2:2 30000:R3:3');
        Observer.Expect('last shown', 'line=0 item=NEW qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.INSR(15000 NEW q=7) T.INS(15000 NEW q=7)');
        Observer.Expect('close stored', 'rows 10000:R1:1 15000:NEW:7 20000:R2:2 30000:R3:3');
        Observer.Verify();
    end;

    [Test]
    procedure TwoBoth_3Rows_UpdateFalse_HostChanged()
    begin
        Initialize(3, false, 'HOST');
        RunTwoBoth(1, '');
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'L.AGCR(0  q=0 x=0)');
        Observer.Expect('new stored', 'rows 10000:R1:1 20000:R2:2 30000:R3:3');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW x=) L.V.end(0 NEW) H.AGR(t=2 x.t=1) H.AGCR(t=2 x.t=1) O.AGR(10000 R1 x=10000) O.AGR(20000 R2 x=10000) O.AGR(30000 R3 x=20000) O.AGR(10000 R1 x=30000) O.AGR(10000 R1 x=10000) O.AGCR(10000 R1 x=10000) B.AGR(t=2 x.t=1) B.AGCR(t=2 x.t=1)');
        Observer.Expect('item stored', 'rows 10000:R1:1 20000:R2:2 30000:R3:3');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'rows 10000:R1:1 20000:R2:2 30000:R3:3');
        Observer.Expect('item shown', 'line=0 item=NEW qty=0');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', '');
        Observer.Expect('qty stored', 'rows 10000:R1:1 20000:R2:2 30000:R3:3');
        Observer.Expect('last read ok', 'true');
        Observer.Expect('last read log', '');
        Observer.Expect('last read stored', 'rows 10000:R1:1 20000:R2:2 30000:R3:3');
        Observer.Expect('last shown', 'line=0 item=NEW qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.INSR(15000 NEW q=7) T.INS(15000 NEW q=7)');
        Observer.Expect('close stored', 'rows 10000:R1:1 15000:NEW:7 20000:R2:2 30000:R3:3');
        Observer.Verify();
    end;

    [Test]
    procedure NC_0Rows_UpdateTrue_HostChanged()
    begin
        Initialize(0, true, 'HOST');
        RunNC(1, '');
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', '');
        Observer.Expect('new stored', 'rows');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW x=) L.INSR(20000 NEW q=0) T.INS(20000 NEW q=0) L.V.end(20000 NEW) L.AGR(20000 NEW q=0 x=0) H.AGR(t=2 x.t=1) H.AGCR(t=2 x.t=1)');
        Observer.Expect('item stored', 'rows 20000:NEW:0');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'rows 20000:NEW:0');
        Observer.Expect('item shown', 'line=20000 item=NEW qty=0');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', '');
        Observer.Expect('qty stored', 'rows 20000:NEW:0');
        Observer.Expect('last read ok', 'true');
        Observer.Expect('last read log', '');
        Observer.Expect('last read stored', 'rows 20000:NEW:0');
        Observer.Expect('last shown', 'line=20000 item=NEW qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.MODR(20000 NEW q=7) T.MOD(20000 NEW q=7)');
        Observer.Expect('close stored', 'rows 20000:NEW:7');
        Observer.Verify();
    end;

    [Test]
    procedure NC_0Rows_UpdateFalse_HostChanged()
    begin
        Initialize(0, false, 'HOST');
        RunNC(1, '');
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', '');
        Observer.Expect('new stored', 'rows');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW x=) L.V.end(0 NEW) H.AGR(t=2 x.t=1) H.AGCR(t=2 x.t=1)');
        Observer.Expect('item stored', 'rows');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'rows');
        Observer.Expect('item shown', 'line=0 item= qty=0');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', '');
        Observer.Expect('qty stored', 'rows');
        Observer.Expect('last read ok', 'true');
        Observer.Expect('last read log', '');
        Observer.Expect('last read stored', 'rows');
        Observer.Expect('last shown', 'line=0 item= qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.INSR(10000  q=7) T.INS(10000  q=7)');
        Observer.Expect('close stored', 'rows 10000::7');
        Observer.Verify();
    end;

    [Test]
    procedure NC_1Rows_UpdateTrue_HostChanged()
    begin
        Initialize(1, true, 'HOST');
        RunNC(1, '');
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', '');
        Observer.Expect('new stored', 'rows 10000:R1:1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW x=) L.INSR(20000 NEW q=0) T.INS(20000 NEW q=0) L.V.end(20000 NEW) L.AGR(20000 NEW q=0 x=0) L.AGR(10000 R1 q=1 x=20000) H.AGR(t=2 x.t=1) H.AGCR(t=2 x.t=1)');
        Observer.Expect('item stored', 'rows 10000:R1:1 20000:NEW:0');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'rows 10000:R1:1 20000:NEW:0');
        Observer.Expect('item shown', 'line=20000 item=NEW qty=0');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', '');
        Observer.Expect('qty stored', 'rows 10000:R1:1 20000:NEW:0');
        Observer.Expect('last read ok', 'true');
        Observer.Expect('last read log', '');
        Observer.Expect('last read stored', 'rows 10000:R1:1 20000:NEW:0');
        Observer.Expect('last shown', 'line=20000 item=NEW qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.AGR(20000 NEW q=0 x=10000) L.MODR(20000 NEW q=7) T.MOD(20000 NEW q=7)');
        Observer.Expect('close stored', 'rows 10000:R1:1 20000:NEW:7');
        Observer.Verify();
    end;

    [Test]
    procedure NC_1Rows_UpdateFalse_HostChanged()
    begin
        Initialize(1, false, 'HOST');
        RunNC(1, '');
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', '');
        Observer.Expect('new stored', 'rows 10000:R1:1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW x=) L.V.end(0 NEW) L.AGR(10000 R1 q=1 x=0) L.AGR(10000 R1 q=1 x=10000) H.AGR(t=2 x.t=1) H.AGCR(t=2 x.t=1)');
        Observer.Expect('item stored', 'rows 10000:R1:1');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'rows 10000:R1:1');
        Observer.Expect('item shown', 'line=0 item= qty=0');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', '');
        Observer.Expect('qty stored', 'rows 10000:R1:1');
        Observer.Expect('last read ok', 'true');
        Observer.Expect('last read log', '');
        Observer.Expect('last read stored', 'rows 10000:R1:1');
        Observer.Expect('last shown', 'line=0 item= qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.INSR(20000  q=7) T.INS(20000  q=7)');
        Observer.Expect('close stored', 'rows 10000:R1:1 20000::7');
        Observer.Verify();
    end;

    [Test]
    procedure NC_2Rows_UpdateTrue_HostChanged()
    begin
        Initialize(2, true, 'HOST');
        RunNC(1, '');
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', '');
        Observer.Expect('new stored', 'rows 10000:R1:1 20000:R2:2');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW x=) L.INSR(15000 NEW q=0) T.INS(15000 NEW q=0) L.V.end(15000 NEW) L.AGR(15000 NEW q=0 x=0) L.AGR(20000 R2 q=2 x=15000) L.AGR(15000 NEW q=0 x=20000) L.AGR(10000 R1 q=1 x=15000) H.AGR(t=2 x.t=1) H.AGCR(t=2 x.t=1)');
        Observer.Expect('item stored', 'rows 10000:R1:1 15000:NEW:0 20000:R2:2');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'rows 10000:R1:1 15000:NEW:0 20000:R2:2');
        Observer.Expect('item shown', 'line=15000 item=NEW qty=0');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', '');
        Observer.Expect('qty stored', 'rows 10000:R1:1 15000:NEW:0 20000:R2:2');
        Observer.Expect('last read ok', 'true');
        Observer.Expect('last read log', '');
        Observer.Expect('last read stored', 'rows 10000:R1:1 15000:NEW:0 20000:R2:2');
        Observer.Expect('last shown', 'line=15000 item=NEW qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.AGR(15000 NEW q=0 x=10000) L.MODR(15000 NEW q=7) T.MOD(15000 NEW q=7)');
        Observer.Expect('close stored', 'rows 10000:R1:1 15000:NEW:7 20000:R2:2');
        Observer.Verify();
    end;

    [Test]
    procedure NC_2Rows_UpdateFalse_HostChanged()
    begin
        Initialize(2, false, 'HOST');
        RunNC(1, '');
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', '');
        Observer.Expect('new stored', 'rows 10000:R1:1 20000:R2:2');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW x=) L.V.end(0 NEW) L.AGR(10000 R1 q=1 x=0) L.AGR(10000 R1 q=1 x=10000) L.AGR(20000 R2 q=2 x=10000) L.AGR(10000 R1 q=1 x=20000) H.AGR(t=2 x.t=1) H.AGCR(t=2 x.t=1)');
        Observer.Expect('item stored', 'rows 10000:R1:1 20000:R2:2');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'rows 10000:R1:1 20000:R2:2');
        Observer.Expect('item shown', 'line=0 item= qty=0');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', '');
        Observer.Expect('qty stored', 'rows 10000:R1:1 20000:R2:2');
        Observer.Expect('last read ok', 'true');
        Observer.Expect('last read log', '');
        Observer.Expect('last read stored', 'rows 10000:R1:1 20000:R2:2');
        Observer.Expect('last shown', 'line=0 item= qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.INSR(30000  q=7) T.INS(30000  q=7)');
        Observer.Expect('close stored', 'rows 10000:R1:1 20000:R2:2 30000::7');
        Observer.Verify();
    end;

    [Test]
    procedure NCBoth_0Rows_UpdateTrue_HostSame()
    begin
        Initialize(0, true, '');
        RunNCBoth(1, '');
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', '');
        Observer.Expect('new stored', 'rows');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW x=) L.INSR(20000 NEW q=0) T.INS(20000 NEW q=0) L.V.end(20000 NEW) H.AGR(t=1 x.t=1) H.AGCR(t=1 x.t=1) L.AGR(20000 NEW q=0 x=0)');
        Observer.Expect('item stored', 'rows 20000:NEW:0');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'rows 20000:NEW:0');
        Observer.Expect('item shown', 'line=20000 item=NEW qty=0');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', '');
        Observer.Expect('qty stored', 'rows 20000:NEW:0');
        Observer.Expect('last read ok', 'true');
        Observer.Expect('last read log', '');
        Observer.Expect('last read stored', 'rows 20000:NEW:0');
        Observer.Expect('last shown', 'line=20000 item=NEW qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.MODR(20000 NEW q=7) T.MOD(20000 NEW q=7)');
        Observer.Expect('close stored', 'rows 20000:NEW:7');
        Observer.Verify();
    end;

    [Test]
    procedure NCBoth_0Rows_UpdateFalse_HostSame()
    begin
        Initialize(0, false, '');
        RunNCBoth(1, '');
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', '');
        Observer.Expect('new stored', 'rows');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW x=) L.V.end(0 NEW) H.AGR(t=1 x.t=1) H.AGCR(t=1 x.t=1)');
        Observer.Expect('item stored', 'rows');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'rows');
        Observer.Expect('item shown', 'line=0 item=NEW qty=0');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', '');
        Observer.Expect('qty stored', 'rows');
        Observer.Expect('last read ok', 'true');
        Observer.Expect('last read log', '');
        Observer.Expect('last read stored', 'rows');
        Observer.Expect('last shown', 'line=0 item=NEW qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.INSR(20000 NEW q=7) T.INS(20000 NEW q=7)');
        Observer.Expect('close stored', 'rows 20000:NEW:7');
        Observer.Verify();
    end;

    [Test]
    procedure NCBoth_1Rows_UpdateTrue_HostSame()
    begin
        Initialize(1, true, '');
        RunNCBoth(1, '');
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', '');
        Observer.Expect('new stored', 'rows 10000:R1:1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW x=) L.INSR(20000 NEW q=0) T.INS(20000 NEW q=0) L.V.end(20000 NEW) H.AGR(t=1 x.t=1) H.AGCR(t=1 x.t=1) L.AGR(20000 NEW q=0 x=0) L.AGR(10000 R1 q=1 x=20000)');
        Observer.Expect('item stored', 'rows 10000:R1:1 20000:NEW:0');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'rows 10000:R1:1 20000:NEW:0');
        Observer.Expect('item shown', 'line=20000 item=NEW qty=0');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', '');
        Observer.Expect('qty stored', 'rows 10000:R1:1 20000:NEW:0');
        Observer.Expect('last read ok', 'true');
        Observer.Expect('last read log', '');
        Observer.Expect('last read stored', 'rows 10000:R1:1 20000:NEW:0');
        Observer.Expect('last shown', 'line=20000 item=NEW qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.AGR(20000 NEW q=0 x=10000) L.MODR(20000 NEW q=7) T.MOD(20000 NEW q=7)');
        Observer.Expect('close stored', 'rows 10000:R1:1 20000:NEW:7');
        Observer.Verify();
    end;

    [Test]
    procedure NCBoth_1Rows_UpdateFalse_HostSame()
    begin
        Initialize(1, false, '');
        RunNCBoth(1, '');
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', '');
        Observer.Expect('new stored', 'rows 10000:R1:1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW x=) L.V.end(0 NEW) H.AGR(t=1 x.t=1) H.AGCR(t=1 x.t=1)');
        Observer.Expect('item stored', 'rows 10000:R1:1');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'rows 10000:R1:1');
        Observer.Expect('item shown', 'line=0 item=NEW qty=0');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', '');
        Observer.Expect('qty stored', 'rows 10000:R1:1');
        Observer.Expect('last read ok', 'true');
        Observer.Expect('last read log', '');
        Observer.Expect('last read stored', 'rows 10000:R1:1');
        Observer.Expect('last shown', 'line=0 item=NEW qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.INSR(20000 NEW q=7) T.INS(20000 NEW q=7)');
        Observer.Expect('close stored', 'rows 10000:R1:1 20000:NEW:7');
        Observer.Verify();
    end;

    [Test]
    procedure NCBoth_2Rows_UpdateTrue_HostSame()
    begin
        Initialize(2, true, '');
        RunNCBoth(1, '');
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', '');
        Observer.Expect('new stored', 'rows 10000:R1:1 20000:R2:2');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW x=) L.INSR(15000 NEW q=0) T.INS(15000 NEW q=0) L.V.end(15000 NEW) H.AGR(t=1 x.t=1) H.AGCR(t=1 x.t=1) L.AGR(15000 NEW q=0 x=0) L.AGR(20000 R2 q=2 x=15000) L.AGR(15000 NEW q=0 x=20000) L.AGR(10000 R1 q=1 x=15000)');
        Observer.Expect('item stored', 'rows 10000:R1:1 15000:NEW:0 20000:R2:2');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'rows 10000:R1:1 15000:NEW:0 20000:R2:2');
        Observer.Expect('item shown', 'line=15000 item=NEW qty=0');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', '');
        Observer.Expect('qty stored', 'rows 10000:R1:1 15000:NEW:0 20000:R2:2');
        Observer.Expect('last read ok', 'true');
        Observer.Expect('last read log', '');
        Observer.Expect('last read stored', 'rows 10000:R1:1 15000:NEW:0 20000:R2:2');
        Observer.Expect('last shown', 'line=15000 item=NEW qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.AGR(15000 NEW q=0 x=10000) L.MODR(15000 NEW q=7) T.MOD(15000 NEW q=7)');
        Observer.Expect('close stored', 'rows 10000:R1:1 15000:NEW:7 20000:R2:2');
        Observer.Verify();
    end;

    [Test]
    procedure NCBoth_2Rows_UpdateFalse_HostSame()
    begin
        Initialize(2, false, '');
        RunNCBoth(1, '');
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', '');
        Observer.Expect('new stored', 'rows 10000:R1:1 20000:R2:2');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW x=) L.V.end(0 NEW) H.AGR(t=1 x.t=1) H.AGCR(t=1 x.t=1)');
        Observer.Expect('item stored', 'rows 10000:R1:1 20000:R2:2');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'rows 10000:R1:1 20000:R2:2');
        Observer.Expect('item shown', 'line=0 item=NEW qty=0');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', '');
        Observer.Expect('qty stored', 'rows 10000:R1:1 20000:R2:2');
        Observer.Expect('last read ok', 'true');
        Observer.Expect('last read log', '');
        Observer.Expect('last read stored', 'rows 10000:R1:1 20000:R2:2');
        Observer.Expect('last shown', 'line=0 item=NEW qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.INSR(15000 NEW q=7) T.INS(15000 NEW q=7)');
        Observer.Expect('close stored', 'rows 10000:R1:1 15000:NEW:7 20000:R2:2');
        Observer.Verify();
    end;

    [Test]
    procedure NCBoth_0Rows_UpdateTrue_HostChanged()
    begin
        Initialize(0, true, 'HOST');
        RunNCBoth(1, '');
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', '');
        Observer.Expect('new stored', 'rows');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW x=) L.INSR(20000 NEW q=0) T.INS(20000 NEW q=0) L.V.end(20000 NEW) H.AGR(t=2 x.t=1) H.AGCR(t=2 x.t=1) L.AGR(20000 NEW q=0 x=0)');
        Observer.Expect('item stored', 'rows 20000:NEW:0');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'rows 20000:NEW:0');
        Observer.Expect('item shown', 'line=20000 item=NEW qty=0');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', '');
        Observer.Expect('qty stored', 'rows 20000:NEW:0');
        Observer.Expect('last read ok', 'true');
        Observer.Expect('last read log', '');
        Observer.Expect('last read stored', 'rows 20000:NEW:0');
        Observer.Expect('last shown', 'line=20000 item=NEW qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.MODR(20000 NEW q=7) T.MOD(20000 NEW q=7)');
        Observer.Expect('close stored', 'rows 20000:NEW:7');
        Observer.Verify();
    end;

    [Test]
    procedure NCBoth_0Rows_UpdateFalse_HostChanged()
    begin
        Initialize(0, false, 'HOST');
        RunNCBoth(1, '');
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', '');
        Observer.Expect('new stored', 'rows');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW x=) L.V.end(0 NEW) H.AGR(t=2 x.t=1) H.AGCR(t=2 x.t=1)');
        Observer.Expect('item stored', 'rows');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'rows');
        Observer.Expect('item shown', 'line=0 item=NEW qty=0');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', '');
        Observer.Expect('qty stored', 'rows');
        Observer.Expect('last read ok', 'true');
        Observer.Expect('last read log', '');
        Observer.Expect('last read stored', 'rows');
        Observer.Expect('last shown', 'line=0 item=NEW qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.INSR(20000 NEW q=7) T.INS(20000 NEW q=7)');
        Observer.Expect('close stored', 'rows 20000:NEW:7');
        Observer.Verify();
    end;

    [Test]
    procedure NCBoth_1Rows_UpdateTrue_HostChanged()
    begin
        Initialize(1, true, 'HOST');
        RunNCBoth(1, '');
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', '');
        Observer.Expect('new stored', 'rows 10000:R1:1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW x=) L.INSR(20000 NEW q=0) T.INS(20000 NEW q=0) L.V.end(20000 NEW) H.AGR(t=2 x.t=1) H.AGCR(t=2 x.t=1) L.AGR(20000 NEW q=0 x=0) L.AGR(10000 R1 q=1 x=20000)');
        Observer.Expect('item stored', 'rows 10000:R1:1 20000:NEW:0');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'rows 10000:R1:1 20000:NEW:0');
        Observer.Expect('item shown', 'line=20000 item=NEW qty=0');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', '');
        Observer.Expect('qty stored', 'rows 10000:R1:1 20000:NEW:0');
        Observer.Expect('last read ok', 'true');
        Observer.Expect('last read log', '');
        Observer.Expect('last read stored', 'rows 10000:R1:1 20000:NEW:0');
        Observer.Expect('last shown', 'line=20000 item=NEW qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.AGR(20000 NEW q=0 x=10000) L.MODR(20000 NEW q=7) T.MOD(20000 NEW q=7)');
        Observer.Expect('close stored', 'rows 10000:R1:1 20000:NEW:7');
        Observer.Verify();
    end;

    [Test]
    procedure NCBoth_1Rows_UpdateFalse_HostChanged()
    begin
        Initialize(1, false, 'HOST');
        RunNCBoth(1, '');
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', '');
        Observer.Expect('new stored', 'rows 10000:R1:1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW x=) L.V.end(0 NEW) H.AGR(t=2 x.t=1) H.AGCR(t=2 x.t=1)');
        Observer.Expect('item stored', 'rows 10000:R1:1');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'rows 10000:R1:1');
        Observer.Expect('item shown', 'line=0 item=NEW qty=0');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', '');
        Observer.Expect('qty stored', 'rows 10000:R1:1');
        Observer.Expect('last read ok', 'true');
        Observer.Expect('last read log', '');
        Observer.Expect('last read stored', 'rows 10000:R1:1');
        Observer.Expect('last shown', 'line=0 item=NEW qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.INSR(20000 NEW q=7) T.INS(20000 NEW q=7)');
        Observer.Expect('close stored', 'rows 10000:R1:1 20000:NEW:7');
        Observer.Verify();
    end;

    [Test]
    procedure NCBoth_2Rows_UpdateTrue_HostChanged()
    begin
        Initialize(2, true, 'HOST');
        RunNCBoth(1, '');
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', '');
        Observer.Expect('new stored', 'rows 10000:R1:1 20000:R2:2');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW x=) L.INSR(15000 NEW q=0) T.INS(15000 NEW q=0) L.V.end(15000 NEW) H.AGR(t=2 x.t=1) H.AGCR(t=2 x.t=1) L.AGR(15000 NEW q=0 x=0) L.AGR(20000 R2 q=2 x=15000) L.AGR(15000 NEW q=0 x=20000) L.AGR(10000 R1 q=1 x=15000)');
        Observer.Expect('item stored', 'rows 10000:R1:1 15000:NEW:0 20000:R2:2');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'rows 10000:R1:1 15000:NEW:0 20000:R2:2');
        Observer.Expect('item shown', 'line=15000 item=NEW qty=0');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', '');
        Observer.Expect('qty stored', 'rows 10000:R1:1 15000:NEW:0 20000:R2:2');
        Observer.Expect('last read ok', 'true');
        Observer.Expect('last read log', '');
        Observer.Expect('last read stored', 'rows 10000:R1:1 15000:NEW:0 20000:R2:2');
        Observer.Expect('last shown', 'line=15000 item=NEW qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.AGR(15000 NEW q=0 x=10000) L.MODR(15000 NEW q=7) T.MOD(15000 NEW q=7)');
        Observer.Expect('close stored', 'rows 10000:R1:1 15000:NEW:7 20000:R2:2');
        Observer.Verify();
    end;

    [Test]
    procedure NCBoth_2Rows_UpdateFalse_HostChanged()
    begin
        Initialize(2, false, 'HOST');
        RunNCBoth(1, '');
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', '');
        Observer.Expect('new stored', 'rows 10000:R1:1 20000:R2:2');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW x=) L.V.end(0 NEW) H.AGR(t=2 x.t=1) H.AGCR(t=2 x.t=1)');
        Observer.Expect('item stored', 'rows 10000:R1:1 20000:R2:2');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'rows 10000:R1:1 20000:R2:2');
        Observer.Expect('item shown', 'line=0 item=NEW qty=0');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', '');
        Observer.Expect('qty stored', 'rows 10000:R1:1 20000:R2:2');
        Observer.Expect('last read ok', 'true');
        Observer.Expect('last read log', '');
        Observer.Expect('last read stored', 'rows 10000:R1:1 20000:R2:2');
        Observer.Expect('last shown', 'line=0 item=NEW qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.INSR(15000 NEW q=7) T.INS(15000 NEW q=7)');
        Observer.Expect('close stored', 'rows 10000:R1:1 15000:NEW:7 20000:R2:2');
        Observer.Verify();
    end;

    [Test]
    procedure NC_3Rows_On2_UpdateTrue_HostSame()
    begin
        Initialize(3, true, '');
        RunNC(2, '');
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', '');
        Observer.Expect('new stored', 'rows 10000:R1:1 20000:R2:2 30000:R3:3');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW x=) L.INSR(25000 NEW q=0) T.INS(25000 NEW q=0) L.V.end(25000 NEW) L.AGR(25000 NEW q=0 x=0) L.AGR(30000 R3 q=3 x=25000) L.AGR(25000 NEW q=0 x=30000) L.AGR(20000 R2 q=2 x=25000) L.AGR(10000 R1 q=1 x=20000)');
        Observer.Expect('item stored', 'rows 10000:R1:1 20000:R2:2 25000:NEW:0 30000:R3:3');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'rows 10000:R1:1 20000:R2:2 25000:NEW:0 30000:R3:3');
        Observer.Expect('item shown', 'line=25000 item=NEW qty=0');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', '');
        Observer.Expect('qty stored', 'rows 10000:R1:1 20000:R2:2 25000:NEW:0 30000:R3:3');
        Observer.Expect('last read ok', 'true');
        Observer.Expect('last read log', '');
        Observer.Expect('last read stored', 'rows 10000:R1:1 20000:R2:2 25000:NEW:0 30000:R3:3');
        Observer.Expect('last shown', 'line=25000 item=NEW qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.AGR(25000 NEW q=0 x=10000) L.MODR(25000 NEW q=7) T.MOD(25000 NEW q=7)');
        Observer.Expect('close stored', 'rows 10000:R1:1 20000:R2:2 25000:NEW:7 30000:R3:3');
        Observer.Verify();
    end;

    [Test]
    procedure NC_3Rows_On2_UpdateFalse_HostSame()
    begin
        Initialize(3, false, '');
        RunNC(2, '');
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', '');
        Observer.Expect('new stored', 'rows 10000:R1:1 20000:R2:2 30000:R3:3');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW x=) L.V.end(0 NEW) L.AGR(20000 R2 q=2 x=0) L.AGR(20000 R2 q=2 x=20000) L.AGR(30000 R3 q=3 x=20000) L.AGR(20000 R2 q=2 x=30000) L.AGR(10000 R1 q=1 x=20000)');
        Observer.Expect('item stored', 'rows 10000:R1:1 20000:R2:2 30000:R3:3');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'rows 10000:R1:1 20000:R2:2 30000:R3:3');
        Observer.Expect('item shown', 'line=0 item= qty=0');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', '');
        Observer.Expect('qty stored', 'rows 10000:R1:1 20000:R2:2 30000:R3:3');
        Observer.Expect('last read ok', 'true');
        Observer.Expect('last read log', '');
        Observer.Expect('last read stored', 'rows 10000:R1:1 20000:R2:2 30000:R3:3');
        Observer.Expect('last shown', 'line=0 item= qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.INSR(40000  q=7) T.INS(40000  q=7)');
        Observer.Expect('close stored', 'rows 10000:R1:1 20000:R2:2 30000:R3:3 40000::7');
        Observer.Verify();
    end;

    [Test]
    procedure NC_1Rows_UpdateTrue_HostSame_None()
    begin
        Initialize(1, true, '');
        RunNC(1, 'None');
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', '');
        Observer.Expect('new stored', 'rows 10000:R1:1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW x=) L.INSR(20000 NEW q=0) T.INS(20000 NEW q=0) L.V.end(20000 NEW) L.AGR(20000 NEW q=0 x=0) L.AGR(10000 R1 q=1 x=20000)');
        Observer.Expect('item stored', 'rows 10000:R1:1 20000:NEW:0');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'rows 10000:R1:1 20000:NEW:0');
        Observer.Expect('item shown', 'line=20000 item=NEW qty=0');
        Observer.Expect('extra ok', 'true');
        Observer.Expect('extra log', '');
        Observer.Expect('extra stored', 'rows 10000:R1:1 20000:NEW:0');
        Observer.Expect('last read ok', 'true');
        Observer.Expect('last read log', '');
        Observer.Expect('last read stored', 'rows 10000:R1:1 20000:NEW:0');
        Observer.Expect('last shown', 'line=20000 item=NEW qty=0');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.AGR(20000 NEW q=0 x=10000)');
        Observer.Expect('close stored', 'rows 10000:R1:1 20000:NEW:0');
        Observer.Verify();
    end;

    [Test]
    procedure NC_1Rows_UpdateTrue_HostSame_First()
    begin
        Initialize(1, true, '');
        RunNC(1, 'First');
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', '');
        Observer.Expect('new stored', 'rows 10000:R1:1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW x=) L.INSR(20000 NEW q=0) T.INS(20000 NEW q=0) L.V.end(20000 NEW) L.AGR(20000 NEW q=0 x=0) L.AGR(10000 R1 q=1 x=20000)');
        Observer.Expect('item stored', 'rows 10000:R1:1 20000:NEW:0');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'rows 10000:R1:1 20000:NEW:0');
        Observer.Expect('item shown', 'line=20000 item=NEW qty=0');
        Observer.Expect('extra ok', 'true');
        Observer.Expect('extra log', '');
        Observer.Expect('extra stored', 'rows 10000:R1:1 20000:NEW:0');
        Observer.Expect('last read ok', 'true');
        Observer.Expect('last read log', '');
        Observer.Expect('last read stored', 'rows 10000:R1:1 20000:NEW:0');
        Observer.Expect('last shown', 'line=10000 item=R1 qty=1');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', '');
        Observer.Expect('close stored', 'rows 10000:R1:1 20000:NEW:0');
        Observer.Verify();
    end;

    [Test]
    procedure NC_1Rows_UpdateTrue_HostSame_Previous()
    begin
        Initialize(1, true, '');
        RunNC(1, 'Previous');
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', '');
        Observer.Expect('new stored', 'rows 10000:R1:1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW x=) L.INSR(20000 NEW q=0) T.INS(20000 NEW q=0) L.V.end(20000 NEW) L.AGR(20000 NEW q=0 x=0) L.AGR(10000 R1 q=1 x=20000)');
        Observer.Expect('item stored', 'rows 10000:R1:1 20000:NEW:0');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'rows 10000:R1:1 20000:NEW:0');
        Observer.Expect('item shown', 'line=20000 item=NEW qty=0');
        Observer.Expect('extra ok', 'true');
        Observer.Expect('extra log', '');
        Observer.Expect('extra stored', 'rows 10000:R1:1 20000:NEW:0');
        Observer.Expect('last read ok', 'true');
        Observer.Expect('last read log', '');
        Observer.Expect('last read stored', 'rows 10000:R1:1 20000:NEW:0');
        Observer.Expect('last shown', 'line=10000 item=R1 qty=1');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', '');
        Observer.Expect('close stored', 'rows 10000:R1:1 20000:NEW:0');
        Observer.Verify();
    end;

    [Test]
    procedure NC_1Rows_UpdateTrue_HostSame_New()
    begin
        Initialize(1, true, '');
        RunNC(1, 'New');
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', '');
        Observer.Expect('new stored', 'rows 10000:R1:1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW x=) L.INSR(20000 NEW q=0) T.INS(20000 NEW q=0) L.V.end(20000 NEW) L.AGR(20000 NEW q=0 x=0) L.AGR(10000 R1 q=1 x=20000)');
        Observer.Expect('item stored', 'rows 10000:R1:1 20000:NEW:0');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'rows 10000:R1:1 20000:NEW:0');
        Observer.Expect('item shown', 'line=20000 item=NEW qty=0');
        Observer.Expect('extra ok', 'true');
        Observer.Expect('extra log', '');
        Observer.Expect('extra stored', 'rows 10000:R1:1 20000:NEW:0');
        Observer.Expect('last read ok', 'true');
        Observer.Expect('last read log', '');
        Observer.Expect('last read stored', 'rows 10000:R1:1 20000:NEW:0');
        Observer.Expect('last shown', 'line=0 item= qty=0');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', '');
        Observer.Expect('close stored', 'rows 10000:R1:1 20000:NEW:0');
        Observer.Verify();
    end;

    [Test]
    procedure NC_1Rows_UpdateTrue_HostSame_Host()
    begin
        Initialize(1, true, '');
        RunNC(1, 'Host');
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', '');
        Observer.Expect('new stored', 'rows 10000:R1:1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW x=) L.INSR(20000 NEW q=0) T.INS(20000 NEW q=0) L.V.end(20000 NEW) L.AGR(20000 NEW q=0 x=0) L.AGR(10000 R1 q=1 x=20000)');
        Observer.Expect('item stored', 'rows 10000:R1:1 20000:NEW:0');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'rows 10000:R1:1 20000:NEW:0');
        Observer.Expect('item shown', 'line=20000 item=NEW qty=0');
        Observer.Expect('extra ok', 'true');
        Observer.Expect('extra log', '');
        Observer.Expect('extra stored', 'rows 10000:R1:1 20000:NEW:0');
        Observer.Expect('last read ok', 'true');
        Observer.Expect('last read log', '');
        Observer.Expect('last read stored', 'rows 10000:R1:1 20000:NEW:0');
        Observer.Expect('last shown', 'line=20000 item=NEW qty=0');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.AGR(20000 NEW q=0 x=10000)');
        Observer.Expect('close stored', 'rows 10000:R1:1 20000:NEW:0');
        Observer.Verify();
    end;
}
