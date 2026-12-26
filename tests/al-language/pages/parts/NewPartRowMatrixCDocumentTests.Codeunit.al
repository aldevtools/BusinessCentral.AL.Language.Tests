// Scope: in-scope. Fixtures used: Probe Observer (codeunit 69160); own fixtures in NewPartRowMatrixObjects.al and NewPartRowReview2Objects.al.
// BC Documentation: https://learn.microsoft.com/dynamics365/business-central/dev-itpro/developer/methods-auto/page/page-update-method
// UpdatePropagation = Both, a second list part and a FactBox, New() on row 1 of 3. Cells: C_<second part: Agcr or NoAgcr:
// OnAfterGetCurrRecord; Find, Next: own OnFindRecord, OnNextRecord>R<row the second part stands on>_<host type>_<UT, UF>_<Ins, Deny>_<Same, Chg>.
// NoAgcrR1 and R2 Card _Ins_Same are H3_NoAGCRBoth_* in NewPartRowOtherTriggerTests.Codeunit.al.
// Probe: measured on a local Business Central 28.5.
// BC versions: 27, 28, 29

codeunit 57010 "NPX R3 C Document Tests"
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
    local procedure TryNewAgcrDocument(var Host: TestPage "NPX R3 C AgcrDocument")
    begin
        Host.Lines.New();
    end;

    [TryFunction]
    local procedure TryItemAgcrDocument(var Host: TestPage "NPX R3 C AgcrDocument")
    begin
        Host.Lines.ItemF.SetValue('NEW');
    end;

    [TryFunction]
    local procedure TryQtyAgcrDocument(var Host: TestPage "NPX R3 C AgcrDocument")
    begin
        Host.Lines.QtyF.SetValue(7);
    end;

    [TryFunction]
    local procedure TryShownAgcrDocument(var Host: TestPage "NPX R3 C AgcrDocument"; var Shown: Text)
    begin
        Shown := 'line=' + Host.Lines.LineNoF.Value() + ' item=' + Host.Lines.ItemF.Value() + ' qty=' + Host.Lines.QtyF.Value();
    end;

    [TryFunction]
    local procedure TryCloseAgcrDocument(var Host: TestPage "NPX R3 C AgcrDocument")
    begin
        Host.Close();
    end;

    local procedure RunAgcrDocument(Stand: Integer; OtherRow: Integer; Typed: Integer; Arm: Boolean; NewHost: Boolean)
    var
        Host: TestPage "NPX R3 C AgcrDocument";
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
        ObserveStep('new', TryNewAgcrDocument(Host));
        if Typed > 0 then begin
            ObserveStep('item', TryItemAgcrDocument(Host));
            ObserveStep('item read', TryShownAgcrDocument(Host, Shown));
            Observer.Observe('item shown', Shown);
        end;
        if Typed > 1 then begin
            ObserveStep('qty', TryQtyAgcrDocument(Host));
            Shown := '';
            ObserveStep('last read', TryShownAgcrDocument(Host, Shown));
            Observer.Observe('last shown', Shown);
        end;
        ObserveStep('close', TryCloseAgcrDocument(Host));
    end;

    [TryFunction]
    local procedure TryNewNoAgcrDocument(var Host: TestPage "NPX R3 C NoAgcrDocument")
    begin
        Host.Lines.New();
    end;

    [TryFunction]
    local procedure TryItemNoAgcrDocument(var Host: TestPage "NPX R3 C NoAgcrDocument")
    begin
        Host.Lines.ItemF.SetValue('NEW');
    end;

    [TryFunction]
    local procedure TryQtyNoAgcrDocument(var Host: TestPage "NPX R3 C NoAgcrDocument")
    begin
        Host.Lines.QtyF.SetValue(7);
    end;

    [TryFunction]
    local procedure TryShownNoAgcrDocument(var Host: TestPage "NPX R3 C NoAgcrDocument"; var Shown: Text)
    begin
        Shown := 'line=' + Host.Lines.LineNoF.Value() + ' item=' + Host.Lines.ItemF.Value() + ' qty=' + Host.Lines.QtyF.Value();
    end;

    [TryFunction]
    local procedure TryCloseNoAgcrDocument(var Host: TestPage "NPX R3 C NoAgcrDocument")
    begin
        Host.Close();
    end;

    local procedure RunNoAgcrDocument(Stand: Integer; OtherRow: Integer; Typed: Integer; Arm: Boolean; NewHost: Boolean)
    var
        Host: TestPage "NPX R3 C NoAgcrDocument";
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
        ObserveStep('new', TryNewNoAgcrDocument(Host));
        if Typed > 0 then begin
            ObserveStep('item', TryItemNoAgcrDocument(Host));
            ObserveStep('item read', TryShownNoAgcrDocument(Host, Shown));
            Observer.Observe('item shown', Shown);
        end;
        if Typed > 1 then begin
            ObserveStep('qty', TryQtyNoAgcrDocument(Host));
            Shown := '';
            ObserveStep('last read', TryShownNoAgcrDocument(Host, Shown));
            Observer.Observe('last shown', Shown);
        end;
        ObserveStep('close', TryCloseNoAgcrDocument(Host));
    end;

    [TryFunction]
    local procedure TryNewNoAgcrFindDocument(var Host: TestPage "NPX R3 C NoAgcrFindDocument")
    begin
        Host.Lines.New();
    end;

    [TryFunction]
    local procedure TryItemNoAgcrFindDocument(var Host: TestPage "NPX R3 C NoAgcrFindDocument")
    begin
        Host.Lines.ItemF.SetValue('NEW');
    end;

    [TryFunction]
    local procedure TryQtyNoAgcrFindDocument(var Host: TestPage "NPX R3 C NoAgcrFindDocument")
    begin
        Host.Lines.QtyF.SetValue(7);
    end;

    [TryFunction]
    local procedure TryShownNoAgcrFindDocument(var Host: TestPage "NPX R3 C NoAgcrFindDocument"; var Shown: Text)
    begin
        Shown := 'line=' + Host.Lines.LineNoF.Value() + ' item=' + Host.Lines.ItemF.Value() + ' qty=' + Host.Lines.QtyF.Value();
    end;

    [TryFunction]
    local procedure TryCloseNoAgcrFindDocument(var Host: TestPage "NPX R3 C NoAgcrFindDocument")
    begin
        Host.Close();
    end;

    local procedure RunNoAgcrFindDocument(Stand: Integer; OtherRow: Integer; Typed: Integer; Arm: Boolean; NewHost: Boolean)
    var
        Host: TestPage "NPX R3 C NoAgcrFindDocument";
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
        ObserveStep('new', TryNewNoAgcrFindDocument(Host));
        if Typed > 0 then begin
            ObserveStep('item', TryItemNoAgcrFindDocument(Host));
            ObserveStep('item read', TryShownNoAgcrFindDocument(Host, Shown));
            Observer.Observe('item shown', Shown);
        end;
        if Typed > 1 then begin
            ObserveStep('qty', TryQtyNoAgcrFindDocument(Host));
            Shown := '';
            ObserveStep('last read', TryShownNoAgcrFindDocument(Host, Shown));
            Observer.Observe('last shown', Shown);
        end;
        ObserveStep('close', TryCloseNoAgcrFindDocument(Host));
    end;

    [TryFunction]
    local procedure TryNewNoAgcrNextDocument(var Host: TestPage "NPX R3 C NoAgcrNextDocument")
    begin
        Host.Lines.New();
    end;

    [TryFunction]
    local procedure TryItemNoAgcrNextDocument(var Host: TestPage "NPX R3 C NoAgcrNextDocument")
    begin
        Host.Lines.ItemF.SetValue('NEW');
    end;

    [TryFunction]
    local procedure TryQtyNoAgcrNextDocument(var Host: TestPage "NPX R3 C NoAgcrNextDocument")
    begin
        Host.Lines.QtyF.SetValue(7);
    end;

    [TryFunction]
    local procedure TryShownNoAgcrNextDocument(var Host: TestPage "NPX R3 C NoAgcrNextDocument"; var Shown: Text)
    begin
        Shown := 'line=' + Host.Lines.LineNoF.Value() + ' item=' + Host.Lines.ItemF.Value() + ' qty=' + Host.Lines.QtyF.Value();
    end;

    [TryFunction]
    local procedure TryCloseNoAgcrNextDocument(var Host: TestPage "NPX R3 C NoAgcrNextDocument")
    begin
        Host.Close();
    end;

    local procedure RunNoAgcrNextDocument(Stand: Integer; OtherRow: Integer; Typed: Integer; Arm: Boolean; NewHost: Boolean)
    var
        Host: TestPage "NPX R3 C NoAgcrNextDocument";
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
        ObserveStep('new', TryNewNoAgcrNextDocument(Host));
        if Typed > 0 then begin
            ObserveStep('item', TryItemNoAgcrNextDocument(Host));
            ObserveStep('item read', TryShownNoAgcrNextDocument(Host, Shown));
            Observer.Observe('item shown', Shown);
        end;
        if Typed > 1 then begin
            ObserveStep('qty', TryQtyNoAgcrNextDocument(Host));
            Shown := '';
            ObserveStep('last read', TryShownNoAgcrNextDocument(Host, Shown));
            Observer.Observe('last shown', Shown);
        end;
        ObserveStep('close', TryCloseNoAgcrNextDocument(Host));
    end;

    [Test]
    procedure C_AgcrR1_Document_UT_Ins_Same()
    begin
        Initialize(3, true, 'ITEM');
        RunAgcrDocument(1, 1, 2, false, false);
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
    procedure C_AgcrR1_Document_UT_Ins_Chg()
    begin
        Initialize(3, true, 'ITEM HOST');
        RunAgcrDocument(1, 1, 2, false, false);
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
    procedure C_AgcrR1_Document_UF_Deny_Same()
    begin
        Initialize(3, false, 'ITEM DENY');
        RunAgcrDocument(1, 1, 2, false, false);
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
    procedure C_AgcrR1_Document_UF_Deny_Chg()
    begin
        Initialize(3, false, 'ITEM HOST DENY');
        RunAgcrDocument(1, 1, 2, false, false);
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
    procedure C_AgcrR2_Document_UT_Ins_Same()
    begin
        Initialize(3, true, 'ITEM');
        RunAgcrDocument(1, 2, 2, false, false);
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
    procedure C_AgcrR2_Document_UT_Ins_Chg()
    begin
        Initialize(3, true, 'ITEM HOST');
        RunAgcrDocument(1, 2, 2, false, false);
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
    procedure C_AgcrR2_Document_UT_Deny_Same()
    begin
        Initialize(3, true, 'ITEM DENY');
        RunAgcrDocument(1, 2, 2, false, false);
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
    procedure C_AgcrR2_Document_UT_Deny_Chg()
    begin
        Initialize(3, true, 'ITEM HOST DENY');
        RunAgcrDocument(1, 2, 2, false, false);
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
    procedure C_AgcrR2_Document_UF_Ins_Same()
    begin
        Initialize(3, false, 'ITEM');
        RunAgcrDocument(1, 2, 2, false, false);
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
    procedure C_AgcrR2_Document_UF_Ins_Chg()
    begin
        Initialize(3, false, 'ITEM HOST');
        RunAgcrDocument(1, 2, 2, false, false);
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
    procedure C_AgcrR2_Document_UF_Deny_Same()
    begin
        Initialize(3, false, 'ITEM DENY');
        RunAgcrDocument(1, 2, 2, false, false);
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
    procedure C_AgcrR2_Document_UF_Deny_Chg()
    begin
        Initialize(3, false, 'ITEM HOST DENY');
        RunAgcrDocument(1, 2, 2, false, false);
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
    procedure C_NoAgcrR1_Document_UT_Ins_Same()
    begin
        Initialize(3, true, 'ITEM');
        RunNoAgcrDocument(1, 1, 2, false, false);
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
    procedure C_NoAgcrR1_Document_UT_Ins_Chg()
    begin
        Initialize(3, true, 'ITEM HOST');
        RunNoAgcrDocument(1, 1, 2, false, false);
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
    procedure C_NoAgcrR1_Document_UT_Deny_Same()
    begin
        Initialize(3, true, 'ITEM DENY');
        RunNoAgcrDocument(1, 1, 2, false, false);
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
    procedure C_NoAgcrR1_Document_UT_Deny_Chg()
    begin
        Initialize(3, true, 'ITEM HOST DENY');
        RunNoAgcrDocument(1, 1, 2, false, false);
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
    procedure C_NoAgcrR1_Document_UF_Ins_Same()
    begin
        Initialize(3, false, 'ITEM');
        RunNoAgcrDocument(1, 1, 2, false, false);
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
    procedure C_NoAgcrR1_Document_UF_Ins_Chg()
    begin
        Initialize(3, false, 'ITEM HOST');
        RunNoAgcrDocument(1, 1, 2, false, false);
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
    procedure C_NoAgcrR1_Document_UF_Deny_Same()
    begin
        Initialize(3, false, 'ITEM DENY');
        RunNoAgcrDocument(1, 1, 2, false, false);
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
    procedure C_NoAgcrR1_Document_UF_Deny_Chg()
    begin
        Initialize(3, false, 'ITEM HOST DENY');
        RunNoAgcrDocument(1, 1, 2, false, false);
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
    procedure C_NoAgcrR2_Document_UT_Ins_Same()
    begin
        Initialize(3, true, 'ITEM');
        RunNoAgcrDocument(1, 2, 2, false, false);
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
    procedure C_NoAgcrR2_Document_UT_Ins_Chg()
    begin
        Initialize(3, true, 'ITEM HOST');
        RunNoAgcrDocument(1, 2, 2, false, false);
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
    procedure C_NoAgcrR2_Document_UT_Deny_Same()
    begin
        Initialize(3, true, 'ITEM DENY');
        RunNoAgcrDocument(1, 2, 2, false, false);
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
    procedure C_NoAgcrR2_Document_UT_Deny_Chg()
    begin
        Initialize(3, true, 'ITEM HOST DENY');
        RunNoAgcrDocument(1, 2, 2, false, false);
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
    procedure C_NoAgcrR2_Document_UF_Ins_Same()
    begin
        Initialize(3, false, 'ITEM');
        RunNoAgcrDocument(1, 2, 2, false, false);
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
    procedure C_NoAgcrR2_Document_UF_Ins_Chg()
    begin
        Initialize(3, false, 'ITEM HOST');
        RunNoAgcrDocument(1, 2, 2, false, false);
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
    procedure C_NoAgcrR2_Document_UF_Deny_Same()
    begin
        Initialize(3, false, 'ITEM DENY');
        RunNoAgcrDocument(1, 2, 2, false, false);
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
    procedure C_NoAgcrR2_Document_UF_Deny_Chg()
    begin
        Initialize(3, false, 'ITEM HOST DENY');
        RunNoAgcrDocument(1, 2, 2, false, false);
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
    procedure C_NoAgcrFindR1_Document_UT_Ins_Same()
    begin
        Initialize(3, true, 'ITEM');
        RunNoAgcrFindDocument(1, 1, 2, false, false);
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
    procedure C_NoAgcrFindR1_Document_UT_Ins_Chg()
    begin
        Initialize(3, true, 'ITEM HOST');
        RunNoAgcrFindDocument(1, 1, 2, false, false);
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
    procedure C_NoAgcrFindR1_Document_UT_Deny_Same()
    begin
        Initialize(3, true, 'ITEM DENY');
        RunNoAgcrFindDocument(1, 1, 2, false, false);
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
    procedure C_NoAgcrFindR1_Document_UT_Deny_Chg()
    begin
        Initialize(3, true, 'ITEM HOST DENY');
        RunNoAgcrFindDocument(1, 1, 2, false, false);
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
    procedure C_NoAgcrFindR1_Document_UF_Ins_Same()
    begin
        Initialize(3, false, 'ITEM');
        RunNoAgcrFindDocument(1, 1, 2, false, false);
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
    procedure C_NoAgcrFindR1_Document_UF_Ins_Chg()
    begin
        Initialize(3, false, 'ITEM HOST');
        RunNoAgcrFindDocument(1, 1, 2, false, false);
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
    procedure C_NoAgcrFindR1_Document_UF_Deny_Same()
    begin
        Initialize(3, false, 'ITEM DENY');
        RunNoAgcrFindDocument(1, 1, 2, false, false);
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
    procedure C_NoAgcrFindR1_Document_UF_Deny_Chg()
    begin
        Initialize(3, false, 'ITEM HOST DENY');
        RunNoAgcrFindDocument(1, 1, 2, false, false);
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
    procedure C_NoAgcrFindR2_Document_UT_Ins_Same()
    begin
        Initialize(3, true, 'ITEM');
        RunNoAgcrFindDocument(1, 2, 2, false, false);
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
    procedure C_NoAgcrFindR2_Document_UT_Ins_Chg()
    begin
        Initialize(3, true, 'ITEM HOST');
        RunNoAgcrFindDocument(1, 2, 2, false, false);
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
    procedure C_NoAgcrFindR2_Document_UT_Deny_Same()
    begin
        Initialize(3, true, 'ITEM DENY');
        RunNoAgcrFindDocument(1, 2, 2, false, false);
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
    procedure C_NoAgcrFindR2_Document_UT_Deny_Chg()
    begin
        Initialize(3, true, 'ITEM HOST DENY');
        RunNoAgcrFindDocument(1, 2, 2, false, false);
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
    procedure C_NoAgcrFindR2_Document_UF_Ins_Same()
    begin
        Initialize(3, false, 'ITEM');
        RunNoAgcrFindDocument(1, 2, 2, false, false);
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
    procedure C_NoAgcrFindR2_Document_UF_Ins_Chg()
    begin
        Initialize(3, false, 'ITEM HOST');
        RunNoAgcrFindDocument(1, 2, 2, false, false);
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
    procedure C_NoAgcrFindR2_Document_UF_Deny_Same()
    begin
        Initialize(3, false, 'ITEM DENY');
        RunNoAgcrFindDocument(1, 2, 2, false, false);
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
    procedure C_NoAgcrFindR2_Document_UF_Deny_Chg()
    begin
        Initialize(3, false, 'ITEM HOST DENY');
        RunNoAgcrFindDocument(1, 2, 2, false, false);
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
    procedure C_NoAgcrNextR1_Document_UT_Ins_Same()
    begin
        Initialize(3, true, 'ITEM');
        RunNoAgcrNextDocument(1, 1, 2, false, false);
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
    procedure C_NoAgcrNextR1_Document_UT_Ins_Chg()
    begin
        Initialize(3, true, 'ITEM HOST');
        RunNoAgcrNextDocument(1, 1, 2, false, false);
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
    procedure C_NoAgcrNextR1_Document_UT_Deny_Same()
    begin
        Initialize(3, true, 'ITEM DENY');
        RunNoAgcrNextDocument(1, 1, 2, false, false);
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
    procedure C_NoAgcrNextR1_Document_UT_Deny_Chg()
    begin
        Initialize(3, true, 'ITEM HOST DENY');
        RunNoAgcrNextDocument(1, 1, 2, false, false);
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
    procedure C_NoAgcrNextR1_Document_UF_Ins_Same()
    begin
        Initialize(3, false, 'ITEM');
        RunNoAgcrNextDocument(1, 1, 2, false, false);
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
    procedure C_NoAgcrNextR1_Document_UF_Ins_Chg()
    begin
        Initialize(3, false, 'ITEM HOST');
        RunNoAgcrNextDocument(1, 1, 2, false, false);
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
    procedure C_NoAgcrNextR1_Document_UF_Deny_Same()
    begin
        Initialize(3, false, 'ITEM DENY');
        RunNoAgcrNextDocument(1, 1, 2, false, false);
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
    procedure C_NoAgcrNextR1_Document_UF_Deny_Chg()
    begin
        Initialize(3, false, 'ITEM HOST DENY');
        RunNoAgcrNextDocument(1, 1, 2, false, false);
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
    procedure C_NoAgcrNextR2_Document_UT_Ins_Same()
    begin
        Initialize(3, true, 'ITEM');
        RunNoAgcrNextDocument(1, 2, 2, false, false);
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
    procedure C_NoAgcrNextR2_Document_UT_Ins_Chg()
    begin
        Initialize(3, true, 'ITEM HOST');
        RunNoAgcrNextDocument(1, 2, 2, false, false);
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
    procedure C_NoAgcrNextR2_Document_UT_Deny_Same()
    begin
        Initialize(3, true, 'ITEM DENY');
        RunNoAgcrNextDocument(1, 2, 2, false, false);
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
    procedure C_NoAgcrNextR2_Document_UT_Deny_Chg()
    begin
        Initialize(3, true, 'ITEM HOST DENY');
        RunNoAgcrNextDocument(1, 2, 2, false, false);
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
    procedure C_NoAgcrNextR2_Document_UF_Ins_Same()
    begin
        Initialize(3, false, 'ITEM');
        RunNoAgcrNextDocument(1, 2, 2, false, false);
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
    procedure C_NoAgcrNextR2_Document_UF_Ins_Chg()
    begin
        Initialize(3, false, 'ITEM HOST');
        RunNoAgcrNextDocument(1, 2, 2, false, false);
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
    procedure C_NoAgcrNextR2_Document_UF_Deny_Same()
    begin
        Initialize(3, false, 'ITEM DENY');
        RunNoAgcrNextDocument(1, 2, 2, false, false);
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
    procedure C_NoAgcrNextR2_Document_UF_Deny_Chg()
    begin
        Initialize(3, false, 'ITEM HOST DENY');
        RunNoAgcrNextDocument(1, 2, 2, false, false);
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
