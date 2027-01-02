// Scope: in-scope. Fixtures used: Probe Observer (codeunit 69160); own fixtures in NewPartRowMatrixObjects.al and NewPartRowReview2Objects.al.
// BC Documentation: https://learn.microsoft.com/dynamics365/business-central/dev-itpro/developer/methods-auto/page/page-update-method
// UpdatePropagation = Both, a second list part and a FactBox, New() on row 1 of 3. Cells: C_<second part: Agcr or NoAgcr:
// OnAfterGetCurrRecord; Find, Next: own OnFindRecord, OnNextRecord>R<row the second part stands on>_<host type>_<UT, UF>_<Ins, Deny>_<Same, Chg>.
// NoAgcrR1 and R2 Card _Ins_Same are H3_NoAGCRBoth_* in NewPartRowOtherTriggerTests.Codeunit.al.
// Probe: measured on a local Business Central 28.5.
// BC versions: 27, 28, 29

codeunit 57011 "NPX R3 C ListPlus Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Log: Codeunit "NPX R2 Log";
        Observer: Codeunit "Probe Observer";

    local procedure Initialize(Rows: Integer; SaveArg: Boolean; Flags: Text)
    var
        Head: Record "NPX R2 Head";
        Line: Record "NPX R2 Line";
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
        Log.Setup(SaveArg, Flags);
    end;

    local procedure Stored(): Text
    var
        Head: Record "NPX R2 Head";
        Line: Record "NPX R2 Line";
        Result: Text;
    begin
        if Line.FindSet() then
            repeat
                Result += ' ' + Line."Doc No." + '/' + Format(Line."Line No.") + ':' + Line.Item + ':' + Format(Line.Qty);
            until Line.Next() = 0;
        if Head.FindSet() then
            repeat
                Result += ' ' + Head."No." + ':t=' + Format(Head.Total);
            until Head.Next() = 0;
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

    local procedure AddHeads(Count: Integer)
    var
        Head: Record "NPX R2 Head";
        i: Integer;
    begin
        for i := 1 to Count do begin
            Head."No." := 'H' + Format(i + 1);
            Head.Total := 1;
            Head.Insert(false);
        end;
    end;

    [TryFunction]
    local procedure TryNewAgcrListPlus(var Host: TestPage "NPX R3 C AgcrListPlus")
    begin
        Host.Lines.New();
    end;

    [TryFunction]
    local procedure TryItemAgcrListPlus(var Host: TestPage "NPX R3 C AgcrListPlus")
    begin
        Host.Lines.ItemF.SetValue('NEW');
    end;

    [TryFunction]
    local procedure TryQtyAgcrListPlus(var Host: TestPage "NPX R3 C AgcrListPlus")
    begin
        Host.Lines.QtyF.SetValue(7);
    end;

    [TryFunction]
    local procedure TryShownAgcrListPlus(var Host: TestPage "NPX R3 C AgcrListPlus"; var Shown: Text)
    begin
        Shown := 'line=' + Host.Lines.LineNoF.Value() + ' item=' + Host.Lines.ItemF.Value() + ' qty=' + Host.Lines.QtyF.Value();
    end;

    [TryFunction]
    local procedure TryCloseAgcrListPlus(var Host: TestPage "NPX R3 C AgcrListPlus")
    begin
        Host.Close();
    end;

    local procedure RunAgcrListPlus(Stand: Integer; OtherRow: Integer; Typed: Integer; Arm: Boolean; NewHost: Boolean)
    var
        Host: TestPage "NPX R3 C AgcrListPlus";
        Shown: Text;
        i: Integer;
    begin
        Host.OpenEdit();
        Host.GoToKey('H1');
        for i := 2 to Stand do
            Host.Lines.Next();
        for i := 2 to OtherRow do
            Host.Other.Next();
        Log.Take();
        if Arm then
            Log.Arm();
        ObserveStep('new', TryNewAgcrListPlus(Host));
        if Typed > 0 then begin
            ObserveStep('item', TryItemAgcrListPlus(Host));
            ObserveStep('item read', TryShownAgcrListPlus(Host, Shown));
            Observer.Observe('item shown', Shown);
        end;
        if Typed > 1 then begin
            ObserveStep('qty', TryQtyAgcrListPlus(Host));
            Shown := '';
            ObserveStep('last read', TryShownAgcrListPlus(Host, Shown));
            Observer.Observe('last shown', Shown);
        end;
        ObserveStep('close', TryCloseAgcrListPlus(Host));
    end;

    [TryFunction]
    local procedure TryNewNoAgcrListPlus(var Host: TestPage "NPX R3 C NoAgcrListPlus")
    begin
        Host.Lines.New();
    end;

    [TryFunction]
    local procedure TryItemNoAgcrListPlus(var Host: TestPage "NPX R3 C NoAgcrListPlus")
    begin
        Host.Lines.ItemF.SetValue('NEW');
    end;

    [TryFunction]
    local procedure TryQtyNoAgcrListPlus(var Host: TestPage "NPX R3 C NoAgcrListPlus")
    begin
        Host.Lines.QtyF.SetValue(7);
    end;

    [TryFunction]
    local procedure TryShownNoAgcrListPlus(var Host: TestPage "NPX R3 C NoAgcrListPlus"; var Shown: Text)
    begin
        Shown := 'line=' + Host.Lines.LineNoF.Value() + ' item=' + Host.Lines.ItemF.Value() + ' qty=' + Host.Lines.QtyF.Value();
    end;

    [TryFunction]
    local procedure TryCloseNoAgcrListPlus(var Host: TestPage "NPX R3 C NoAgcrListPlus")
    begin
        Host.Close();
    end;

    local procedure RunNoAgcrListPlus(Stand: Integer; OtherRow: Integer; Typed: Integer; Arm: Boolean; NewHost: Boolean)
    var
        Host: TestPage "NPX R3 C NoAgcrListPlus";
        Shown: Text;
        i: Integer;
    begin
        Host.OpenEdit();
        Host.GoToKey('H1');
        for i := 2 to Stand do
            Host.Lines.Next();
        for i := 2 to OtherRow do
            Host.Other.Next();
        Log.Take();
        if Arm then
            Log.Arm();
        ObserveStep('new', TryNewNoAgcrListPlus(Host));
        if Typed > 0 then begin
            ObserveStep('item', TryItemNoAgcrListPlus(Host));
            ObserveStep('item read', TryShownNoAgcrListPlus(Host, Shown));
            Observer.Observe('item shown', Shown);
        end;
        if Typed > 1 then begin
            ObserveStep('qty', TryQtyNoAgcrListPlus(Host));
            Shown := '';
            ObserveStep('last read', TryShownNoAgcrListPlus(Host, Shown));
            Observer.Observe('last shown', Shown);
        end;
        ObserveStep('close', TryCloseNoAgcrListPlus(Host));
    end;

    [TryFunction]
    local procedure TryNewNoAgcrFindListPlus(var Host: TestPage "NPX R3 C NoAgcrFindListPlus")
    begin
        Host.Lines.New();
    end;

    [TryFunction]
    local procedure TryItemNoAgcrFindListPlus(var Host: TestPage "NPX R3 C NoAgcrFindListPlus")
    begin
        Host.Lines.ItemF.SetValue('NEW');
    end;

    [TryFunction]
    local procedure TryQtyNoAgcrFindListPlus(var Host: TestPage "NPX R3 C NoAgcrFindListPlus")
    begin
        Host.Lines.QtyF.SetValue(7);
    end;

    [TryFunction]
    local procedure TryShownNoAgcrFindListPlus(var Host: TestPage "NPX R3 C NoAgcrFindListPlus"; var Shown: Text)
    begin
        Shown := 'line=' + Host.Lines.LineNoF.Value() + ' item=' + Host.Lines.ItemF.Value() + ' qty=' + Host.Lines.QtyF.Value();
    end;

    [TryFunction]
    local procedure TryCloseNoAgcrFindListPlus(var Host: TestPage "NPX R3 C NoAgcrFindListPlus")
    begin
        Host.Close();
    end;

    local procedure RunNoAgcrFindListPlus(Stand: Integer; OtherRow: Integer; Typed: Integer; Arm: Boolean; NewHost: Boolean)
    var
        Host: TestPage "NPX R3 C NoAgcrFindListPlus";
        Shown: Text;
        i: Integer;
    begin
        Host.OpenEdit();
        Host.GoToKey('H1');
        for i := 2 to Stand do
            Host.Lines.Next();
        for i := 2 to OtherRow do
            Host.Other.Next();
        Log.Take();
        if Arm then
            Log.Arm();
        ObserveStep('new', TryNewNoAgcrFindListPlus(Host));
        if Typed > 0 then begin
            ObserveStep('item', TryItemNoAgcrFindListPlus(Host));
            ObserveStep('item read', TryShownNoAgcrFindListPlus(Host, Shown));
            Observer.Observe('item shown', Shown);
        end;
        if Typed > 1 then begin
            ObserveStep('qty', TryQtyNoAgcrFindListPlus(Host));
            Shown := '';
            ObserveStep('last read', TryShownNoAgcrFindListPlus(Host, Shown));
            Observer.Observe('last shown', Shown);
        end;
        ObserveStep('close', TryCloseNoAgcrFindListPlus(Host));
    end;

    [TryFunction]
    local procedure TryNewNoAgcrNextListPlus(var Host: TestPage "NPX R3 C NoAgcrNextListPlus")
    begin
        Host.Lines.New();
    end;

    [TryFunction]
    local procedure TryItemNoAgcrNextListPlus(var Host: TestPage "NPX R3 C NoAgcrNextListPlus")
    begin
        Host.Lines.ItemF.SetValue('NEW');
    end;

    [TryFunction]
    local procedure TryQtyNoAgcrNextListPlus(var Host: TestPage "NPX R3 C NoAgcrNextListPlus")
    begin
        Host.Lines.QtyF.SetValue(7);
    end;

    [TryFunction]
    local procedure TryShownNoAgcrNextListPlus(var Host: TestPage "NPX R3 C NoAgcrNextListPlus"; var Shown: Text)
    begin
        Shown := 'line=' + Host.Lines.LineNoF.Value() + ' item=' + Host.Lines.ItemF.Value() + ' qty=' + Host.Lines.QtyF.Value();
    end;

    [TryFunction]
    local procedure TryCloseNoAgcrNextListPlus(var Host: TestPage "NPX R3 C NoAgcrNextListPlus")
    begin
        Host.Close();
    end;

    local procedure RunNoAgcrNextListPlus(Stand: Integer; OtherRow: Integer; Typed: Integer; Arm: Boolean; NewHost: Boolean)
    var
        Host: TestPage "NPX R3 C NoAgcrNextListPlus";
        Shown: Text;
        i: Integer;
    begin
        Host.OpenEdit();
        Host.GoToKey('H1');
        for i := 2 to Stand do
            Host.Lines.Next();
        for i := 2 to OtherRow do
            Host.Other.Next();
        Log.Take();
        if Arm then
            Log.Arm();
        ObserveStep('new', TryNewNoAgcrNextListPlus(Host));
        if Typed > 0 then begin
            ObserveStep('item', TryItemNoAgcrNextListPlus(Host));
            ObserveStep('item read', TryShownNoAgcrNextListPlus(Host, Shown));
            Observer.Observe('item shown', Shown);
        end;
        if Typed > 1 then begin
            ObserveStep('qty', TryQtyNoAgcrNextListPlus(Host));
            Shown := '';
            ObserveStep('last read', TryShownNoAgcrNextListPlus(Host, Shown));
            Observer.Observe('last shown', Shown);
        end;
        ObserveStep('close', TryCloseNoAgcrNextListPlus(Host));
    end;

    [Test]
    procedure C_AgcrR1_ListPlus_UT_Ins_Same()
    begin
        Initialize(3, true, 'ITEM');
        RunAgcrListPlus(1, 1, 2, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'L.AGCR(0  q=0 x=0)');
        Observer.Expect('new stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 H1:t=1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW x=) L.INSR(15000 NEW q=0) T.INS(15000 NEW q=0) L.V.end(15000 NEW) H.AGR(t=1 x.t=1) H.AGCR(t=1 x.t=1) L.AGR(15000 NEW q=0 x=0) L.AGR(20000 R2 q=2 x=15000) L.AGR(30000 R3 q=3 x=20000) L.AGR(15000 NEW q=0 x=30000) L.AGR(10000 R1 q=1 x=15000) L.AGR(15000 NEW q=0 x=10000) L.AGR(15000 NEW q=0 x=15000) L.AGCR(15000 NEW q=0 x=15000) O.AGR(10000 R1 q=1 x=10000) O.AGR(15000 NEW q=0 x=10000) O.AGR(20000 R2 q=2 x=15000) O.AGR(30000 R3 q=3 x=20000) O.AGR(10000 R1 q=1 x=30000) O.AGR(10000 R1 q=1 x=10000) O.AGCR(10000 R1 q=1 x=10000) B.AGR(t=1 x.t=1) B.AGCR(t=1 x.t=1)');
        Observer.Expect('item stored', 'rows H1/10000:R1:1 H1/15000:NEW:0 H1/20000:R2:2 H1/30000:R3:3 H1:t=1');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'rows H1/10000:R1:1 H1/15000:NEW:0 H1/20000:R2:2 H1/30000:R3:3 H1:t=1');
        Observer.Expect('item shown', 'line=15000 item=NEW qty=0');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', 'L.Q(15000 NEW q=7)');
        Observer.Expect('qty stored', 'rows H1/10000:R1:1 H1/15000:NEW:0 H1/20000:R2:2 H1/30000:R3:3 H1:t=1');
        Observer.Expect('last read ok', 'true');
        Observer.Expect('last read log', '');
        Observer.Expect('last read stored', 'rows H1/10000:R1:1 H1/15000:NEW:0 H1/20000:R2:2 H1/30000:R3:3 H1:t=1');
        Observer.Expect('last shown', 'line=15000 item=NEW qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.MODR(15000 NEW q=7) T.MOD(15000 NEW q=7)');
        Observer.Expect('close stored', 'rows H1/10000:R1:1 H1/15000:NEW:7 H1/20000:R2:2 H1/30000:R3:3 H1:t=1');
        Observer.Verify();
    end;

    [Test]
    procedure C_AgcrR1_ListPlus_UT_Ins_Chg()
    begin
        Initialize(3, true, 'ITEM HOST');
        RunAgcrListPlus(1, 1, 2, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'L.AGCR(0  q=0 x=0)');
        Observer.Expect('new stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 H1:t=1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW x=) L.INSR(15000 NEW q=0) T.INS(15000 NEW q=0) L.V.end(15000 NEW) H.AGR(t=2 x.t=1) H.AGCR(t=2 x.t=1) L.AGR(15000 NEW q=0 x=0) L.AGR(20000 R2 q=2 x=15000) L.AGR(30000 R3 q=3 x=20000) L.AGR(15000 NEW q=0 x=30000) L.AGR(10000 R1 q=1 x=15000) L.AGR(15000 NEW q=0 x=10000) L.AGR(15000 NEW q=0 x=15000) L.AGCR(15000 NEW q=0 x=15000) O.AGR(10000 R1 q=1 x=10000) O.AGR(15000 NEW q=0 x=10000) O.AGR(20000 R2 q=2 x=15000) O.AGR(30000 R3 q=3 x=20000) O.AGR(10000 R1 q=1 x=30000) O.AGR(10000 R1 q=1 x=10000) O.AGCR(10000 R1 q=1 x=10000) B.AGR(t=2 x.t=1) B.AGCR(t=2 x.t=1)');
        Observer.Expect('item stored', 'rows H1/10000:R1:1 H1/15000:NEW:0 H1/20000:R2:2 H1/30000:R3:3 H1:t=2');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'rows H1/10000:R1:1 H1/15000:NEW:0 H1/20000:R2:2 H1/30000:R3:3 H1:t=2');
        Observer.Expect('item shown', 'line=15000 item=NEW qty=0');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', 'L.Q(15000 NEW q=7)');
        Observer.Expect('qty stored', 'rows H1/10000:R1:1 H1/15000:NEW:0 H1/20000:R2:2 H1/30000:R3:3 H1:t=2');
        Observer.Expect('last read ok', 'true');
        Observer.Expect('last read log', '');
        Observer.Expect('last read stored', 'rows H1/10000:R1:1 H1/15000:NEW:0 H1/20000:R2:2 H1/30000:R3:3 H1:t=2');
        Observer.Expect('last shown', 'line=15000 item=NEW qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.MODR(15000 NEW q=7) T.MOD(15000 NEW q=7)');
        Observer.Expect('close stored', 'rows H1/10000:R1:1 H1/15000:NEW:7 H1/20000:R2:2 H1/30000:R3:3 H1:t=2');
        Observer.Verify();
    end;

    [Test]
    procedure C_AgcrR1_ListPlus_UF_Deny_Same()
    begin
        Initialize(3, false, 'ITEM DENY');
        RunAgcrListPlus(1, 1, 2, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'L.AGCR(0  q=0 x=0)');
        Observer.Expect('new stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 H1:t=1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW x=) L.V.end(0 NEW) H.AGR(t=1 x.t=1) H.AGCR(t=1 x.t=1) O.AGR(10000 R1 q=1 x=10000) O.AGR(20000 R2 q=2 x=10000) O.AGR(30000 R3 q=3 x=20000) O.AGR(10000 R1 q=1 x=30000) O.AGR(10000 R1 q=1 x=10000) O.AGCR(10000 R1 q=1 x=10000) B.AGR(t=1 x.t=1) B.AGCR(t=1 x.t=1)');
        Observer.Expect('item stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 H1:t=1');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 H1:t=1');
        Observer.Expect('item shown', 'line=0 item=NEW qty=0');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', 'L.Q(0 NEW q=7)');
        Observer.Expect('qty stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 H1:t=1');
        Observer.Expect('last read ok', 'true');
        Observer.Expect('last read log', '');
        Observer.Expect('last read stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 H1:t=1');
        Observer.Expect('last shown', 'line=0 item=NEW qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.INSR(15000 NEW q=7)');
        Observer.Expect('close stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 H1:t=1');
        Observer.Verify();
    end;

    [Test]
    procedure C_AgcrR1_ListPlus_UF_Deny_Chg()
    begin
        Initialize(3, false, 'ITEM HOST DENY');
        RunAgcrListPlus(1, 1, 2, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'L.AGCR(0  q=0 x=0)');
        Observer.Expect('new stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 H1:t=1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW x=) L.V.end(0 NEW) H.AGR(t=2 x.t=1) H.AGCR(t=2 x.t=1) O.AGR(10000 R1 q=1 x=10000) O.AGR(20000 R2 q=2 x=10000) O.AGR(30000 R3 q=3 x=20000) O.AGR(10000 R1 q=1 x=30000) O.AGR(10000 R1 q=1 x=10000) O.AGCR(10000 R1 q=1 x=10000) B.AGR(t=2 x.t=1) B.AGCR(t=2 x.t=1)');
        Observer.Expect('item stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 H1:t=2');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 H1:t=2');
        Observer.Expect('item shown', 'line=0 item=NEW qty=0');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', 'L.Q(0 NEW q=7)');
        Observer.Expect('qty stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 H1:t=2');
        Observer.Expect('last read ok', 'true');
        Observer.Expect('last read log', '');
        Observer.Expect('last read stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 H1:t=2');
        Observer.Expect('last shown', 'line=0 item=NEW qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.INSR(15000 NEW q=7)');
        Observer.Expect('close stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 H1:t=2');
        Observer.Verify();
    end;

    [Test]
    procedure C_AgcrR2_ListPlus_UT_Ins_Same()
    begin
        Initialize(3, true, 'ITEM');
        RunAgcrListPlus(1, 2, 2, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'L.AGCR(0  q=0 x=0)');
        Observer.Expect('new stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 H1:t=1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW x=) L.INSR(15000 NEW q=0) T.INS(15000 NEW q=0) L.V.end(15000 NEW) H.AGR(t=1 x.t=1) H.AGCR(t=1 x.t=1) L.AGR(15000 NEW q=0 x=0) L.AGR(20000 R2 q=2 x=15000) L.AGR(30000 R3 q=3 x=20000) L.AGR(15000 NEW q=0 x=30000) L.AGR(10000 R1 q=1 x=15000) L.AGR(15000 NEW q=0 x=10000) L.AGR(15000 NEW q=0 x=15000) L.AGCR(15000 NEW q=0 x=15000) O.AGR(20000 R2 q=2 x=20000) O.AGR(30000 R3 q=3 x=20000) O.AGR(20000 R2 q=2 x=30000) O.AGR(15000 NEW q=0 x=20000) O.AGR(10000 R1 q=1 x=15000) O.AGR(20000 R2 q=2 x=10000) O.AGR(20000 R2 q=2 x=20000) O.AGCR(20000 R2 q=2 x=20000) B.AGR(t=1 x.t=1) B.AGCR(t=1 x.t=1)');
        Observer.Expect('item stored', 'rows H1/10000:R1:1 H1/15000:NEW:0 H1/20000:R2:2 H1/30000:R3:3 H1:t=1');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'rows H1/10000:R1:1 H1/15000:NEW:0 H1/20000:R2:2 H1/30000:R3:3 H1:t=1');
        Observer.Expect('item shown', 'line=15000 item=NEW qty=0');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', 'L.Q(15000 NEW q=7)');
        Observer.Expect('qty stored', 'rows H1/10000:R1:1 H1/15000:NEW:0 H1/20000:R2:2 H1/30000:R3:3 H1:t=1');
        Observer.Expect('last read ok', 'true');
        Observer.Expect('last read log', '');
        Observer.Expect('last read stored', 'rows H1/10000:R1:1 H1/15000:NEW:0 H1/20000:R2:2 H1/30000:R3:3 H1:t=1');
        Observer.Expect('last shown', 'line=15000 item=NEW qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.MODR(15000 NEW q=7) T.MOD(15000 NEW q=7)');
        Observer.Expect('close stored', 'rows H1/10000:R1:1 H1/15000:NEW:7 H1/20000:R2:2 H1/30000:R3:3 H1:t=1');
        Observer.Verify();
    end;

    [Test]
    procedure C_AgcrR2_ListPlus_UT_Ins_Chg()
    begin
        Initialize(3, true, 'ITEM HOST');
        RunAgcrListPlus(1, 2, 2, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'L.AGCR(0  q=0 x=0)');
        Observer.Expect('new stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 H1:t=1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW x=) L.INSR(15000 NEW q=0) T.INS(15000 NEW q=0) L.V.end(15000 NEW) H.AGR(t=2 x.t=1) H.AGCR(t=2 x.t=1) L.AGR(15000 NEW q=0 x=0) L.AGR(20000 R2 q=2 x=15000) L.AGR(30000 R3 q=3 x=20000) L.AGR(15000 NEW q=0 x=30000) L.AGR(10000 R1 q=1 x=15000) L.AGR(15000 NEW q=0 x=10000) L.AGR(15000 NEW q=0 x=15000) L.AGCR(15000 NEW q=0 x=15000) O.AGR(20000 R2 q=2 x=20000) O.AGR(30000 R3 q=3 x=20000) O.AGR(20000 R2 q=2 x=30000) O.AGR(15000 NEW q=0 x=20000) O.AGR(10000 R1 q=1 x=15000) O.AGR(20000 R2 q=2 x=10000) O.AGR(20000 R2 q=2 x=20000) O.AGCR(20000 R2 q=2 x=20000) B.AGR(t=2 x.t=1) B.AGCR(t=2 x.t=1)');
        Observer.Expect('item stored', 'rows H1/10000:R1:1 H1/15000:NEW:0 H1/20000:R2:2 H1/30000:R3:3 H1:t=2');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'rows H1/10000:R1:1 H1/15000:NEW:0 H1/20000:R2:2 H1/30000:R3:3 H1:t=2');
        Observer.Expect('item shown', 'line=15000 item=NEW qty=0');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', 'L.Q(15000 NEW q=7)');
        Observer.Expect('qty stored', 'rows H1/10000:R1:1 H1/15000:NEW:0 H1/20000:R2:2 H1/30000:R3:3 H1:t=2');
        Observer.Expect('last read ok', 'true');
        Observer.Expect('last read log', '');
        Observer.Expect('last read stored', 'rows H1/10000:R1:1 H1/15000:NEW:0 H1/20000:R2:2 H1/30000:R3:3 H1:t=2');
        Observer.Expect('last shown', 'line=15000 item=NEW qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.MODR(15000 NEW q=7) T.MOD(15000 NEW q=7)');
        Observer.Expect('close stored', 'rows H1/10000:R1:1 H1/15000:NEW:7 H1/20000:R2:2 H1/30000:R3:3 H1:t=2');
        Observer.Verify();
    end;

    [Test]
    procedure C_AgcrR2_ListPlus_UT_Deny_Same()
    begin
        Initialize(3, true, 'ITEM DENY');
        RunAgcrListPlus(1, 2, 2, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'L.AGCR(0  q=0 x=0)');
        Observer.Expect('new stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 H1:t=1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW x=) L.INSR(15000 NEW q=0) L.V.end(15000 NEW) H.AGR(t=1 x.t=1) H.AGCR(t=1 x.t=1) L.AGR(20000 R2 q=2 x=0) L.AGR(30000 R3 q=3 x=20000) L.AGR(20000 R2 q=2 x=30000) L.AGR(10000 R1 q=1 x=20000) L.AGR(20000 R2 q=2 x=10000) L.AGR(20000 R2 q=2 x=20000) L.AGCR(20000 R2 q=2 x=15000) O.AGR(20000 R2 q=2 x=20000) O.AGR(30000 R3 q=3 x=20000) O.AGR(20000 R2 q=2 x=30000) O.AGR(10000 R1 q=1 x=20000) O.AGR(20000 R2 q=2 x=10000) O.AGR(20000 R2 q=2 x=20000) O.AGCR(20000 R2 q=2 x=20000) B.AGR(t=1 x.t=1) B.AGCR(t=1 x.t=1)');
        Observer.Expect('item stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 H1:t=1');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 H1:t=1');
        Observer.Expect('item shown', 'line=20000 item=R2 qty=2');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', 'L.Q(20000 R2 q=7)');
        Observer.Expect('qty stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 H1:t=1');
        Observer.Expect('last read ok', 'true');
        Observer.Expect('last read log', '');
        Observer.Expect('last read stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 H1:t=1');
        Observer.Expect('last shown', 'line=20000 item=R2 qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.MODR(20000 R2 q=7) T.MOD(20000 R2 q=7)');
        Observer.Expect('close stored', 'rows H1/10000:R1:1 H1/20000:R2:7 H1/30000:R3:3 H1:t=1');
        Observer.Verify();
    end;

    [Test]
    procedure C_AgcrR2_ListPlus_UT_Deny_Chg()
    begin
        Initialize(3, true, 'ITEM HOST DENY');
        RunAgcrListPlus(1, 2, 2, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'L.AGCR(0  q=0 x=0)');
        Observer.Expect('new stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 H1:t=1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW x=) L.INSR(15000 NEW q=0) L.V.end(15000 NEW) H.AGR(t=2 x.t=1) H.AGCR(t=2 x.t=1) L.AGR(20000 R2 q=2 x=0) L.AGR(30000 R3 q=3 x=20000) L.AGR(20000 R2 q=2 x=30000) L.AGR(10000 R1 q=1 x=20000) L.AGR(20000 R2 q=2 x=10000) L.AGR(20000 R2 q=2 x=20000) L.AGCR(20000 R2 q=2 x=15000) O.AGR(20000 R2 q=2 x=20000) O.AGR(30000 R3 q=3 x=20000) O.AGR(20000 R2 q=2 x=30000) O.AGR(10000 R1 q=1 x=20000) O.AGR(20000 R2 q=2 x=10000) O.AGR(20000 R2 q=2 x=20000) O.AGCR(20000 R2 q=2 x=20000) B.AGR(t=2 x.t=1) B.AGCR(t=2 x.t=1)');
        Observer.Expect('item stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 H1:t=2');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 H1:t=2');
        Observer.Expect('item shown', 'line=20000 item=R2 qty=2');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', 'L.Q(20000 R2 q=7)');
        Observer.Expect('qty stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 H1:t=2');
        Observer.Expect('last read ok', 'true');
        Observer.Expect('last read log', '');
        Observer.Expect('last read stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 H1:t=2');
        Observer.Expect('last shown', 'line=20000 item=R2 qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.MODR(20000 R2 q=7) T.MOD(20000 R2 q=7)');
        Observer.Expect('close stored', 'rows H1/10000:R1:1 H1/20000:R2:7 H1/30000:R3:3 H1:t=2');
        Observer.Verify();
    end;

    [Test]
    procedure C_AgcrR2_ListPlus_UF_Ins_Same()
    begin
        Initialize(3, false, 'ITEM');
        RunAgcrListPlus(1, 2, 2, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'L.AGCR(0  q=0 x=0)');
        Observer.Expect('new stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 H1:t=1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW x=) L.V.end(0 NEW) H.AGR(t=1 x.t=1) H.AGCR(t=1 x.t=1) O.AGR(20000 R2 q=2 x=20000) O.AGR(30000 R3 q=3 x=20000) O.AGR(20000 R2 q=2 x=30000) O.AGR(10000 R1 q=1 x=20000) O.AGR(20000 R2 q=2 x=10000) O.AGR(20000 R2 q=2 x=20000) O.AGCR(20000 R2 q=2 x=20000) B.AGR(t=1 x.t=1) B.AGCR(t=1 x.t=1)');
        Observer.Expect('item stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 H1:t=1');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 H1:t=1');
        Observer.Expect('item shown', 'line=0 item=NEW qty=0');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', 'L.Q(0 NEW q=7)');
        Observer.Expect('qty stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 H1:t=1');
        Observer.Expect('last read ok', 'true');
        Observer.Expect('last read log', '');
        Observer.Expect('last read stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 H1:t=1');
        Observer.Expect('last shown', 'line=0 item=NEW qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.INSR(15000 NEW q=7) T.INS(15000 NEW q=7)');
        Observer.Expect('close stored', 'rows H1/10000:R1:1 H1/15000:NEW:7 H1/20000:R2:2 H1/30000:R3:3 H1:t=1');
        Observer.Verify();
    end;

    [Test]
    procedure C_AgcrR2_ListPlus_UF_Ins_Chg()
    begin
        Initialize(3, false, 'ITEM HOST');
        RunAgcrListPlus(1, 2, 2, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'L.AGCR(0  q=0 x=0)');
        Observer.Expect('new stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 H1:t=1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW x=) L.V.end(0 NEW) H.AGR(t=2 x.t=1) H.AGCR(t=2 x.t=1) O.AGR(20000 R2 q=2 x=20000) O.AGR(30000 R3 q=3 x=20000) O.AGR(20000 R2 q=2 x=30000) O.AGR(10000 R1 q=1 x=20000) O.AGR(20000 R2 q=2 x=10000) O.AGR(20000 R2 q=2 x=20000) O.AGCR(20000 R2 q=2 x=20000) B.AGR(t=2 x.t=1) B.AGCR(t=2 x.t=1)');
        Observer.Expect('item stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 H1:t=2');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 H1:t=2');
        Observer.Expect('item shown', 'line=0 item=NEW qty=0');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', 'L.Q(0 NEW q=7)');
        Observer.Expect('qty stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 H1:t=2');
        Observer.Expect('last read ok', 'true');
        Observer.Expect('last read log', '');
        Observer.Expect('last read stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 H1:t=2');
        Observer.Expect('last shown', 'line=0 item=NEW qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.INSR(15000 NEW q=7) T.INS(15000 NEW q=7)');
        Observer.Expect('close stored', 'rows H1/10000:R1:1 H1/15000:NEW:7 H1/20000:R2:2 H1/30000:R3:3 H1:t=2');
        Observer.Verify();
    end;

    [Test]
    procedure C_AgcrR2_ListPlus_UF_Deny_Same()
    begin
        Initialize(3, false, 'ITEM DENY');
        RunAgcrListPlus(1, 2, 2, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'L.AGCR(0  q=0 x=0)');
        Observer.Expect('new stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 H1:t=1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW x=) L.V.end(0 NEW) H.AGR(t=1 x.t=1) H.AGCR(t=1 x.t=1) O.AGR(20000 R2 q=2 x=20000) O.AGR(30000 R3 q=3 x=20000) O.AGR(20000 R2 q=2 x=30000) O.AGR(10000 R1 q=1 x=20000) O.AGR(20000 R2 q=2 x=10000) O.AGR(20000 R2 q=2 x=20000) O.AGCR(20000 R2 q=2 x=20000) B.AGR(t=1 x.t=1) B.AGCR(t=1 x.t=1)');
        Observer.Expect('item stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 H1:t=1');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 H1:t=1');
        Observer.Expect('item shown', 'line=0 item=NEW qty=0');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', 'L.Q(0 NEW q=7)');
        Observer.Expect('qty stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 H1:t=1');
        Observer.Expect('last read ok', 'true');
        Observer.Expect('last read log', '');
        Observer.Expect('last read stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 H1:t=1');
        Observer.Expect('last shown', 'line=0 item=NEW qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.INSR(15000 NEW q=7)');
        Observer.Expect('close stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 H1:t=1');
        Observer.Verify();
    end;

    [Test]
    procedure C_AgcrR2_ListPlus_UF_Deny_Chg()
    begin
        Initialize(3, false, 'ITEM HOST DENY');
        RunAgcrListPlus(1, 2, 2, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'L.AGCR(0  q=0 x=0)');
        Observer.Expect('new stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 H1:t=1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW x=) L.V.end(0 NEW) H.AGR(t=2 x.t=1) H.AGCR(t=2 x.t=1) O.AGR(20000 R2 q=2 x=20000) O.AGR(30000 R3 q=3 x=20000) O.AGR(20000 R2 q=2 x=30000) O.AGR(10000 R1 q=1 x=20000) O.AGR(20000 R2 q=2 x=10000) O.AGR(20000 R2 q=2 x=20000) O.AGCR(20000 R2 q=2 x=20000) B.AGR(t=2 x.t=1) B.AGCR(t=2 x.t=1)');
        Observer.Expect('item stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 H1:t=2');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 H1:t=2');
        Observer.Expect('item shown', 'line=0 item=NEW qty=0');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', 'L.Q(0 NEW q=7)');
        Observer.Expect('qty stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 H1:t=2');
        Observer.Expect('last read ok', 'true');
        Observer.Expect('last read log', '');
        Observer.Expect('last read stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 H1:t=2');
        Observer.Expect('last shown', 'line=0 item=NEW qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.INSR(15000 NEW q=7)');
        Observer.Expect('close stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 H1:t=2');
        Observer.Verify();
    end;

    [Test]
    procedure C_NoAgcrR1_ListPlus_UT_Ins_Same()
    begin
        Initialize(3, true, 'ITEM');
        RunNoAgcrListPlus(1, 1, 2, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'L.AGCR(0  q=0 x=0)');
        Observer.Expect('new stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 H1:t=1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW x=) L.INSR(15000 NEW q=0) T.INS(15000 NEW q=0) L.V.end(15000 NEW) H.AGR(t=1 x.t=1) H.AGCR(t=1 x.t=1) L.AGR(15000 NEW q=0 x=0) L.AGR(20000 R2 q=2 x=15000) L.AGR(30000 R3 q=3 x=20000) L.AGR(15000 NEW q=0 x=30000) L.AGR(10000 R1 q=1 x=15000) L.AGR(15000 NEW q=0 x=10000) L.AGR(15000 NEW q=0 x=15000) L.AGCR(15000 NEW q=0 x=15000) O.AGR(10000 R1 q=1 x=10000) O.AGR(15000 NEW q=0 x=10000) O.AGR(20000 R2 q=2 x=15000) O.AGR(30000 R3 q=3 x=20000) O.AGR(10000 R1 q=1 x=30000) B.AGR(t=1 x.t=1) B.AGCR(t=1 x.t=1)');
        Observer.Expect('item stored', 'rows H1/10000:R1:1 H1/15000:NEW:0 H1/20000:R2:2 H1/30000:R3:3 H1:t=1');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'rows H1/10000:R1:1 H1/15000:NEW:0 H1/20000:R2:2 H1/30000:R3:3 H1:t=1');
        Observer.Expect('item shown', 'line=15000 item=NEW qty=0');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', 'L.Q(15000 NEW q=7)');
        Observer.Expect('qty stored', 'rows H1/10000:R1:1 H1/15000:NEW:0 H1/20000:R2:2 H1/30000:R3:3 H1:t=1');
        Observer.Expect('last read ok', 'true');
        Observer.Expect('last read log', '');
        Observer.Expect('last read stored', 'rows H1/10000:R1:1 H1/15000:NEW:0 H1/20000:R2:2 H1/30000:R3:3 H1:t=1');
        Observer.Expect('last shown', 'line=15000 item=NEW qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.MODR(15000 NEW q=7) T.MOD(15000 NEW q=7)');
        Observer.Expect('close stored', 'rows H1/10000:R1:1 H1/15000:NEW:7 H1/20000:R2:2 H1/30000:R3:3 H1:t=1');
        Observer.Verify();
    end;

    [Test]
    procedure C_NoAgcrR1_ListPlus_UT_Ins_Chg()
    begin
        Initialize(3, true, 'ITEM HOST');
        RunNoAgcrListPlus(1, 1, 2, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'L.AGCR(0  q=0 x=0)');
        Observer.Expect('new stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 H1:t=1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW x=) L.INSR(15000 NEW q=0) T.INS(15000 NEW q=0) L.V.end(15000 NEW) H.AGR(t=2 x.t=1) H.AGCR(t=2 x.t=1) L.AGR(15000 NEW q=0 x=0) L.AGR(20000 R2 q=2 x=15000) L.AGR(30000 R3 q=3 x=20000) L.AGR(15000 NEW q=0 x=30000) L.AGR(10000 R1 q=1 x=15000) L.AGR(15000 NEW q=0 x=10000) L.AGR(15000 NEW q=0 x=15000) L.AGCR(15000 NEW q=0 x=15000) O.AGR(10000 R1 q=1 x=10000) O.AGR(15000 NEW q=0 x=10000) O.AGR(20000 R2 q=2 x=15000) O.AGR(30000 R3 q=3 x=20000) O.AGR(10000 R1 q=1 x=30000) B.AGR(t=2 x.t=1) B.AGCR(t=2 x.t=1)');
        Observer.Expect('item stored', 'rows H1/10000:R1:1 H1/15000:NEW:0 H1/20000:R2:2 H1/30000:R3:3 H1:t=2');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'rows H1/10000:R1:1 H1/15000:NEW:0 H1/20000:R2:2 H1/30000:R3:3 H1:t=2');
        Observer.Expect('item shown', 'line=15000 item=NEW qty=0');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', 'L.Q(15000 NEW q=7)');
        Observer.Expect('qty stored', 'rows H1/10000:R1:1 H1/15000:NEW:0 H1/20000:R2:2 H1/30000:R3:3 H1:t=2');
        Observer.Expect('last read ok', 'true');
        Observer.Expect('last read log', '');
        Observer.Expect('last read stored', 'rows H1/10000:R1:1 H1/15000:NEW:0 H1/20000:R2:2 H1/30000:R3:3 H1:t=2');
        Observer.Expect('last shown', 'line=15000 item=NEW qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.MODR(15000 NEW q=7) T.MOD(15000 NEW q=7)');
        Observer.Expect('close stored', 'rows H1/10000:R1:1 H1/15000:NEW:7 H1/20000:R2:2 H1/30000:R3:3 H1:t=2');
        Observer.Verify();
    end;

    [Test]
    procedure C_NoAgcrR1_ListPlus_UT_Deny_Same()
    begin
        Initialize(3, true, 'ITEM DENY');
        RunNoAgcrListPlus(1, 1, 2, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'L.AGCR(0  q=0 x=0)');
        Observer.Expect('new stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 H1:t=1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW x=) L.INSR(15000 NEW q=0) L.V.end(15000 NEW) H.AGR(t=1 x.t=1) H.AGCR(t=1 x.t=1) L.AGR(20000 R2 q=2 x=0) L.AGR(30000 R3 q=3 x=20000) L.AGR(20000 R2 q=2 x=30000) L.AGR(10000 R1 q=1 x=20000) L.AGR(20000 R2 q=2 x=10000) L.AGR(20000 R2 q=2 x=20000) L.AGCR(20000 R2 q=2 x=15000) O.AGR(10000 R1 q=1 x=10000) O.AGR(20000 R2 q=2 x=10000) O.AGR(30000 R3 q=3 x=20000) O.AGR(10000 R1 q=1 x=30000) B.AGR(t=1 x.t=1) B.AGCR(t=1 x.t=1)');
        Observer.Expect('item stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 H1:t=1');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 H1:t=1');
        Observer.Expect('item shown', 'line=20000 item=R2 qty=2');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', 'L.Q(20000 R2 q=7)');
        Observer.Expect('qty stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 H1:t=1');
        Observer.Expect('last read ok', 'true');
        Observer.Expect('last read log', '');
        Observer.Expect('last read stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 H1:t=1');
        Observer.Expect('last shown', 'line=20000 item=R2 qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.MODR(20000 R2 q=7) T.MOD(20000 R2 q=7)');
        Observer.Expect('close stored', 'rows H1/10000:R1:1 H1/20000:R2:7 H1/30000:R3:3 H1:t=1');
        Observer.Verify();
    end;

    [Test]
    procedure C_NoAgcrR1_ListPlus_UT_Deny_Chg()
    begin
        Initialize(3, true, 'ITEM HOST DENY');
        RunNoAgcrListPlus(1, 1, 2, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'L.AGCR(0  q=0 x=0)');
        Observer.Expect('new stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 H1:t=1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW x=) L.INSR(15000 NEW q=0) L.V.end(15000 NEW) H.AGR(t=2 x.t=1) H.AGCR(t=2 x.t=1) L.AGR(20000 R2 q=2 x=0) L.AGR(30000 R3 q=3 x=20000) L.AGR(20000 R2 q=2 x=30000) L.AGR(10000 R1 q=1 x=20000) L.AGR(20000 R2 q=2 x=10000) L.AGR(20000 R2 q=2 x=20000) L.AGCR(20000 R2 q=2 x=15000) O.AGR(10000 R1 q=1 x=10000) O.AGR(20000 R2 q=2 x=10000) O.AGR(30000 R3 q=3 x=20000) O.AGR(10000 R1 q=1 x=30000) B.AGR(t=2 x.t=1) B.AGCR(t=2 x.t=1)');
        Observer.Expect('item stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 H1:t=2');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 H1:t=2');
        Observer.Expect('item shown', 'line=20000 item=R2 qty=2');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', 'L.Q(20000 R2 q=7)');
        Observer.Expect('qty stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 H1:t=2');
        Observer.Expect('last read ok', 'true');
        Observer.Expect('last read log', '');
        Observer.Expect('last read stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 H1:t=2');
        Observer.Expect('last shown', 'line=20000 item=R2 qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.MODR(20000 R2 q=7) T.MOD(20000 R2 q=7)');
        Observer.Expect('close stored', 'rows H1/10000:R1:1 H1/20000:R2:7 H1/30000:R3:3 H1:t=2');
        Observer.Verify();
    end;

    [Test]
    procedure C_NoAgcrR1_ListPlus_UF_Ins_Same()
    begin
        Initialize(3, false, 'ITEM');
        RunNoAgcrListPlus(1, 1, 2, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'L.AGCR(0  q=0 x=0)');
        Observer.Expect('new stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 H1:t=1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW x=) L.V.end(0 NEW) H.AGR(t=1 x.t=1) H.AGCR(t=1 x.t=1) O.AGR(10000 R1 q=1 x=10000) O.AGR(20000 R2 q=2 x=10000) O.AGR(30000 R3 q=3 x=20000) O.AGR(10000 R1 q=1 x=30000) B.AGR(t=1 x.t=1) B.AGCR(t=1 x.t=1)');
        Observer.Expect('item stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 H1:t=1');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 H1:t=1');
        Observer.Expect('item shown', 'line=0 item=NEW qty=0');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', 'L.Q(0 NEW q=7)');
        Observer.Expect('qty stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 H1:t=1');
        Observer.Expect('last read ok', 'true');
        Observer.Expect('last read log', '');
        Observer.Expect('last read stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 H1:t=1');
        Observer.Expect('last shown', 'line=0 item=NEW qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.INSR(15000 NEW q=7) T.INS(15000 NEW q=7)');
        Observer.Expect('close stored', 'rows H1/10000:R1:1 H1/15000:NEW:7 H1/20000:R2:2 H1/30000:R3:3 H1:t=1');
        Observer.Verify();
    end;

    [Test]
    procedure C_NoAgcrR1_ListPlus_UF_Ins_Chg()
    begin
        Initialize(3, false, 'ITEM HOST');
        RunNoAgcrListPlus(1, 1, 2, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'L.AGCR(0  q=0 x=0)');
        Observer.Expect('new stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 H1:t=1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW x=) L.V.end(0 NEW) H.AGR(t=2 x.t=1) H.AGCR(t=2 x.t=1) O.AGR(10000 R1 q=1 x=10000) O.AGR(20000 R2 q=2 x=10000) O.AGR(30000 R3 q=3 x=20000) O.AGR(10000 R1 q=1 x=30000) B.AGR(t=2 x.t=1) B.AGCR(t=2 x.t=1)');
        Observer.Expect('item stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 H1:t=2');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 H1:t=2');
        Observer.Expect('item shown', 'line=0 item=NEW qty=0');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', 'L.Q(0 NEW q=7)');
        Observer.Expect('qty stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 H1:t=2');
        Observer.Expect('last read ok', 'true');
        Observer.Expect('last read log', '');
        Observer.Expect('last read stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 H1:t=2');
        Observer.Expect('last shown', 'line=0 item=NEW qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.INSR(15000 NEW q=7) T.INS(15000 NEW q=7)');
        Observer.Expect('close stored', 'rows H1/10000:R1:1 H1/15000:NEW:7 H1/20000:R2:2 H1/30000:R3:3 H1:t=2');
        Observer.Verify();
    end;

    [Test]
    procedure C_NoAgcrR1_ListPlus_UF_Deny_Same()
    begin
        Initialize(3, false, 'ITEM DENY');
        RunNoAgcrListPlus(1, 1, 2, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'L.AGCR(0  q=0 x=0)');
        Observer.Expect('new stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 H1:t=1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW x=) L.V.end(0 NEW) H.AGR(t=1 x.t=1) H.AGCR(t=1 x.t=1) O.AGR(10000 R1 q=1 x=10000) O.AGR(20000 R2 q=2 x=10000) O.AGR(30000 R3 q=3 x=20000) O.AGR(10000 R1 q=1 x=30000) B.AGR(t=1 x.t=1) B.AGCR(t=1 x.t=1)');
        Observer.Expect('item stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 H1:t=1');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 H1:t=1');
        Observer.Expect('item shown', 'line=0 item=NEW qty=0');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', 'L.Q(0 NEW q=7)');
        Observer.Expect('qty stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 H1:t=1');
        Observer.Expect('last read ok', 'true');
        Observer.Expect('last read log', '');
        Observer.Expect('last read stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 H1:t=1');
        Observer.Expect('last shown', 'line=0 item=NEW qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.INSR(15000 NEW q=7)');
        Observer.Expect('close stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 H1:t=1');
        Observer.Verify();
    end;

    [Test]
    procedure C_NoAgcrR1_ListPlus_UF_Deny_Chg()
    begin
        Initialize(3, false, 'ITEM HOST DENY');
        RunNoAgcrListPlus(1, 1, 2, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'L.AGCR(0  q=0 x=0)');
        Observer.Expect('new stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 H1:t=1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW x=) L.V.end(0 NEW) H.AGR(t=2 x.t=1) H.AGCR(t=2 x.t=1) O.AGR(10000 R1 q=1 x=10000) O.AGR(20000 R2 q=2 x=10000) O.AGR(30000 R3 q=3 x=20000) O.AGR(10000 R1 q=1 x=30000) B.AGR(t=2 x.t=1) B.AGCR(t=2 x.t=1)');
        Observer.Expect('item stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 H1:t=2');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 H1:t=2');
        Observer.Expect('item shown', 'line=0 item=NEW qty=0');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', 'L.Q(0 NEW q=7)');
        Observer.Expect('qty stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 H1:t=2');
        Observer.Expect('last read ok', 'true');
        Observer.Expect('last read log', '');
        Observer.Expect('last read stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 H1:t=2');
        Observer.Expect('last shown', 'line=0 item=NEW qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.INSR(15000 NEW q=7)');
        Observer.Expect('close stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 H1:t=2');
        Observer.Verify();
    end;

    [Test]
    procedure C_NoAgcrR2_ListPlus_UT_Ins_Same()
    begin
        Initialize(3, true, 'ITEM');
        RunNoAgcrListPlus(1, 2, 2, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'L.AGCR(0  q=0 x=0)');
        Observer.Expect('new stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 H1:t=1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW x=) L.INSR(15000 NEW q=0) T.INS(15000 NEW q=0) L.V.end(15000 NEW) H.AGR(t=1 x.t=1) H.AGCR(t=1 x.t=1) L.AGR(15000 NEW q=0 x=0) L.AGR(20000 R2 q=2 x=15000) L.AGR(30000 R3 q=3 x=20000) L.AGR(15000 NEW q=0 x=30000) L.AGR(10000 R1 q=1 x=15000) L.AGR(15000 NEW q=0 x=10000) L.AGR(15000 NEW q=0 x=15000) L.AGCR(15000 NEW q=0 x=15000) O.AGR(20000 R2 q=2 x=10000) O.AGR(20000 R2 q=2 x=20000) O.AGR(30000 R3 q=3 x=20000) O.AGR(20000 R2 q=2 x=30000) O.AGR(15000 NEW q=0 x=20000) O.AGR(10000 R1 q=1 x=15000) B.AGR(t=1 x.t=1) B.AGCR(t=1 x.t=1)');
        Observer.Expect('item stored', 'rows H1/10000:R1:1 H1/15000:NEW:0 H1/20000:R2:2 H1/30000:R3:3 H1:t=1');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'rows H1/10000:R1:1 H1/15000:NEW:0 H1/20000:R2:2 H1/30000:R3:3 H1:t=1');
        Observer.Expect('item shown', 'line=15000 item=NEW qty=0');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', 'L.Q(15000 NEW q=7)');
        Observer.Expect('qty stored', 'rows H1/10000:R1:1 H1/15000:NEW:0 H1/20000:R2:2 H1/30000:R3:3 H1:t=1');
        Observer.Expect('last read ok', 'true');
        Observer.Expect('last read log', '');
        Observer.Expect('last read stored', 'rows H1/10000:R1:1 H1/15000:NEW:0 H1/20000:R2:2 H1/30000:R3:3 H1:t=1');
        Observer.Expect('last shown', 'line=15000 item=NEW qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.MODR(15000 NEW q=7) T.MOD(15000 NEW q=7) O.AGR(20000 R2 q=2 x=10000)');
        Observer.Expect('close stored', 'rows H1/10000:R1:1 H1/15000:NEW:7 H1/20000:R2:2 H1/30000:R3:3 H1:t=1');
        Observer.Verify();
    end;

    [Test]
    procedure C_NoAgcrR2_ListPlus_UT_Ins_Chg()
    begin
        Initialize(3, true, 'ITEM HOST');
        RunNoAgcrListPlus(1, 2, 2, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'L.AGCR(0  q=0 x=0)');
        Observer.Expect('new stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 H1:t=1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW x=) L.INSR(15000 NEW q=0) T.INS(15000 NEW q=0) L.V.end(15000 NEW) H.AGR(t=2 x.t=1) H.AGCR(t=2 x.t=1) L.AGR(15000 NEW q=0 x=0) L.AGR(20000 R2 q=2 x=15000) L.AGR(30000 R3 q=3 x=20000) L.AGR(15000 NEW q=0 x=30000) L.AGR(10000 R1 q=1 x=15000) L.AGR(15000 NEW q=0 x=10000) L.AGR(15000 NEW q=0 x=15000) L.AGCR(15000 NEW q=0 x=15000) O.AGR(20000 R2 q=2 x=10000) O.AGR(20000 R2 q=2 x=20000) O.AGR(30000 R3 q=3 x=20000) O.AGR(20000 R2 q=2 x=30000) O.AGR(15000 NEW q=0 x=20000) O.AGR(10000 R1 q=1 x=15000) B.AGR(t=2 x.t=1) B.AGCR(t=2 x.t=1)');
        Observer.Expect('item stored', 'rows H1/10000:R1:1 H1/15000:NEW:0 H1/20000:R2:2 H1/30000:R3:3 H1:t=2');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'rows H1/10000:R1:1 H1/15000:NEW:0 H1/20000:R2:2 H1/30000:R3:3 H1:t=2');
        Observer.Expect('item shown', 'line=15000 item=NEW qty=0');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', 'L.Q(15000 NEW q=7)');
        Observer.Expect('qty stored', 'rows H1/10000:R1:1 H1/15000:NEW:0 H1/20000:R2:2 H1/30000:R3:3 H1:t=2');
        Observer.Expect('last read ok', 'true');
        Observer.Expect('last read log', '');
        Observer.Expect('last read stored', 'rows H1/10000:R1:1 H1/15000:NEW:0 H1/20000:R2:2 H1/30000:R3:3 H1:t=2');
        Observer.Expect('last shown', 'line=15000 item=NEW qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.MODR(15000 NEW q=7) T.MOD(15000 NEW q=7) O.AGR(20000 R2 q=2 x=10000)');
        Observer.Expect('close stored', 'rows H1/10000:R1:1 H1/15000:NEW:7 H1/20000:R2:2 H1/30000:R3:3 H1:t=2');
        Observer.Verify();
    end;

    [Test]
    procedure C_NoAgcrR2_ListPlus_UT_Deny_Same()
    begin
        Initialize(3, true, 'ITEM DENY');
        RunNoAgcrListPlus(1, 2, 2, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'L.AGCR(0  q=0 x=0)');
        Observer.Expect('new stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 H1:t=1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW x=) L.INSR(15000 NEW q=0) L.V.end(15000 NEW) H.AGR(t=1 x.t=1) H.AGCR(t=1 x.t=1) L.AGR(20000 R2 q=2 x=0) L.AGR(30000 R3 q=3 x=20000) L.AGR(20000 R2 q=2 x=30000) L.AGR(10000 R1 q=1 x=20000) L.AGR(20000 R2 q=2 x=10000) L.AGR(20000 R2 q=2 x=20000) L.AGCR(20000 R2 q=2 x=15000) O.AGR(20000 R2 q=2 x=10000) O.AGR(20000 R2 q=2 x=20000) O.AGR(30000 R3 q=3 x=20000) O.AGR(20000 R2 q=2 x=30000) O.AGR(10000 R1 q=1 x=20000) B.AGR(t=1 x.t=1) B.AGCR(t=1 x.t=1)');
        Observer.Expect('item stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 H1:t=1');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 H1:t=1');
        Observer.Expect('item shown', 'line=20000 item=R2 qty=2');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', 'L.Q(20000 R2 q=7)');
        Observer.Expect('qty stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 H1:t=1');
        Observer.Expect('last read ok', 'true');
        Observer.Expect('last read log', '');
        Observer.Expect('last read stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 H1:t=1');
        Observer.Expect('last shown', 'line=20000 item=R2 qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.MODR(20000 R2 q=7) T.MOD(20000 R2 q=7) O.AGR(20000 R2 q=7 x=10000)');
        Observer.Expect('close stored', 'rows H1/10000:R1:1 H1/20000:R2:7 H1/30000:R3:3 H1:t=1');
        Observer.Verify();
    end;

    [Test]
    procedure C_NoAgcrR2_ListPlus_UT_Deny_Chg()
    begin
        Initialize(3, true, 'ITEM HOST DENY');
        RunNoAgcrListPlus(1, 2, 2, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'L.AGCR(0  q=0 x=0)');
        Observer.Expect('new stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 H1:t=1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW x=) L.INSR(15000 NEW q=0) L.V.end(15000 NEW) H.AGR(t=2 x.t=1) H.AGCR(t=2 x.t=1) L.AGR(20000 R2 q=2 x=0) L.AGR(30000 R3 q=3 x=20000) L.AGR(20000 R2 q=2 x=30000) L.AGR(10000 R1 q=1 x=20000) L.AGR(20000 R2 q=2 x=10000) L.AGR(20000 R2 q=2 x=20000) L.AGCR(20000 R2 q=2 x=15000) O.AGR(20000 R2 q=2 x=10000) O.AGR(20000 R2 q=2 x=20000) O.AGR(30000 R3 q=3 x=20000) O.AGR(20000 R2 q=2 x=30000) O.AGR(10000 R1 q=1 x=20000) B.AGR(t=2 x.t=1) B.AGCR(t=2 x.t=1)');
        Observer.Expect('item stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 H1:t=2');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 H1:t=2');
        Observer.Expect('item shown', 'line=20000 item=R2 qty=2');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', 'L.Q(20000 R2 q=7)');
        Observer.Expect('qty stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 H1:t=2');
        Observer.Expect('last read ok', 'true');
        Observer.Expect('last read log', '');
        Observer.Expect('last read stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 H1:t=2');
        Observer.Expect('last shown', 'line=20000 item=R2 qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.MODR(20000 R2 q=7) T.MOD(20000 R2 q=7) O.AGR(20000 R2 q=7 x=10000)');
        Observer.Expect('close stored', 'rows H1/10000:R1:1 H1/20000:R2:7 H1/30000:R3:3 H1:t=2');
        Observer.Verify();
    end;

    [Test]
    procedure C_NoAgcrR2_ListPlus_UF_Ins_Same()
    begin
        Initialize(3, false, 'ITEM');
        RunNoAgcrListPlus(1, 2, 2, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'L.AGCR(0  q=0 x=0)');
        Observer.Expect('new stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 H1:t=1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW x=) L.V.end(0 NEW) H.AGR(t=1 x.t=1) H.AGCR(t=1 x.t=1) O.AGR(20000 R2 q=2 x=10000) O.AGR(20000 R2 q=2 x=20000) O.AGR(30000 R3 q=3 x=20000) O.AGR(20000 R2 q=2 x=30000) O.AGR(10000 R1 q=1 x=20000) B.AGR(t=1 x.t=1) B.AGCR(t=1 x.t=1)');
        Observer.Expect('item stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 H1:t=1');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 H1:t=1');
        Observer.Expect('item shown', 'line=0 item=NEW qty=0');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', 'L.Q(0 NEW q=7)');
        Observer.Expect('qty stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 H1:t=1');
        Observer.Expect('last read ok', 'true');
        Observer.Expect('last read log', '');
        Observer.Expect('last read stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 H1:t=1');
        Observer.Expect('last shown', 'line=0 item=NEW qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.INSR(15000 NEW q=7) T.INS(15000 NEW q=7) O.AGR(20000 R2 q=2 x=10000)');
        Observer.Expect('close stored', 'rows H1/10000:R1:1 H1/15000:NEW:7 H1/20000:R2:2 H1/30000:R3:3 H1:t=1');
        Observer.Verify();
    end;

    [Test]
    procedure C_NoAgcrR2_ListPlus_UF_Ins_Chg()
    begin
        Initialize(3, false, 'ITEM HOST');
        RunNoAgcrListPlus(1, 2, 2, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'L.AGCR(0  q=0 x=0)');
        Observer.Expect('new stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 H1:t=1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW x=) L.V.end(0 NEW) H.AGR(t=2 x.t=1) H.AGCR(t=2 x.t=1) O.AGR(20000 R2 q=2 x=10000) O.AGR(20000 R2 q=2 x=20000) O.AGR(30000 R3 q=3 x=20000) O.AGR(20000 R2 q=2 x=30000) O.AGR(10000 R1 q=1 x=20000) B.AGR(t=2 x.t=1) B.AGCR(t=2 x.t=1)');
        Observer.Expect('item stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 H1:t=2');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 H1:t=2');
        Observer.Expect('item shown', 'line=0 item=NEW qty=0');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', 'L.Q(0 NEW q=7)');
        Observer.Expect('qty stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 H1:t=2');
        Observer.Expect('last read ok', 'true');
        Observer.Expect('last read log', '');
        Observer.Expect('last read stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 H1:t=2');
        Observer.Expect('last shown', 'line=0 item=NEW qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.INSR(15000 NEW q=7) T.INS(15000 NEW q=7) O.AGR(20000 R2 q=2 x=10000)');
        Observer.Expect('close stored', 'rows H1/10000:R1:1 H1/15000:NEW:7 H1/20000:R2:2 H1/30000:R3:3 H1:t=2');
        Observer.Verify();
    end;

    [Test]
    procedure C_NoAgcrR2_ListPlus_UF_Deny_Same()
    begin
        Initialize(3, false, 'ITEM DENY');
        RunNoAgcrListPlus(1, 2, 2, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'L.AGCR(0  q=0 x=0)');
        Observer.Expect('new stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 H1:t=1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW x=) L.V.end(0 NEW) H.AGR(t=1 x.t=1) H.AGCR(t=1 x.t=1) O.AGR(20000 R2 q=2 x=10000) O.AGR(20000 R2 q=2 x=20000) O.AGR(30000 R3 q=3 x=20000) O.AGR(20000 R2 q=2 x=30000) O.AGR(10000 R1 q=1 x=20000) B.AGR(t=1 x.t=1) B.AGCR(t=1 x.t=1)');
        Observer.Expect('item stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 H1:t=1');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 H1:t=1');
        Observer.Expect('item shown', 'line=0 item=NEW qty=0');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', 'L.Q(0 NEW q=7)');
        Observer.Expect('qty stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 H1:t=1');
        Observer.Expect('last read ok', 'true');
        Observer.Expect('last read log', '');
        Observer.Expect('last read stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 H1:t=1');
        Observer.Expect('last shown', 'line=0 item=NEW qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.INSR(15000 NEW q=7) O.AGR(20000 R2 q=2 x=10000)');
        Observer.Expect('close stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 H1:t=1');
        Observer.Verify();
    end;

    [Test]
    procedure C_NoAgcrR2_ListPlus_UF_Deny_Chg()
    begin
        Initialize(3, false, 'ITEM HOST DENY');
        RunNoAgcrListPlus(1, 2, 2, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'L.AGCR(0  q=0 x=0)');
        Observer.Expect('new stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 H1:t=1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW x=) L.V.end(0 NEW) H.AGR(t=2 x.t=1) H.AGCR(t=2 x.t=1) O.AGR(20000 R2 q=2 x=10000) O.AGR(20000 R2 q=2 x=20000) O.AGR(30000 R3 q=3 x=20000) O.AGR(20000 R2 q=2 x=30000) O.AGR(10000 R1 q=1 x=20000) B.AGR(t=2 x.t=1) B.AGCR(t=2 x.t=1)');
        Observer.Expect('item stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 H1:t=2');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 H1:t=2');
        Observer.Expect('item shown', 'line=0 item=NEW qty=0');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', 'L.Q(0 NEW q=7)');
        Observer.Expect('qty stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 H1:t=2');
        Observer.Expect('last read ok', 'true');
        Observer.Expect('last read log', '');
        Observer.Expect('last read stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 H1:t=2');
        Observer.Expect('last shown', 'line=0 item=NEW qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.INSR(15000 NEW q=7) O.AGR(20000 R2 q=2 x=10000)');
        Observer.Expect('close stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 H1:t=2');
        Observer.Verify();
    end;

    [Test]
    procedure C_NoAgcrFindR1_ListPlus_UT_Ins_Same()
    begin
        Initialize(3, true, 'ITEM');
        RunNoAgcrFindListPlus(1, 1, 2, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'L.AGCR(0  q=0 x=0)');
        Observer.Expect('new stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 H1:t=1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW x=) L.INSR(15000 NEW q=0) T.INS(15000 NEW q=0) L.V.end(15000 NEW) H.AGR(t=1 x.t=1) H.AGCR(t=1 x.t=1) L.AGR(15000 NEW q=0 x=0) L.AGR(20000 R2 q=2 x=15000) L.AGR(30000 R3 q=3 x=20000) L.AGR(15000 NEW q=0 x=30000) L.AGR(10000 R1 q=1 x=15000) L.AGR(15000 NEW q=0 x=10000) L.AGR(15000 NEW q=0 x=15000) L.AGCR(15000 NEW q=0 x=15000) O.FIND(=> true 10000) O.AGR(10000 R1 q=1 x=10000) O.AGR(15000 NEW q=0 x=10000) O.AGR(20000 R2 q=2 x=15000) O.AGR(30000 R3 q=3 x=20000) O.AGR(10000 R1 q=1 x=30000) B.AGR(t=1 x.t=1) B.AGCR(t=1 x.t=1)');
        Observer.Expect('item stored', 'rows H1/10000:R1:1 H1/15000:NEW:0 H1/20000:R2:2 H1/30000:R3:3 H1:t=1');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'rows H1/10000:R1:1 H1/15000:NEW:0 H1/20000:R2:2 H1/30000:R3:3 H1:t=1');
        Observer.Expect('item shown', 'line=15000 item=NEW qty=0');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', 'L.Q(15000 NEW q=7)');
        Observer.Expect('qty stored', 'rows H1/10000:R1:1 H1/15000:NEW:0 H1/20000:R2:2 H1/30000:R3:3 H1:t=1');
        Observer.Expect('last read ok', 'true');
        Observer.Expect('last read log', '');
        Observer.Expect('last read stored', 'rows H1/10000:R1:1 H1/15000:NEW:0 H1/20000:R2:2 H1/30000:R3:3 H1:t=1');
        Observer.Expect('last shown', 'line=15000 item=NEW qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.MODR(15000 NEW q=7) T.MOD(15000 NEW q=7)');
        Observer.Expect('close stored', 'rows H1/10000:R1:1 H1/15000:NEW:7 H1/20000:R2:2 H1/30000:R3:3 H1:t=1');
        Observer.Verify();
    end;

    [Test]
    procedure C_NoAgcrFindR1_ListPlus_UT_Ins_Chg()
    begin
        Initialize(3, true, 'ITEM HOST');
        RunNoAgcrFindListPlus(1, 1, 2, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'L.AGCR(0  q=0 x=0)');
        Observer.Expect('new stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 H1:t=1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW x=) L.INSR(15000 NEW q=0) T.INS(15000 NEW q=0) L.V.end(15000 NEW) H.AGR(t=2 x.t=1) H.AGCR(t=2 x.t=1) L.AGR(15000 NEW q=0 x=0) L.AGR(20000 R2 q=2 x=15000) L.AGR(30000 R3 q=3 x=20000) L.AGR(15000 NEW q=0 x=30000) L.AGR(10000 R1 q=1 x=15000) L.AGR(15000 NEW q=0 x=10000) L.AGR(15000 NEW q=0 x=15000) L.AGCR(15000 NEW q=0 x=15000) O.FIND(=> true 10000) O.AGR(10000 R1 q=1 x=10000) O.AGR(15000 NEW q=0 x=10000) O.AGR(20000 R2 q=2 x=15000) O.AGR(30000 R3 q=3 x=20000) O.AGR(10000 R1 q=1 x=30000) B.AGR(t=2 x.t=1) B.AGCR(t=2 x.t=1)');
        Observer.Expect('item stored', 'rows H1/10000:R1:1 H1/15000:NEW:0 H1/20000:R2:2 H1/30000:R3:3 H1:t=2');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'rows H1/10000:R1:1 H1/15000:NEW:0 H1/20000:R2:2 H1/30000:R3:3 H1:t=2');
        Observer.Expect('item shown', 'line=15000 item=NEW qty=0');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', 'L.Q(15000 NEW q=7)');
        Observer.Expect('qty stored', 'rows H1/10000:R1:1 H1/15000:NEW:0 H1/20000:R2:2 H1/30000:R3:3 H1:t=2');
        Observer.Expect('last read ok', 'true');
        Observer.Expect('last read log', '');
        Observer.Expect('last read stored', 'rows H1/10000:R1:1 H1/15000:NEW:0 H1/20000:R2:2 H1/30000:R3:3 H1:t=2');
        Observer.Expect('last shown', 'line=15000 item=NEW qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.MODR(15000 NEW q=7) T.MOD(15000 NEW q=7)');
        Observer.Expect('close stored', 'rows H1/10000:R1:1 H1/15000:NEW:7 H1/20000:R2:2 H1/30000:R3:3 H1:t=2');
        Observer.Verify();
    end;

    [Test]
    procedure C_NoAgcrFindR1_ListPlus_UT_Deny_Same()
    begin
        Initialize(3, true, 'ITEM DENY');
        RunNoAgcrFindListPlus(1, 1, 2, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'L.AGCR(0  q=0 x=0)');
        Observer.Expect('new stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 H1:t=1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW x=) L.INSR(15000 NEW q=0) L.V.end(15000 NEW) H.AGR(t=1 x.t=1) H.AGCR(t=1 x.t=1) L.AGR(20000 R2 q=2 x=0) L.AGR(30000 R3 q=3 x=20000) L.AGR(20000 R2 q=2 x=30000) L.AGR(10000 R1 q=1 x=20000) L.AGR(20000 R2 q=2 x=10000) L.AGR(20000 R2 q=2 x=20000) L.AGCR(20000 R2 q=2 x=15000) O.FIND(=> true 10000) O.AGR(10000 R1 q=1 x=10000) O.AGR(20000 R2 q=2 x=10000) O.AGR(30000 R3 q=3 x=20000) O.AGR(10000 R1 q=1 x=30000) B.AGR(t=1 x.t=1) B.AGCR(t=1 x.t=1)');
        Observer.Expect('item stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 H1:t=1');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 H1:t=1');
        Observer.Expect('item shown', 'line=20000 item=R2 qty=2');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', 'L.Q(20000 R2 q=7)');
        Observer.Expect('qty stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 H1:t=1');
        Observer.Expect('last read ok', 'true');
        Observer.Expect('last read log', '');
        Observer.Expect('last read stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 H1:t=1');
        Observer.Expect('last shown', 'line=20000 item=R2 qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.MODR(20000 R2 q=7) T.MOD(20000 R2 q=7)');
        Observer.Expect('close stored', 'rows H1/10000:R1:1 H1/20000:R2:7 H1/30000:R3:3 H1:t=1');
        Observer.Verify();
    end;

    [Test]
    procedure C_NoAgcrFindR1_ListPlus_UT_Deny_Chg()
    begin
        Initialize(3, true, 'ITEM HOST DENY');
        RunNoAgcrFindListPlus(1, 1, 2, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'L.AGCR(0  q=0 x=0)');
        Observer.Expect('new stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 H1:t=1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW x=) L.INSR(15000 NEW q=0) L.V.end(15000 NEW) H.AGR(t=2 x.t=1) H.AGCR(t=2 x.t=1) L.AGR(20000 R2 q=2 x=0) L.AGR(30000 R3 q=3 x=20000) L.AGR(20000 R2 q=2 x=30000) L.AGR(10000 R1 q=1 x=20000) L.AGR(20000 R2 q=2 x=10000) L.AGR(20000 R2 q=2 x=20000) L.AGCR(20000 R2 q=2 x=15000) O.FIND(=> true 10000) O.AGR(10000 R1 q=1 x=10000) O.AGR(20000 R2 q=2 x=10000) O.AGR(30000 R3 q=3 x=20000) O.AGR(10000 R1 q=1 x=30000) B.AGR(t=2 x.t=1) B.AGCR(t=2 x.t=1)');
        Observer.Expect('item stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 H1:t=2');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 H1:t=2');
        Observer.Expect('item shown', 'line=20000 item=R2 qty=2');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', 'L.Q(20000 R2 q=7)');
        Observer.Expect('qty stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 H1:t=2');
        Observer.Expect('last read ok', 'true');
        Observer.Expect('last read log', '');
        Observer.Expect('last read stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 H1:t=2');
        Observer.Expect('last shown', 'line=20000 item=R2 qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.MODR(20000 R2 q=7) T.MOD(20000 R2 q=7)');
        Observer.Expect('close stored', 'rows H1/10000:R1:1 H1/20000:R2:7 H1/30000:R3:3 H1:t=2');
        Observer.Verify();
    end;

    [Test]
    procedure C_NoAgcrFindR1_ListPlus_UF_Ins_Same()
    begin
        Initialize(3, false, 'ITEM');
        RunNoAgcrFindListPlus(1, 1, 2, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'L.AGCR(0  q=0 x=0)');
        Observer.Expect('new stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 H1:t=1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW x=) L.V.end(0 NEW) H.AGR(t=1 x.t=1) H.AGCR(t=1 x.t=1) O.FIND(=> true 10000) O.AGR(10000 R1 q=1 x=10000) O.AGR(20000 R2 q=2 x=10000) O.AGR(30000 R3 q=3 x=20000) O.AGR(10000 R1 q=1 x=30000) B.AGR(t=1 x.t=1) B.AGCR(t=1 x.t=1)');
        Observer.Expect('item stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 H1:t=1');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 H1:t=1');
        Observer.Expect('item shown', 'line=0 item=NEW qty=0');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', 'L.Q(0 NEW q=7)');
        Observer.Expect('qty stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 H1:t=1');
        Observer.Expect('last read ok', 'true');
        Observer.Expect('last read log', '');
        Observer.Expect('last read stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 H1:t=1');
        Observer.Expect('last shown', 'line=0 item=NEW qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.INSR(15000 NEW q=7) T.INS(15000 NEW q=7)');
        Observer.Expect('close stored', 'rows H1/10000:R1:1 H1/15000:NEW:7 H1/20000:R2:2 H1/30000:R3:3 H1:t=1');
        Observer.Verify();
    end;

    [Test]
    procedure C_NoAgcrFindR1_ListPlus_UF_Ins_Chg()
    begin
        Initialize(3, false, 'ITEM HOST');
        RunNoAgcrFindListPlus(1, 1, 2, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'L.AGCR(0  q=0 x=0)');
        Observer.Expect('new stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 H1:t=1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW x=) L.V.end(0 NEW) H.AGR(t=2 x.t=1) H.AGCR(t=2 x.t=1) O.FIND(=> true 10000) O.AGR(10000 R1 q=1 x=10000) O.AGR(20000 R2 q=2 x=10000) O.AGR(30000 R3 q=3 x=20000) O.AGR(10000 R1 q=1 x=30000) B.AGR(t=2 x.t=1) B.AGCR(t=2 x.t=1)');
        Observer.Expect('item stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 H1:t=2');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 H1:t=2');
        Observer.Expect('item shown', 'line=0 item=NEW qty=0');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', 'L.Q(0 NEW q=7)');
        Observer.Expect('qty stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 H1:t=2');
        Observer.Expect('last read ok', 'true');
        Observer.Expect('last read log', '');
        Observer.Expect('last read stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 H1:t=2');
        Observer.Expect('last shown', 'line=0 item=NEW qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.INSR(15000 NEW q=7) T.INS(15000 NEW q=7)');
        Observer.Expect('close stored', 'rows H1/10000:R1:1 H1/15000:NEW:7 H1/20000:R2:2 H1/30000:R3:3 H1:t=2');
        Observer.Verify();
    end;

    [Test]
    procedure C_NoAgcrFindR1_ListPlus_UF_Deny_Same()
    begin
        Initialize(3, false, 'ITEM DENY');
        RunNoAgcrFindListPlus(1, 1, 2, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'L.AGCR(0  q=0 x=0)');
        Observer.Expect('new stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 H1:t=1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW x=) L.V.end(0 NEW) H.AGR(t=1 x.t=1) H.AGCR(t=1 x.t=1) O.FIND(=> true 10000) O.AGR(10000 R1 q=1 x=10000) O.AGR(20000 R2 q=2 x=10000) O.AGR(30000 R3 q=3 x=20000) O.AGR(10000 R1 q=1 x=30000) B.AGR(t=1 x.t=1) B.AGCR(t=1 x.t=1)');
        Observer.Expect('item stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 H1:t=1');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 H1:t=1');
        Observer.Expect('item shown', 'line=0 item=NEW qty=0');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', 'L.Q(0 NEW q=7)');
        Observer.Expect('qty stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 H1:t=1');
        Observer.Expect('last read ok', 'true');
        Observer.Expect('last read log', '');
        Observer.Expect('last read stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 H1:t=1');
        Observer.Expect('last shown', 'line=0 item=NEW qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.INSR(15000 NEW q=7)');
        Observer.Expect('close stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 H1:t=1');
        Observer.Verify();
    end;

    [Test]
    procedure C_NoAgcrFindR1_ListPlus_UF_Deny_Chg()
    begin
        Initialize(3, false, 'ITEM HOST DENY');
        RunNoAgcrFindListPlus(1, 1, 2, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'L.AGCR(0  q=0 x=0)');
        Observer.Expect('new stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 H1:t=1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW x=) L.V.end(0 NEW) H.AGR(t=2 x.t=1) H.AGCR(t=2 x.t=1) O.FIND(=> true 10000) O.AGR(10000 R1 q=1 x=10000) O.AGR(20000 R2 q=2 x=10000) O.AGR(30000 R3 q=3 x=20000) O.AGR(10000 R1 q=1 x=30000) B.AGR(t=2 x.t=1) B.AGCR(t=2 x.t=1)');
        Observer.Expect('item stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 H1:t=2');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 H1:t=2');
        Observer.Expect('item shown', 'line=0 item=NEW qty=0');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', 'L.Q(0 NEW q=7)');
        Observer.Expect('qty stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 H1:t=2');
        Observer.Expect('last read ok', 'true');
        Observer.Expect('last read log', '');
        Observer.Expect('last read stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 H1:t=2');
        Observer.Expect('last shown', 'line=0 item=NEW qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.INSR(15000 NEW q=7)');
        Observer.Expect('close stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 H1:t=2');
        Observer.Verify();
    end;

    [Test]
    procedure C_NoAgcrFindR2_ListPlus_UT_Ins_Same()
    begin
        Initialize(3, true, 'ITEM');
        RunNoAgcrFindListPlus(1, 2, 2, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'L.AGCR(0  q=0 x=0)');
        Observer.Expect('new stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 H1:t=1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW x=) L.INSR(15000 NEW q=0) T.INS(15000 NEW q=0) L.V.end(15000 NEW) H.AGR(t=1 x.t=1) H.AGCR(t=1 x.t=1) L.AGR(15000 NEW q=0 x=0) L.AGR(20000 R2 q=2 x=15000) L.AGR(30000 R3 q=3 x=20000) L.AGR(15000 NEW q=0 x=30000) L.AGR(10000 R1 q=1 x=15000) L.AGR(15000 NEW q=0 x=10000) L.AGR(15000 NEW q=0 x=15000) L.AGCR(15000 NEW q=0 x=15000) O.AGR(20000 R2 q=2 x=10000) O.FIND(=> true 20000) O.AGR(20000 R2 q=2 x=20000) O.AGR(30000 R3 q=3 x=20000) O.AGR(20000 R2 q=2 x=30000) O.AGR(15000 NEW q=0 x=20000) O.AGR(10000 R1 q=1 x=15000) B.AGR(t=1 x.t=1) B.AGCR(t=1 x.t=1)');
        Observer.Expect('item stored', 'rows H1/10000:R1:1 H1/15000:NEW:0 H1/20000:R2:2 H1/30000:R3:3 H1:t=1');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'rows H1/10000:R1:1 H1/15000:NEW:0 H1/20000:R2:2 H1/30000:R3:3 H1:t=1');
        Observer.Expect('item shown', 'line=15000 item=NEW qty=0');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', 'L.Q(15000 NEW q=7)');
        Observer.Expect('qty stored', 'rows H1/10000:R1:1 H1/15000:NEW:0 H1/20000:R2:2 H1/30000:R3:3 H1:t=1');
        Observer.Expect('last read ok', 'true');
        Observer.Expect('last read log', '');
        Observer.Expect('last read stored', 'rows H1/10000:R1:1 H1/15000:NEW:0 H1/20000:R2:2 H1/30000:R3:3 H1:t=1');
        Observer.Expect('last shown', 'line=15000 item=NEW qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.MODR(15000 NEW q=7) T.MOD(15000 NEW q=7) O.AGR(20000 R2 q=2 x=10000)');
        Observer.Expect('close stored', 'rows H1/10000:R1:1 H1/15000:NEW:7 H1/20000:R2:2 H1/30000:R3:3 H1:t=1');
        Observer.Verify();
    end;

    [Test]
    procedure C_NoAgcrFindR2_ListPlus_UT_Ins_Chg()
    begin
        Initialize(3, true, 'ITEM HOST');
        RunNoAgcrFindListPlus(1, 2, 2, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'L.AGCR(0  q=0 x=0)');
        Observer.Expect('new stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 H1:t=1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW x=) L.INSR(15000 NEW q=0) T.INS(15000 NEW q=0) L.V.end(15000 NEW) H.AGR(t=2 x.t=1) H.AGCR(t=2 x.t=1) L.AGR(15000 NEW q=0 x=0) L.AGR(20000 R2 q=2 x=15000) L.AGR(30000 R3 q=3 x=20000) L.AGR(15000 NEW q=0 x=30000) L.AGR(10000 R1 q=1 x=15000) L.AGR(15000 NEW q=0 x=10000) L.AGR(15000 NEW q=0 x=15000) L.AGCR(15000 NEW q=0 x=15000) O.AGR(20000 R2 q=2 x=10000) O.FIND(=> true 20000) O.AGR(20000 R2 q=2 x=20000) O.AGR(30000 R3 q=3 x=20000) O.AGR(20000 R2 q=2 x=30000) O.AGR(15000 NEW q=0 x=20000) O.AGR(10000 R1 q=1 x=15000) B.AGR(t=2 x.t=1) B.AGCR(t=2 x.t=1)');
        Observer.Expect('item stored', 'rows H1/10000:R1:1 H1/15000:NEW:0 H1/20000:R2:2 H1/30000:R3:3 H1:t=2');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'rows H1/10000:R1:1 H1/15000:NEW:0 H1/20000:R2:2 H1/30000:R3:3 H1:t=2');
        Observer.Expect('item shown', 'line=15000 item=NEW qty=0');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', 'L.Q(15000 NEW q=7)');
        Observer.Expect('qty stored', 'rows H1/10000:R1:1 H1/15000:NEW:0 H1/20000:R2:2 H1/30000:R3:3 H1:t=2');
        Observer.Expect('last read ok', 'true');
        Observer.Expect('last read log', '');
        Observer.Expect('last read stored', 'rows H1/10000:R1:1 H1/15000:NEW:0 H1/20000:R2:2 H1/30000:R3:3 H1:t=2');
        Observer.Expect('last shown', 'line=15000 item=NEW qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.MODR(15000 NEW q=7) T.MOD(15000 NEW q=7) O.AGR(20000 R2 q=2 x=10000)');
        Observer.Expect('close stored', 'rows H1/10000:R1:1 H1/15000:NEW:7 H1/20000:R2:2 H1/30000:R3:3 H1:t=2');
        Observer.Verify();
    end;

    [Test]
    procedure C_NoAgcrFindR2_ListPlus_UT_Deny_Same()
    begin
        Initialize(3, true, 'ITEM DENY');
        RunNoAgcrFindListPlus(1, 2, 2, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'L.AGCR(0  q=0 x=0)');
        Observer.Expect('new stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 H1:t=1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW x=) L.INSR(15000 NEW q=0) L.V.end(15000 NEW) H.AGR(t=1 x.t=1) H.AGCR(t=1 x.t=1) L.AGR(20000 R2 q=2 x=0) L.AGR(30000 R3 q=3 x=20000) L.AGR(20000 R2 q=2 x=30000) L.AGR(10000 R1 q=1 x=20000) L.AGR(20000 R2 q=2 x=10000) L.AGR(20000 R2 q=2 x=20000) L.AGCR(20000 R2 q=2 x=15000) O.AGR(20000 R2 q=2 x=10000) O.FIND(=> true 20000) O.AGR(20000 R2 q=2 x=20000) O.AGR(30000 R3 q=3 x=20000) O.AGR(20000 R2 q=2 x=30000) O.AGR(10000 R1 q=1 x=20000) B.AGR(t=1 x.t=1) B.AGCR(t=1 x.t=1)');
        Observer.Expect('item stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 H1:t=1');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 H1:t=1');
        Observer.Expect('item shown', 'line=20000 item=R2 qty=2');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', 'L.Q(20000 R2 q=7)');
        Observer.Expect('qty stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 H1:t=1');
        Observer.Expect('last read ok', 'true');
        Observer.Expect('last read log', '');
        Observer.Expect('last read stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 H1:t=1');
        Observer.Expect('last shown', 'line=20000 item=R2 qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.MODR(20000 R2 q=7) T.MOD(20000 R2 q=7) O.AGR(20000 R2 q=7 x=10000)');
        Observer.Expect('close stored', 'rows H1/10000:R1:1 H1/20000:R2:7 H1/30000:R3:3 H1:t=1');
        Observer.Verify();
    end;

    [Test]
    procedure C_NoAgcrFindR2_ListPlus_UT_Deny_Chg()
    begin
        Initialize(3, true, 'ITEM HOST DENY');
        RunNoAgcrFindListPlus(1, 2, 2, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'L.AGCR(0  q=0 x=0)');
        Observer.Expect('new stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 H1:t=1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW x=) L.INSR(15000 NEW q=0) L.V.end(15000 NEW) H.AGR(t=2 x.t=1) H.AGCR(t=2 x.t=1) L.AGR(20000 R2 q=2 x=0) L.AGR(30000 R3 q=3 x=20000) L.AGR(20000 R2 q=2 x=30000) L.AGR(10000 R1 q=1 x=20000) L.AGR(20000 R2 q=2 x=10000) L.AGR(20000 R2 q=2 x=20000) L.AGCR(20000 R2 q=2 x=15000) O.AGR(20000 R2 q=2 x=10000) O.FIND(=> true 20000) O.AGR(20000 R2 q=2 x=20000) O.AGR(30000 R3 q=3 x=20000) O.AGR(20000 R2 q=2 x=30000) O.AGR(10000 R1 q=1 x=20000) B.AGR(t=2 x.t=1) B.AGCR(t=2 x.t=1)');
        Observer.Expect('item stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 H1:t=2');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 H1:t=2');
        Observer.Expect('item shown', 'line=20000 item=R2 qty=2');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', 'L.Q(20000 R2 q=7)');
        Observer.Expect('qty stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 H1:t=2');
        Observer.Expect('last read ok', 'true');
        Observer.Expect('last read log', '');
        Observer.Expect('last read stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 H1:t=2');
        Observer.Expect('last shown', 'line=20000 item=R2 qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.MODR(20000 R2 q=7) T.MOD(20000 R2 q=7) O.AGR(20000 R2 q=7 x=10000)');
        Observer.Expect('close stored', 'rows H1/10000:R1:1 H1/20000:R2:7 H1/30000:R3:3 H1:t=2');
        Observer.Verify();
    end;

    [Test]
    procedure C_NoAgcrFindR2_ListPlus_UF_Ins_Same()
    begin
        Initialize(3, false, 'ITEM');
        RunNoAgcrFindListPlus(1, 2, 2, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'L.AGCR(0  q=0 x=0)');
        Observer.Expect('new stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 H1:t=1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW x=) L.V.end(0 NEW) H.AGR(t=1 x.t=1) H.AGCR(t=1 x.t=1) O.AGR(20000 R2 q=2 x=10000) O.FIND(=> true 20000) O.AGR(20000 R2 q=2 x=20000) O.AGR(30000 R3 q=3 x=20000) O.AGR(20000 R2 q=2 x=30000) O.AGR(10000 R1 q=1 x=20000) B.AGR(t=1 x.t=1) B.AGCR(t=1 x.t=1)');
        Observer.Expect('item stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 H1:t=1');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 H1:t=1');
        Observer.Expect('item shown', 'line=0 item=NEW qty=0');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', 'L.Q(0 NEW q=7)');
        Observer.Expect('qty stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 H1:t=1');
        Observer.Expect('last read ok', 'true');
        Observer.Expect('last read log', '');
        Observer.Expect('last read stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 H1:t=1');
        Observer.Expect('last shown', 'line=0 item=NEW qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.INSR(15000 NEW q=7) T.INS(15000 NEW q=7) O.AGR(20000 R2 q=2 x=10000)');
        Observer.Expect('close stored', 'rows H1/10000:R1:1 H1/15000:NEW:7 H1/20000:R2:2 H1/30000:R3:3 H1:t=1');
        Observer.Verify();
    end;

    [Test]
    procedure C_NoAgcrFindR2_ListPlus_UF_Ins_Chg()
    begin
        Initialize(3, false, 'ITEM HOST');
        RunNoAgcrFindListPlus(1, 2, 2, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'L.AGCR(0  q=0 x=0)');
        Observer.Expect('new stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 H1:t=1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW x=) L.V.end(0 NEW) H.AGR(t=2 x.t=1) H.AGCR(t=2 x.t=1) O.AGR(20000 R2 q=2 x=10000) O.FIND(=> true 20000) O.AGR(20000 R2 q=2 x=20000) O.AGR(30000 R3 q=3 x=20000) O.AGR(20000 R2 q=2 x=30000) O.AGR(10000 R1 q=1 x=20000) B.AGR(t=2 x.t=1) B.AGCR(t=2 x.t=1)');
        Observer.Expect('item stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 H1:t=2');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 H1:t=2');
        Observer.Expect('item shown', 'line=0 item=NEW qty=0');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', 'L.Q(0 NEW q=7)');
        Observer.Expect('qty stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 H1:t=2');
        Observer.Expect('last read ok', 'true');
        Observer.Expect('last read log', '');
        Observer.Expect('last read stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 H1:t=2');
        Observer.Expect('last shown', 'line=0 item=NEW qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.INSR(15000 NEW q=7) T.INS(15000 NEW q=7) O.AGR(20000 R2 q=2 x=10000)');
        Observer.Expect('close stored', 'rows H1/10000:R1:1 H1/15000:NEW:7 H1/20000:R2:2 H1/30000:R3:3 H1:t=2');
        Observer.Verify();
    end;

    [Test]
    procedure C_NoAgcrFindR2_ListPlus_UF_Deny_Same()
    begin
        Initialize(3, false, 'ITEM DENY');
        RunNoAgcrFindListPlus(1, 2, 2, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'L.AGCR(0  q=0 x=0)');
        Observer.Expect('new stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 H1:t=1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW x=) L.V.end(0 NEW) H.AGR(t=1 x.t=1) H.AGCR(t=1 x.t=1) O.AGR(20000 R2 q=2 x=10000) O.FIND(=> true 20000) O.AGR(20000 R2 q=2 x=20000) O.AGR(30000 R3 q=3 x=20000) O.AGR(20000 R2 q=2 x=30000) O.AGR(10000 R1 q=1 x=20000) B.AGR(t=1 x.t=1) B.AGCR(t=1 x.t=1)');
        Observer.Expect('item stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 H1:t=1');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 H1:t=1');
        Observer.Expect('item shown', 'line=0 item=NEW qty=0');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', 'L.Q(0 NEW q=7)');
        Observer.Expect('qty stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 H1:t=1');
        Observer.Expect('last read ok', 'true');
        Observer.Expect('last read log', '');
        Observer.Expect('last read stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 H1:t=1');
        Observer.Expect('last shown', 'line=0 item=NEW qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.INSR(15000 NEW q=7) O.AGR(20000 R2 q=2 x=10000)');
        Observer.Expect('close stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 H1:t=1');
        Observer.Verify();
    end;

    [Test]
    procedure C_NoAgcrFindR2_ListPlus_UF_Deny_Chg()
    begin
        Initialize(3, false, 'ITEM HOST DENY');
        RunNoAgcrFindListPlus(1, 2, 2, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'L.AGCR(0  q=0 x=0)');
        Observer.Expect('new stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 H1:t=1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW x=) L.V.end(0 NEW) H.AGR(t=2 x.t=1) H.AGCR(t=2 x.t=1) O.AGR(20000 R2 q=2 x=10000) O.FIND(=> true 20000) O.AGR(20000 R2 q=2 x=20000) O.AGR(30000 R3 q=3 x=20000) O.AGR(20000 R2 q=2 x=30000) O.AGR(10000 R1 q=1 x=20000) B.AGR(t=2 x.t=1) B.AGCR(t=2 x.t=1)');
        Observer.Expect('item stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 H1:t=2');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 H1:t=2');
        Observer.Expect('item shown', 'line=0 item=NEW qty=0');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', 'L.Q(0 NEW q=7)');
        Observer.Expect('qty stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 H1:t=2');
        Observer.Expect('last read ok', 'true');
        Observer.Expect('last read log', '');
        Observer.Expect('last read stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 H1:t=2');
        Observer.Expect('last shown', 'line=0 item=NEW qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.INSR(15000 NEW q=7) O.AGR(20000 R2 q=2 x=10000)');
        Observer.Expect('close stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 H1:t=2');
        Observer.Verify();
    end;

    [Test]
    procedure C_NoAgcrNextR1_ListPlus_UT_Ins_Same()
    begin
        Initialize(3, true, 'ITEM');
        RunNoAgcrNextListPlus(1, 1, 2, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'L.AGCR(0  q=0 x=0)');
        Observer.Expect('new stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 H1:t=1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW x=) L.INSR(15000 NEW q=0) T.INS(15000 NEW q=0) L.V.end(15000 NEW) H.AGR(t=1 x.t=1) H.AGCR(t=1 x.t=1) L.AGR(15000 NEW q=0 x=0) L.AGR(20000 R2 q=2 x=15000) L.AGR(30000 R3 q=3 x=20000) L.AGR(15000 NEW q=0 x=30000) L.AGR(10000 R1 q=1 x=15000) L.AGR(15000 NEW q=0 x=10000) L.AGR(15000 NEW q=0 x=15000) L.AGCR(15000 NEW q=0 x=15000) O.AGR(10000 R1 q=1 x=10000) O.NEXT(1 1 15000) O.AGR(15000 NEW q=0 x=10000) O.NEXT(1 1 20000) O.AGR(20000 R2 q=2 x=15000) O.NEXT(1 1 30000) O.AGR(30000 R3 q=3 x=20000) O.NEXT(1 0 30000) O.AGR(10000 R1 q=1 x=30000) O.NEXT(-1 0 10000) B.AGR(t=1 x.t=1) B.AGCR(t=1 x.t=1)');
        Observer.Expect('item stored', 'rows H1/10000:R1:1 H1/15000:NEW:0 H1/20000:R2:2 H1/30000:R3:3 H1:t=1');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'rows H1/10000:R1:1 H1/15000:NEW:0 H1/20000:R2:2 H1/30000:R3:3 H1:t=1');
        Observer.Expect('item shown', 'line=15000 item=NEW qty=0');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', 'L.Q(15000 NEW q=7)');
        Observer.Expect('qty stored', 'rows H1/10000:R1:1 H1/15000:NEW:0 H1/20000:R2:2 H1/30000:R3:3 H1:t=1');
        Observer.Expect('last read ok', 'true');
        Observer.Expect('last read log', '');
        Observer.Expect('last read stored', 'rows H1/10000:R1:1 H1/15000:NEW:0 H1/20000:R2:2 H1/30000:R3:3 H1:t=1');
        Observer.Expect('last shown', 'line=15000 item=NEW qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.MODR(15000 NEW q=7) T.MOD(15000 NEW q=7)');
        Observer.Expect('close stored', 'rows H1/10000:R1:1 H1/15000:NEW:7 H1/20000:R2:2 H1/30000:R3:3 H1:t=1');
        Observer.Verify();
    end;

    [Test]
    procedure C_NoAgcrNextR1_ListPlus_UT_Ins_Chg()
    begin
        Initialize(3, true, 'ITEM HOST');
        RunNoAgcrNextListPlus(1, 1, 2, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'L.AGCR(0  q=0 x=0)');
        Observer.Expect('new stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 H1:t=1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW x=) L.INSR(15000 NEW q=0) T.INS(15000 NEW q=0) L.V.end(15000 NEW) H.AGR(t=2 x.t=1) H.AGCR(t=2 x.t=1) L.AGR(15000 NEW q=0 x=0) L.AGR(20000 R2 q=2 x=15000) L.AGR(30000 R3 q=3 x=20000) L.AGR(15000 NEW q=0 x=30000) L.AGR(10000 R1 q=1 x=15000) L.AGR(15000 NEW q=0 x=10000) L.AGR(15000 NEW q=0 x=15000) L.AGCR(15000 NEW q=0 x=15000) O.AGR(10000 R1 q=1 x=10000) O.NEXT(1 1 15000) O.AGR(15000 NEW q=0 x=10000) O.NEXT(1 1 20000) O.AGR(20000 R2 q=2 x=15000) O.NEXT(1 1 30000) O.AGR(30000 R3 q=3 x=20000) O.NEXT(1 0 30000) O.AGR(10000 R1 q=1 x=30000) O.NEXT(-1 0 10000) B.AGR(t=2 x.t=1) B.AGCR(t=2 x.t=1)');
        Observer.Expect('item stored', 'rows H1/10000:R1:1 H1/15000:NEW:0 H1/20000:R2:2 H1/30000:R3:3 H1:t=2');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'rows H1/10000:R1:1 H1/15000:NEW:0 H1/20000:R2:2 H1/30000:R3:3 H1:t=2');
        Observer.Expect('item shown', 'line=15000 item=NEW qty=0');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', 'L.Q(15000 NEW q=7)');
        Observer.Expect('qty stored', 'rows H1/10000:R1:1 H1/15000:NEW:0 H1/20000:R2:2 H1/30000:R3:3 H1:t=2');
        Observer.Expect('last read ok', 'true');
        Observer.Expect('last read log', '');
        Observer.Expect('last read stored', 'rows H1/10000:R1:1 H1/15000:NEW:0 H1/20000:R2:2 H1/30000:R3:3 H1:t=2');
        Observer.Expect('last shown', 'line=15000 item=NEW qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.MODR(15000 NEW q=7) T.MOD(15000 NEW q=7)');
        Observer.Expect('close stored', 'rows H1/10000:R1:1 H1/15000:NEW:7 H1/20000:R2:2 H1/30000:R3:3 H1:t=2');
        Observer.Verify();
    end;

    [Test]
    procedure C_NoAgcrNextR1_ListPlus_UT_Deny_Same()
    begin
        Initialize(3, true, 'ITEM DENY');
        RunNoAgcrNextListPlus(1, 1, 2, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'L.AGCR(0  q=0 x=0)');
        Observer.Expect('new stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 H1:t=1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW x=) L.INSR(15000 NEW q=0) L.V.end(15000 NEW) H.AGR(t=1 x.t=1) H.AGCR(t=1 x.t=1) L.AGR(20000 R2 q=2 x=0) L.AGR(30000 R3 q=3 x=20000) L.AGR(20000 R2 q=2 x=30000) L.AGR(10000 R1 q=1 x=20000) L.AGR(20000 R2 q=2 x=10000) L.AGR(20000 R2 q=2 x=20000) L.AGCR(20000 R2 q=2 x=15000) O.AGR(10000 R1 q=1 x=10000) O.NEXT(1 1 20000) O.AGR(20000 R2 q=2 x=10000) O.NEXT(1 1 30000) O.AGR(30000 R3 q=3 x=20000) O.NEXT(1 0 30000) O.AGR(10000 R1 q=1 x=30000) O.NEXT(-1 0 10000) B.AGR(t=1 x.t=1) B.AGCR(t=1 x.t=1)');
        Observer.Expect('item stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 H1:t=1');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 H1:t=1');
        Observer.Expect('item shown', 'line=20000 item=R2 qty=2');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', 'L.Q(20000 R2 q=7)');
        Observer.Expect('qty stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 H1:t=1');
        Observer.Expect('last read ok', 'true');
        Observer.Expect('last read log', '');
        Observer.Expect('last read stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 H1:t=1');
        Observer.Expect('last shown', 'line=20000 item=R2 qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.MODR(20000 R2 q=7) T.MOD(20000 R2 q=7)');
        Observer.Expect('close stored', 'rows H1/10000:R1:1 H1/20000:R2:7 H1/30000:R3:3 H1:t=1');
        Observer.Verify();
    end;

    [Test]
    procedure C_NoAgcrNextR1_ListPlus_UT_Deny_Chg()
    begin
        Initialize(3, true, 'ITEM HOST DENY');
        RunNoAgcrNextListPlus(1, 1, 2, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'L.AGCR(0  q=0 x=0)');
        Observer.Expect('new stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 H1:t=1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW x=) L.INSR(15000 NEW q=0) L.V.end(15000 NEW) H.AGR(t=2 x.t=1) H.AGCR(t=2 x.t=1) L.AGR(20000 R2 q=2 x=0) L.AGR(30000 R3 q=3 x=20000) L.AGR(20000 R2 q=2 x=30000) L.AGR(10000 R1 q=1 x=20000) L.AGR(20000 R2 q=2 x=10000) L.AGR(20000 R2 q=2 x=20000) L.AGCR(20000 R2 q=2 x=15000) O.AGR(10000 R1 q=1 x=10000) O.NEXT(1 1 20000) O.AGR(20000 R2 q=2 x=10000) O.NEXT(1 1 30000) O.AGR(30000 R3 q=3 x=20000) O.NEXT(1 0 30000) O.AGR(10000 R1 q=1 x=30000) O.NEXT(-1 0 10000) B.AGR(t=2 x.t=1) B.AGCR(t=2 x.t=1)');
        Observer.Expect('item stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 H1:t=2');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 H1:t=2');
        Observer.Expect('item shown', 'line=20000 item=R2 qty=2');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', 'L.Q(20000 R2 q=7)');
        Observer.Expect('qty stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 H1:t=2');
        Observer.Expect('last read ok', 'true');
        Observer.Expect('last read log', '');
        Observer.Expect('last read stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 H1:t=2');
        Observer.Expect('last shown', 'line=20000 item=R2 qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.MODR(20000 R2 q=7) T.MOD(20000 R2 q=7)');
        Observer.Expect('close stored', 'rows H1/10000:R1:1 H1/20000:R2:7 H1/30000:R3:3 H1:t=2');
        Observer.Verify();
    end;

    [Test]
    procedure C_NoAgcrNextR1_ListPlus_UF_Ins_Same()
    begin
        Initialize(3, false, 'ITEM');
        RunNoAgcrNextListPlus(1, 1, 2, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'L.AGCR(0  q=0 x=0)');
        Observer.Expect('new stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 H1:t=1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW x=) L.V.end(0 NEW) H.AGR(t=1 x.t=1) H.AGCR(t=1 x.t=1) O.AGR(10000 R1 q=1 x=10000) O.NEXT(1 1 20000) O.AGR(20000 R2 q=2 x=10000) O.NEXT(1 1 30000) O.AGR(30000 R3 q=3 x=20000) O.NEXT(1 0 30000) O.AGR(10000 R1 q=1 x=30000) O.NEXT(-1 0 10000) B.AGR(t=1 x.t=1) B.AGCR(t=1 x.t=1)');
        Observer.Expect('item stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 H1:t=1');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 H1:t=1');
        Observer.Expect('item shown', 'line=0 item=NEW qty=0');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', 'L.Q(0 NEW q=7)');
        Observer.Expect('qty stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 H1:t=1');
        Observer.Expect('last read ok', 'true');
        Observer.Expect('last read log', '');
        Observer.Expect('last read stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 H1:t=1');
        Observer.Expect('last shown', 'line=0 item=NEW qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.INSR(15000 NEW q=7) T.INS(15000 NEW q=7)');
        Observer.Expect('close stored', 'rows H1/10000:R1:1 H1/15000:NEW:7 H1/20000:R2:2 H1/30000:R3:3 H1:t=1');
        Observer.Verify();
    end;

    [Test]
    procedure C_NoAgcrNextR1_ListPlus_UF_Ins_Chg()
    begin
        Initialize(3, false, 'ITEM HOST');
        RunNoAgcrNextListPlus(1, 1, 2, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'L.AGCR(0  q=0 x=0)');
        Observer.Expect('new stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 H1:t=1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW x=) L.V.end(0 NEW) H.AGR(t=2 x.t=1) H.AGCR(t=2 x.t=1) O.AGR(10000 R1 q=1 x=10000) O.NEXT(1 1 20000) O.AGR(20000 R2 q=2 x=10000) O.NEXT(1 1 30000) O.AGR(30000 R3 q=3 x=20000) O.NEXT(1 0 30000) O.AGR(10000 R1 q=1 x=30000) O.NEXT(-1 0 10000) B.AGR(t=2 x.t=1) B.AGCR(t=2 x.t=1)');
        Observer.Expect('item stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 H1:t=2');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 H1:t=2');
        Observer.Expect('item shown', 'line=0 item=NEW qty=0');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', 'L.Q(0 NEW q=7)');
        Observer.Expect('qty stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 H1:t=2');
        Observer.Expect('last read ok', 'true');
        Observer.Expect('last read log', '');
        Observer.Expect('last read stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 H1:t=2');
        Observer.Expect('last shown', 'line=0 item=NEW qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.INSR(15000 NEW q=7) T.INS(15000 NEW q=7)');
        Observer.Expect('close stored', 'rows H1/10000:R1:1 H1/15000:NEW:7 H1/20000:R2:2 H1/30000:R3:3 H1:t=2');
        Observer.Verify();
    end;

    [Test]
    procedure C_NoAgcrNextR1_ListPlus_UF_Deny_Same()
    begin
        Initialize(3, false, 'ITEM DENY');
        RunNoAgcrNextListPlus(1, 1, 2, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'L.AGCR(0  q=0 x=0)');
        Observer.Expect('new stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 H1:t=1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW x=) L.V.end(0 NEW) H.AGR(t=1 x.t=1) H.AGCR(t=1 x.t=1) O.AGR(10000 R1 q=1 x=10000) O.NEXT(1 1 20000) O.AGR(20000 R2 q=2 x=10000) O.NEXT(1 1 30000) O.AGR(30000 R3 q=3 x=20000) O.NEXT(1 0 30000) O.AGR(10000 R1 q=1 x=30000) O.NEXT(-1 0 10000) B.AGR(t=1 x.t=1) B.AGCR(t=1 x.t=1)');
        Observer.Expect('item stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 H1:t=1');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 H1:t=1');
        Observer.Expect('item shown', 'line=0 item=NEW qty=0');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', 'L.Q(0 NEW q=7)');
        Observer.Expect('qty stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 H1:t=1');
        Observer.Expect('last read ok', 'true');
        Observer.Expect('last read log', '');
        Observer.Expect('last read stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 H1:t=1');
        Observer.Expect('last shown', 'line=0 item=NEW qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.INSR(15000 NEW q=7)');
        Observer.Expect('close stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 H1:t=1');
        Observer.Verify();
    end;

    [Test]
    procedure C_NoAgcrNextR1_ListPlus_UF_Deny_Chg()
    begin
        Initialize(3, false, 'ITEM HOST DENY');
        RunNoAgcrNextListPlus(1, 1, 2, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'L.AGCR(0  q=0 x=0)');
        Observer.Expect('new stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 H1:t=1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW x=) L.V.end(0 NEW) H.AGR(t=2 x.t=1) H.AGCR(t=2 x.t=1) O.AGR(10000 R1 q=1 x=10000) O.NEXT(1 1 20000) O.AGR(20000 R2 q=2 x=10000) O.NEXT(1 1 30000) O.AGR(30000 R3 q=3 x=20000) O.NEXT(1 0 30000) O.AGR(10000 R1 q=1 x=30000) O.NEXT(-1 0 10000) B.AGR(t=2 x.t=1) B.AGCR(t=2 x.t=1)');
        Observer.Expect('item stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 H1:t=2');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 H1:t=2');
        Observer.Expect('item shown', 'line=0 item=NEW qty=0');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', 'L.Q(0 NEW q=7)');
        Observer.Expect('qty stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 H1:t=2');
        Observer.Expect('last read ok', 'true');
        Observer.Expect('last read log', '');
        Observer.Expect('last read stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 H1:t=2');
        Observer.Expect('last shown', 'line=0 item=NEW qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.INSR(15000 NEW q=7)');
        Observer.Expect('close stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 H1:t=2');
        Observer.Verify();
    end;

    [Test]
    procedure C_NoAgcrNextR2_ListPlus_UT_Ins_Same()
    begin
        Initialize(3, true, 'ITEM');
        RunNoAgcrNextListPlus(1, 2, 2, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'L.AGCR(0  q=0 x=0)');
        Observer.Expect('new stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 H1:t=1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW x=) L.INSR(15000 NEW q=0) T.INS(15000 NEW q=0) L.V.end(15000 NEW) H.AGR(t=1 x.t=1) H.AGCR(t=1 x.t=1) L.AGR(15000 NEW q=0 x=0) L.AGR(20000 R2 q=2 x=15000) L.AGR(30000 R3 q=3 x=20000) L.AGR(15000 NEW q=0 x=30000) L.AGR(10000 R1 q=1 x=15000) L.AGR(15000 NEW q=0 x=10000) L.AGR(15000 NEW q=0 x=15000) L.AGCR(15000 NEW q=0 x=15000) O.AGR(20000 R2 q=2 x=10000) O.AGR(20000 R2 q=2 x=20000) O.NEXT(1 1 30000) O.AGR(30000 R3 q=3 x=20000) O.NEXT(1 0 30000) O.AGR(20000 R2 q=2 x=30000) O.NEXT(-1 -1 15000) O.AGR(15000 NEW q=0 x=20000) O.NEXT(-1 -1 10000) O.AGR(10000 R1 q=1 x=15000) O.NEXT(-1 0 10000) B.AGR(t=1 x.t=1) B.AGCR(t=1 x.t=1)');
        Observer.Expect('item stored', 'rows H1/10000:R1:1 H1/15000:NEW:0 H1/20000:R2:2 H1/30000:R3:3 H1:t=1');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'rows H1/10000:R1:1 H1/15000:NEW:0 H1/20000:R2:2 H1/30000:R3:3 H1:t=1');
        Observer.Expect('item shown', 'line=15000 item=NEW qty=0');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', 'L.Q(15000 NEW q=7)');
        Observer.Expect('qty stored', 'rows H1/10000:R1:1 H1/15000:NEW:0 H1/20000:R2:2 H1/30000:R3:3 H1:t=1');
        Observer.Expect('last read ok', 'true');
        Observer.Expect('last read log', '');
        Observer.Expect('last read stored', 'rows H1/10000:R1:1 H1/15000:NEW:0 H1/20000:R2:2 H1/30000:R3:3 H1:t=1');
        Observer.Expect('last shown', 'line=15000 item=NEW qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.MODR(15000 NEW q=7) T.MOD(15000 NEW q=7) O.AGR(20000 R2 q=2 x=10000)');
        Observer.Expect('close stored', 'rows H1/10000:R1:1 H1/15000:NEW:7 H1/20000:R2:2 H1/30000:R3:3 H1:t=1');
        Observer.Verify();
    end;

    [Test]
    procedure C_NoAgcrNextR2_ListPlus_UT_Ins_Chg()
    begin
        Initialize(3, true, 'ITEM HOST');
        RunNoAgcrNextListPlus(1, 2, 2, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'L.AGCR(0  q=0 x=0)');
        Observer.Expect('new stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 H1:t=1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW x=) L.INSR(15000 NEW q=0) T.INS(15000 NEW q=0) L.V.end(15000 NEW) H.AGR(t=2 x.t=1) H.AGCR(t=2 x.t=1) L.AGR(15000 NEW q=0 x=0) L.AGR(20000 R2 q=2 x=15000) L.AGR(30000 R3 q=3 x=20000) L.AGR(15000 NEW q=0 x=30000) L.AGR(10000 R1 q=1 x=15000) L.AGR(15000 NEW q=0 x=10000) L.AGR(15000 NEW q=0 x=15000) L.AGCR(15000 NEW q=0 x=15000) O.AGR(20000 R2 q=2 x=10000) O.AGR(20000 R2 q=2 x=20000) O.NEXT(1 1 30000) O.AGR(30000 R3 q=3 x=20000) O.NEXT(1 0 30000) O.AGR(20000 R2 q=2 x=30000) O.NEXT(-1 -1 15000) O.AGR(15000 NEW q=0 x=20000) O.NEXT(-1 -1 10000) O.AGR(10000 R1 q=1 x=15000) O.NEXT(-1 0 10000) B.AGR(t=2 x.t=1) B.AGCR(t=2 x.t=1)');
        Observer.Expect('item stored', 'rows H1/10000:R1:1 H1/15000:NEW:0 H1/20000:R2:2 H1/30000:R3:3 H1:t=2');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'rows H1/10000:R1:1 H1/15000:NEW:0 H1/20000:R2:2 H1/30000:R3:3 H1:t=2');
        Observer.Expect('item shown', 'line=15000 item=NEW qty=0');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', 'L.Q(15000 NEW q=7)');
        Observer.Expect('qty stored', 'rows H1/10000:R1:1 H1/15000:NEW:0 H1/20000:R2:2 H1/30000:R3:3 H1:t=2');
        Observer.Expect('last read ok', 'true');
        Observer.Expect('last read log', '');
        Observer.Expect('last read stored', 'rows H1/10000:R1:1 H1/15000:NEW:0 H1/20000:R2:2 H1/30000:R3:3 H1:t=2');
        Observer.Expect('last shown', 'line=15000 item=NEW qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.MODR(15000 NEW q=7) T.MOD(15000 NEW q=7) O.AGR(20000 R2 q=2 x=10000)');
        Observer.Expect('close stored', 'rows H1/10000:R1:1 H1/15000:NEW:7 H1/20000:R2:2 H1/30000:R3:3 H1:t=2');
        Observer.Verify();
    end;

    [Test]
    procedure C_NoAgcrNextR2_ListPlus_UT_Deny_Same()
    begin
        Initialize(3, true, 'ITEM DENY');
        RunNoAgcrNextListPlus(1, 2, 2, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'L.AGCR(0  q=0 x=0)');
        Observer.Expect('new stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 H1:t=1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW x=) L.INSR(15000 NEW q=0) L.V.end(15000 NEW) H.AGR(t=1 x.t=1) H.AGCR(t=1 x.t=1) L.AGR(20000 R2 q=2 x=0) L.AGR(30000 R3 q=3 x=20000) L.AGR(20000 R2 q=2 x=30000) L.AGR(10000 R1 q=1 x=20000) L.AGR(20000 R2 q=2 x=10000) L.AGR(20000 R2 q=2 x=20000) L.AGCR(20000 R2 q=2 x=15000) O.AGR(20000 R2 q=2 x=10000) O.AGR(20000 R2 q=2 x=20000) O.NEXT(1 1 30000) O.AGR(30000 R3 q=3 x=20000) O.NEXT(1 0 30000) O.AGR(20000 R2 q=2 x=30000) O.NEXT(-1 -1 10000) O.AGR(10000 R1 q=1 x=20000) O.NEXT(-1 0 10000) B.AGR(t=1 x.t=1) B.AGCR(t=1 x.t=1)');
        Observer.Expect('item stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 H1:t=1');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 H1:t=1');
        Observer.Expect('item shown', 'line=20000 item=R2 qty=2');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', 'L.Q(20000 R2 q=7)');
        Observer.Expect('qty stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 H1:t=1');
        Observer.Expect('last read ok', 'true');
        Observer.Expect('last read log', '');
        Observer.Expect('last read stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 H1:t=1');
        Observer.Expect('last shown', 'line=20000 item=R2 qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.MODR(20000 R2 q=7) T.MOD(20000 R2 q=7) O.AGR(20000 R2 q=7 x=10000)');
        Observer.Expect('close stored', 'rows H1/10000:R1:1 H1/20000:R2:7 H1/30000:R3:3 H1:t=1');
        Observer.Verify();
    end;

    [Test]
    procedure C_NoAgcrNextR2_ListPlus_UT_Deny_Chg()
    begin
        Initialize(3, true, 'ITEM HOST DENY');
        RunNoAgcrNextListPlus(1, 2, 2, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'L.AGCR(0  q=0 x=0)');
        Observer.Expect('new stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 H1:t=1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW x=) L.INSR(15000 NEW q=0) L.V.end(15000 NEW) H.AGR(t=2 x.t=1) H.AGCR(t=2 x.t=1) L.AGR(20000 R2 q=2 x=0) L.AGR(30000 R3 q=3 x=20000) L.AGR(20000 R2 q=2 x=30000) L.AGR(10000 R1 q=1 x=20000) L.AGR(20000 R2 q=2 x=10000) L.AGR(20000 R2 q=2 x=20000) L.AGCR(20000 R2 q=2 x=15000) O.AGR(20000 R2 q=2 x=10000) O.AGR(20000 R2 q=2 x=20000) O.NEXT(1 1 30000) O.AGR(30000 R3 q=3 x=20000) O.NEXT(1 0 30000) O.AGR(20000 R2 q=2 x=30000) O.NEXT(-1 -1 10000) O.AGR(10000 R1 q=1 x=20000) O.NEXT(-1 0 10000) B.AGR(t=2 x.t=1) B.AGCR(t=2 x.t=1)');
        Observer.Expect('item stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 H1:t=2');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 H1:t=2');
        Observer.Expect('item shown', 'line=20000 item=R2 qty=2');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', 'L.Q(20000 R2 q=7)');
        Observer.Expect('qty stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 H1:t=2');
        Observer.Expect('last read ok', 'true');
        Observer.Expect('last read log', '');
        Observer.Expect('last read stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 H1:t=2');
        Observer.Expect('last shown', 'line=20000 item=R2 qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.MODR(20000 R2 q=7) T.MOD(20000 R2 q=7) O.AGR(20000 R2 q=7 x=10000)');
        Observer.Expect('close stored', 'rows H1/10000:R1:1 H1/20000:R2:7 H1/30000:R3:3 H1:t=2');
        Observer.Verify();
    end;

    [Test]
    procedure C_NoAgcrNextR2_ListPlus_UF_Ins_Same()
    begin
        Initialize(3, false, 'ITEM');
        RunNoAgcrNextListPlus(1, 2, 2, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'L.AGCR(0  q=0 x=0)');
        Observer.Expect('new stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 H1:t=1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW x=) L.V.end(0 NEW) H.AGR(t=1 x.t=1) H.AGCR(t=1 x.t=1) O.AGR(20000 R2 q=2 x=10000) O.AGR(20000 R2 q=2 x=20000) O.NEXT(1 1 30000) O.AGR(30000 R3 q=3 x=20000) O.NEXT(1 0 30000) O.AGR(20000 R2 q=2 x=30000) O.NEXT(-1 -1 10000) O.AGR(10000 R1 q=1 x=20000) O.NEXT(-1 0 10000) B.AGR(t=1 x.t=1) B.AGCR(t=1 x.t=1)');
        Observer.Expect('item stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 H1:t=1');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 H1:t=1');
        Observer.Expect('item shown', 'line=0 item=NEW qty=0');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', 'L.Q(0 NEW q=7)');
        Observer.Expect('qty stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 H1:t=1');
        Observer.Expect('last read ok', 'true');
        Observer.Expect('last read log', '');
        Observer.Expect('last read stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 H1:t=1');
        Observer.Expect('last shown', 'line=0 item=NEW qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.INSR(15000 NEW q=7) T.INS(15000 NEW q=7) O.AGR(20000 R2 q=2 x=10000)');
        Observer.Expect('close stored', 'rows H1/10000:R1:1 H1/15000:NEW:7 H1/20000:R2:2 H1/30000:R3:3 H1:t=1');
        Observer.Verify();
    end;

    [Test]
    procedure C_NoAgcrNextR2_ListPlus_UF_Ins_Chg()
    begin
        Initialize(3, false, 'ITEM HOST');
        RunNoAgcrNextListPlus(1, 2, 2, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'L.AGCR(0  q=0 x=0)');
        Observer.Expect('new stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 H1:t=1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW x=) L.V.end(0 NEW) H.AGR(t=2 x.t=1) H.AGCR(t=2 x.t=1) O.AGR(20000 R2 q=2 x=10000) O.AGR(20000 R2 q=2 x=20000) O.NEXT(1 1 30000) O.AGR(30000 R3 q=3 x=20000) O.NEXT(1 0 30000) O.AGR(20000 R2 q=2 x=30000) O.NEXT(-1 -1 10000) O.AGR(10000 R1 q=1 x=20000) O.NEXT(-1 0 10000) B.AGR(t=2 x.t=1) B.AGCR(t=2 x.t=1)');
        Observer.Expect('item stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 H1:t=2');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 H1:t=2');
        Observer.Expect('item shown', 'line=0 item=NEW qty=0');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', 'L.Q(0 NEW q=7)');
        Observer.Expect('qty stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 H1:t=2');
        Observer.Expect('last read ok', 'true');
        Observer.Expect('last read log', '');
        Observer.Expect('last read stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 H1:t=2');
        Observer.Expect('last shown', 'line=0 item=NEW qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.INSR(15000 NEW q=7) T.INS(15000 NEW q=7) O.AGR(20000 R2 q=2 x=10000)');
        Observer.Expect('close stored', 'rows H1/10000:R1:1 H1/15000:NEW:7 H1/20000:R2:2 H1/30000:R3:3 H1:t=2');
        Observer.Verify();
    end;

    [Test]
    procedure C_NoAgcrNextR2_ListPlus_UF_Deny_Same()
    begin
        Initialize(3, false, 'ITEM DENY');
        RunNoAgcrNextListPlus(1, 2, 2, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'L.AGCR(0  q=0 x=0)');
        Observer.Expect('new stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 H1:t=1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW x=) L.V.end(0 NEW) H.AGR(t=1 x.t=1) H.AGCR(t=1 x.t=1) O.AGR(20000 R2 q=2 x=10000) O.AGR(20000 R2 q=2 x=20000) O.NEXT(1 1 30000) O.AGR(30000 R3 q=3 x=20000) O.NEXT(1 0 30000) O.AGR(20000 R2 q=2 x=30000) O.NEXT(-1 -1 10000) O.AGR(10000 R1 q=1 x=20000) O.NEXT(-1 0 10000) B.AGR(t=1 x.t=1) B.AGCR(t=1 x.t=1)');
        Observer.Expect('item stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 H1:t=1');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 H1:t=1');
        Observer.Expect('item shown', 'line=0 item=NEW qty=0');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', 'L.Q(0 NEW q=7)');
        Observer.Expect('qty stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 H1:t=1');
        Observer.Expect('last read ok', 'true');
        Observer.Expect('last read log', '');
        Observer.Expect('last read stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 H1:t=1');
        Observer.Expect('last shown', 'line=0 item=NEW qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.INSR(15000 NEW q=7) O.AGR(20000 R2 q=2 x=10000)');
        Observer.Expect('close stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 H1:t=1');
        Observer.Verify();
    end;

    [Test]
    procedure C_NoAgcrNextR2_ListPlus_UF_Deny_Chg()
    begin
        Initialize(3, false, 'ITEM HOST DENY');
        RunNoAgcrNextListPlus(1, 2, 2, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'L.AGCR(0  q=0 x=0)');
        Observer.Expect('new stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 H1:t=1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW x=) L.V.end(0 NEW) H.AGR(t=2 x.t=1) H.AGCR(t=2 x.t=1) O.AGR(20000 R2 q=2 x=10000) O.AGR(20000 R2 q=2 x=20000) O.NEXT(1 1 30000) O.AGR(30000 R3 q=3 x=20000) O.NEXT(1 0 30000) O.AGR(20000 R2 q=2 x=30000) O.NEXT(-1 -1 10000) O.AGR(10000 R1 q=1 x=20000) O.NEXT(-1 0 10000) B.AGR(t=2 x.t=1) B.AGCR(t=2 x.t=1)');
        Observer.Expect('item stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 H1:t=2');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 H1:t=2');
        Observer.Expect('item shown', 'line=0 item=NEW qty=0');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', 'L.Q(0 NEW q=7)');
        Observer.Expect('qty stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 H1:t=2');
        Observer.Expect('last read ok', 'true');
        Observer.Expect('last read log', '');
        Observer.Expect('last read stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 H1:t=2');
        Observer.Expect('last shown', 'line=0 item=NEW qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.INSR(15000 NEW q=7) O.AGR(20000 R2 q=2 x=10000)');
        Observer.Expect('close stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 H1:t=2');
        Observer.Verify();
    end;
}
