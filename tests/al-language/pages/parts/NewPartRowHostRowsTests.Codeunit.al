// Scope: in-scope. Fixtures used: Probe Observer (codeunit 69160); own fixtures in NewPartRowHostRowsObjects.al and
// NewPartRowReview2Objects.al.
// BC Documentation: https://learn.microsoft.com/dynamics365/business-central/dev-itpro/developer/methods-auto/page/page-update-method
// CurrPage.Update on the new row of a list part, a Worksheet host with more rows than one, UpdatePropagation Both. Cells: A_<host type>_
// R<place of the host row>of<host rows>_<Both, or Def: no UpdatePropagation>_<Row1: New() on row 1 of 3; Empty: no part rows>_
// <UT, UF: Update argument>_<Ins, Deny: OnInsertRecord>_<Same, Chg: host row>.
// In the R1of45 and R31of45 cells BC cut the observation message. They assert only up to the step 'item read stored' (less where
// the cut came before it); the later steps are not asserted.
// Probe: measured on a local Business Central 28.5, two runs with equal values.
// BC versions: 27, 28, 29

codeunit 57100 "NPR Host Rows Tests"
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

    local procedure AddHeads(Before: Integer; After: Integer)
    var
        Head: Record "NPX R2 Head";
        i: Integer;
    begin
        for i := 1 to Before do
            AddHead('A' + Format(100 + i));
        for i := 1 to After do
            AddHead('H' + Format(100 + i));
    end;

    local procedure AddHead(No: Code[20])
    var
        Head: Record "NPX R2 Head";
    begin
        Head."No." := No;
        Head.Total := 1;
        Head.Insert(false);
    end;

    local procedure AddLine(DocNo: Code[20])
    var
        Line: Record "NPX R2 Line";
    begin
        Line."Doc No." := DocNo;
        Line."Line No." := 5000;
        Line.Item := 'Z';
        Line.Qty := 5;
        Line.Insert(false);
    end;

    [TryFunction]
    local procedure TryNewWorksheetBoth(var Host: TestPage "NPX R4 A WorksheetBoth")
    begin
        Host.Lines.New();
    end;

    [TryFunction]
    local procedure TryItemWorksheetBoth(var Host: TestPage "NPX R4 A WorksheetBoth")
    begin
        Host.Lines.ItemF.SetValue('NEW');
    end;

    [TryFunction]
    local procedure TryQtyWorksheetBoth(var Host: TestPage "NPX R4 A WorksheetBoth")
    begin
        Host.Lines.QtyF.SetValue(7);
    end;

    [TryFunction]
    local procedure TryShownWorksheetBoth(var Host: TestPage "NPX R4 A WorksheetBoth"; var Shown: Text)
    begin
        Shown := 'line=' + Host.Lines.LineNoF.Value() + ' item=' + Host.Lines.ItemF.Value() + ' qty=' + Host.Lines.QtyF.Value();
    end;

    [TryFunction]
    local procedure TryCloseWorksheetBoth(var Host: TestPage "NPX R4 A WorksheetBoth")
    begin
        Host.Close();
    end;

    local procedure RunWorksheetBoth(Stand: Integer; OtherRow: Integer; Typed: Integer; Arm: Boolean; NewHost: Boolean)
    var
        Host: TestPage "NPX R4 A WorksheetBoth";
        Shown: Text;
        i: Integer;
    begin
        Host.OpenEdit();
        Host.GoToKey('H1');
        for i := 2 to Stand do
            Host.Lines.Next();
        Log.Take();
        if Arm then
            Log.Arm();
        ObserveStep('new', TryNewWorksheetBoth(Host));
        if Typed > 0 then begin
            ObserveStep('item', TryItemWorksheetBoth(Host));
            ObserveStep('item read', TryShownWorksheetBoth(Host, Shown));
            Observer.Observe('item shown', Shown);
        end;
        if Typed > 1 then begin
            ObserveStep('qty', TryQtyWorksheetBoth(Host));
            Shown := '';
            ObserveStep('last read', TryShownWorksheetBoth(Host, Shown));
            Observer.Observe('last shown', Shown);
        end;
        ObserveStep('close', TryCloseWorksheetBoth(Host));
    end;

    // BC cut the message: nothing after the step 'item read stored' is asserted.
    local procedure IgnoreAfterItemRead()
    begin
        Observer.Ignore('item shown');
        Observer.Ignore('qty ok');
        Observer.Ignore('qty log');
        Observer.Ignore('qty stored');
        Observer.Ignore('last read ok');
        Observer.Ignore('last read log');
        Observer.Ignore('last read stored');
        Observer.Ignore('last shown');
        Observer.Ignore('close ok');
        Observer.Ignore('close log');
        Observer.Ignore('close stored');
        Observer.Ignore('qty|text');
        Observer.Ignore('qty|code');
        Observer.Ignore('last read|text');
        Observer.Ignore('last read|code');
        Observer.Ignore('close|text');
        Observer.Ignore('close|code');
    end;

    [Test]
    procedure A_Worksheet_R1of2_Both_Row1_UT_Ins_Same()
    begin
        Initialize(3, true, 'ITEM');
        AddHeads(0, 1);
        RunWorksheetBoth(1, 1, 2, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'L.AGCR(0  q=0 x=0)');
        Observer.Expect('new stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 H1:t=1 H101:t=1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW x=) L.INSR(15000 NEW q=0) T.INS(15000 NEW q=0) L.V.end(15000 NEW) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGCR(t=1 x.t=1) L.AGR(15000 NEW q=0 x=0) L.AGR(20000 R2 q=2 x=15000) L.AGR(30000 R3 q=3 x=20000) L.AGR(15000 NEW q=0 x=30000) L.AGR(10000 R1 q=1 x=15000) L.AGR(15000 NEW q=0 x=10000) L.AGR(15000 NEW q=0 x=15000) L.AGCR(15000 NEW q=0 x=15000)');
        Observer.Expect('item stored', 'rows H1/10000:R1:1 H1/15000:NEW:0 H1/20000:R2:2 H1/30000:R3:3 H1:t=1 H101:t=1');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'rows H1/10000:R1:1 H1/15000:NEW:0 H1/20000:R2:2 H1/30000:R3:3 H1:t=1 H101:t=1');
        Observer.Expect('item shown', 'line=15000 item=NEW qty=0');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', 'L.Q(15000 NEW q=7)');
        Observer.Expect('qty stored', 'rows H1/10000:R1:1 H1/15000:NEW:0 H1/20000:R2:2 H1/30000:R3:3 H1:t=1 H101:t=1');
        Observer.Expect('last read ok', 'true');
        Observer.Expect('last read log', '');
        Observer.Expect('last read stored', 'rows H1/10000:R1:1 H1/15000:NEW:0 H1/20000:R2:2 H1/30000:R3:3 H1:t=1 H101:t=1');
        Observer.Expect('last shown', 'line=15000 item=NEW qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.MODR(15000 NEW q=7) T.MOD(15000 NEW q=7)');
        Observer.Expect('close stored', 'rows H1/10000:R1:1 H1/15000:NEW:7 H1/20000:R2:2 H1/30000:R3:3 H1:t=1 H101:t=1');
        Observer.Verify();
    end;

    [Test]
    procedure A_Worksheet_R1of2_Both_Row1_UT_Ins_Chg()
    begin
        Initialize(3, true, 'ITEM HOST');
        AddHeads(0, 1);
        RunWorksheetBoth(1, 1, 2, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'L.AGCR(0  q=0 x=0)');
        Observer.Expect('new stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 H1:t=1 H101:t=1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW x=) L.INSR(15000 NEW q=0) T.INS(15000 NEW q=0) L.V.end(15000 NEW) H.AGR(t=2 x.t=1) H.AGR(t=1 x.t=2) H.AGR(t=2 x.t=1) H.AGR(t=2 x.t=2) H.AGCR(t=2 x.t=1) L.AGR(15000 NEW q=0 x=0) L.AGR(20000 R2 q=2 x=15000) L.AGR(30000 R3 q=3 x=20000) L.AGR(15000 NEW q=0 x=30000) L.AGR(10000 R1 q=1 x=15000) L.AGR(15000 NEW q=0 x=10000) L.AGR(15000 NEW q=0 x=15000) L.AGCR(15000 NEW q=0 x=15000)');
        Observer.Expect('item stored', 'rows H1/10000:R1:1 H1/15000:NEW:0 H1/20000:R2:2 H1/30000:R3:3 H1:t=2 H101:t=1');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'rows H1/10000:R1:1 H1/15000:NEW:0 H1/20000:R2:2 H1/30000:R3:3 H1:t=2 H101:t=1');
        Observer.Expect('item shown', 'line=15000 item=NEW qty=0');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', 'L.Q(15000 NEW q=7)');
        Observer.Expect('qty stored', 'rows H1/10000:R1:1 H1/15000:NEW:0 H1/20000:R2:2 H1/30000:R3:3 H1:t=2 H101:t=1');
        Observer.Expect('last read ok', 'true');
        Observer.Expect('last read log', '');
        Observer.Expect('last read stored', 'rows H1/10000:R1:1 H1/15000:NEW:0 H1/20000:R2:2 H1/30000:R3:3 H1:t=2 H101:t=1');
        Observer.Expect('last shown', 'line=15000 item=NEW qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.MODR(15000 NEW q=7) T.MOD(15000 NEW q=7)');
        Observer.Expect('close stored', 'rows H1/10000:R1:1 H1/15000:NEW:7 H1/20000:R2:2 H1/30000:R3:3 H1:t=2 H101:t=1');
        Observer.Verify();
    end;

    [Test]
    procedure A_Worksheet_R1of2_Both_Row1_UF_Ins_Same()
    begin
        Initialize(3, false, 'ITEM');
        AddHeads(0, 1);
        RunWorksheetBoth(1, 1, 2, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'L.AGCR(0  q=0 x=0)');
        Observer.Expect('new stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 H1:t=1 H101:t=1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW x=) L.V.end(0 NEW) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGCR(t=1 x.t=1)');
        Observer.Expect('item stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 H1:t=1 H101:t=1');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 H1:t=1 H101:t=1');
        Observer.Expect('item shown', 'line=0 item=NEW qty=0');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', 'L.Q(0 NEW q=7)');
        Observer.Expect('qty stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 H1:t=1 H101:t=1');
        Observer.Expect('last read ok', 'true');
        Observer.Expect('last read log', '');
        Observer.Expect('last read stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 H1:t=1 H101:t=1');
        Observer.Expect('last shown', 'line=0 item=NEW qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.INSR(15000 NEW q=7) T.INS(15000 NEW q=7)');
        Observer.Expect('close stored', 'rows H1/10000:R1:1 H1/15000:NEW:7 H1/20000:R2:2 H1/30000:R3:3 H1:t=1 H101:t=1');
        Observer.Verify();
    end;

    [Test]
    procedure A_Worksheet_R1of2_Both_Row1_UF_Ins_Chg()
    begin
        Initialize(3, false, 'ITEM HOST');
        AddHeads(0, 1);
        RunWorksheetBoth(1, 1, 2, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'L.AGCR(0  q=0 x=0)');
        Observer.Expect('new stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 H1:t=1 H101:t=1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW x=) L.V.end(0 NEW) H.AGR(t=2 x.t=1) H.AGR(t=1 x.t=2) H.AGR(t=2 x.t=1) H.AGR(t=2 x.t=2) H.AGCR(t=2 x.t=1)');
        Observer.Expect('item stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 H1:t=2 H101:t=1');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 H1:t=2 H101:t=1');
        Observer.Expect('item shown', 'line=0 item=NEW qty=0');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', 'L.Q(0 NEW q=7)');
        Observer.Expect('qty stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 H1:t=2 H101:t=1');
        Observer.Expect('last read ok', 'true');
        Observer.Expect('last read log', '');
        Observer.Expect('last read stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 H1:t=2 H101:t=1');
        Observer.Expect('last shown', 'line=0 item=NEW qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.INSR(15000 NEW q=7) T.INS(15000 NEW q=7)');
        Observer.Expect('close stored', 'rows H1/10000:R1:1 H1/15000:NEW:7 H1/20000:R2:2 H1/30000:R3:3 H1:t=2 H101:t=1');
        Observer.Verify();
    end;

    [Test]
    procedure A_Worksheet_R1of2_Both_Row1_UT_Deny_Same()
    begin
        Initialize(3, true, 'ITEM DENY');
        AddHeads(0, 1);
        RunWorksheetBoth(1, 1, 2, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'L.AGCR(0  q=0 x=0)');
        Observer.Expect('new stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 H1:t=1 H101:t=1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW x=) L.INSR(15000 NEW q=0) L.V.end(15000 NEW) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGCR(t=1 x.t=1) L.AGR(20000 R2 q=2 x=0) L.AGR(30000 R3 q=3 x=20000) L.AGR(20000 R2 q=2 x=30000) L.AGR(10000 R1 q=1 x=20000) L.AGR(20000 R2 q=2 x=10000) L.AGR(20000 R2 q=2 x=20000) L.AGCR(20000 R2 q=2 x=15000)');
        Observer.Expect('item stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 H1:t=1 H101:t=1');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 H1:t=1 H101:t=1');
        Observer.Expect('item shown', 'line=20000 item=R2 qty=2');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', 'L.Q(20000 R2 q=7)');
        Observer.Expect('qty stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 H1:t=1 H101:t=1');
        Observer.Expect('last read ok', 'true');
        Observer.Expect('last read log', '');
        Observer.Expect('last read stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 H1:t=1 H101:t=1');
        Observer.Expect('last shown', 'line=20000 item=R2 qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.MODR(20000 R2 q=7) T.MOD(20000 R2 q=7)');
        Observer.Expect('close stored', 'rows H1/10000:R1:1 H1/20000:R2:7 H1/30000:R3:3 H1:t=1 H101:t=1');
        Observer.Verify();
    end;

    [Test]
    procedure A_Worksheet_R1of2_Both_Row1_UT_Deny_Chg()
    begin
        Initialize(3, true, 'ITEM HOST DENY');
        AddHeads(0, 1);
        RunWorksheetBoth(1, 1, 2, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'L.AGCR(0  q=0 x=0)');
        Observer.Expect('new stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 H1:t=1 H101:t=1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW x=) L.INSR(15000 NEW q=0) L.V.end(15000 NEW) H.AGR(t=2 x.t=1) H.AGR(t=1 x.t=2) H.AGR(t=2 x.t=1) H.AGR(t=2 x.t=2) H.AGCR(t=2 x.t=1) L.AGR(20000 R2 q=2 x=0) L.AGR(30000 R3 q=3 x=20000) L.AGR(20000 R2 q=2 x=30000) L.AGR(10000 R1 q=1 x=20000) L.AGR(20000 R2 q=2 x=10000) L.AGR(20000 R2 q=2 x=20000) L.AGCR(20000 R2 q=2 x=15000)');
        Observer.Expect('item stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 H1:t=2 H101:t=1');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 H1:t=2 H101:t=1');
        Observer.Expect('item shown', 'line=20000 item=R2 qty=2');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', 'L.Q(20000 R2 q=7)');
        Observer.Expect('qty stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 H1:t=2 H101:t=1');
        Observer.Expect('last read ok', 'true');
        Observer.Expect('last read log', '');
        Observer.Expect('last read stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 H1:t=2 H101:t=1');
        Observer.Expect('last shown', 'line=20000 item=R2 qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.MODR(20000 R2 q=7) T.MOD(20000 R2 q=7)');
        Observer.Expect('close stored', 'rows H1/10000:R1:1 H1/20000:R2:7 H1/30000:R3:3 H1:t=2 H101:t=1');
        Observer.Verify();
    end;

    [Test]
    procedure A_Worksheet_R1of4_Both_Row1_UT_Ins_Same()
    begin
        Initialize(3, true, 'ITEM');
        AddHeads(0, 3);
        RunWorksheetBoth(1, 1, 2, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'L.AGCR(0  q=0 x=0)');
        Observer.Expect('new stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 H1:t=1 H101:t=1 H102:t=1 H103:t=1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW x=) L.INSR(15000 NEW q=0) T.INS(15000 NEW q=0) L.V.end(15000 NEW) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGCR(t=1 x.t=1) L.AGR(15000 NEW q=0 x=0) L.AGR(20000 R2 q=2 x=15000) L.AGR(30000 R3 q=3 x=20000) L.AGR(15000 NEW q=0 x=30000) L.AGR(10000 R1 q=1 x=15000) L.AGR(15000 NEW q=0 x=10000) L.AGR(15000 NEW q=0 x=15000) L.AGCR(15000 NEW q=0 x=15000)');
        Observer.Expect('item stored', 'rows H1/10000:R1:1 H1/15000:NEW:0 H1/20000:R2:2 H1/30000:R3:3 H1:t=1 H101:t=1 H102:t=1 H103:t=1');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'rows H1/10000:R1:1 H1/15000:NEW:0 H1/20000:R2:2 H1/30000:R3:3 H1:t=1 H101:t=1 H102:t=1 H103:t=1');
        Observer.Expect('item shown', 'line=15000 item=NEW qty=0');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', 'L.Q(15000 NEW q=7)');
        Observer.Expect('qty stored', 'rows H1/10000:R1:1 H1/15000:NEW:0 H1/20000:R2:2 H1/30000:R3:3 H1:t=1 H101:t=1 H102:t=1 H103:t=1');
        Observer.Expect('last read ok', 'true');
        Observer.Expect('last read log', '');
        Observer.Expect('last read stored', 'rows H1/10000:R1:1 H1/15000:NEW:0 H1/20000:R2:2 H1/30000:R3:3 H1:t=1 H101:t=1 H102:t=1 H103:t=1');
        Observer.Expect('last shown', 'line=15000 item=NEW qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.MODR(15000 NEW q=7) T.MOD(15000 NEW q=7)');
        Observer.Expect('close stored', 'rows H1/10000:R1:1 H1/15000:NEW:7 H1/20000:R2:2 H1/30000:R3:3 H1:t=1 H101:t=1 H102:t=1 H103:t=1');
        Observer.Verify();
    end;

    [Test]
    procedure A_Worksheet_R1of4_Both_Row1_UT_Ins_Chg()
    begin
        Initialize(3, true, 'ITEM HOST');
        AddHeads(0, 3);
        RunWorksheetBoth(1, 1, 2, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'L.AGCR(0  q=0 x=0)');
        Observer.Expect('new stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 H1:t=1 H101:t=1 H102:t=1 H103:t=1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW x=) L.INSR(15000 NEW q=0) T.INS(15000 NEW q=0) L.V.end(15000 NEW) H.AGR(t=2 x.t=1) H.AGR(t=1 x.t=2) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=2 x.t=1) H.AGR(t=2 x.t=2) H.AGCR(t=2 x.t=1) L.AGR(15000 NEW q=0 x=0) L.AGR(20000 R2 q=2 x=15000) L.AGR(30000 R3 q=3 x=20000) L.AGR(15000 NEW q=0 x=30000) L.AGR(10000 R1 q=1 x=15000) L.AGR(15000 NEW q=0 x=10000) L.AGR(15000 NEW q=0 x=15000) L.AGCR(15000 NEW q=0 x=15000)');
        Observer.Expect('item stored', 'rows H1/10000:R1:1 H1/15000:NEW:0 H1/20000:R2:2 H1/30000:R3:3 H1:t=2 H101:t=1 H102:t=1 H103:t=1');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'rows H1/10000:R1:1 H1/15000:NEW:0 H1/20000:R2:2 H1/30000:R3:3 H1:t=2 H101:t=1 H102:t=1 H103:t=1');
        Observer.Expect('item shown', 'line=15000 item=NEW qty=0');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', 'L.Q(15000 NEW q=7)');
        Observer.Expect('qty stored', 'rows H1/10000:R1:1 H1/15000:NEW:0 H1/20000:R2:2 H1/30000:R3:3 H1:t=2 H101:t=1 H102:t=1 H103:t=1');
        Observer.Expect('last read ok', 'true');
        Observer.Expect('last read log', '');
        Observer.Expect('last read stored', 'rows H1/10000:R1:1 H1/15000:NEW:0 H1/20000:R2:2 H1/30000:R3:3 H1:t=2 H101:t=1 H102:t=1 H103:t=1');
        Observer.Expect('last shown', 'line=15000 item=NEW qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.MODR(15000 NEW q=7) T.MOD(15000 NEW q=7)');
        Observer.Expect('close stored', 'rows H1/10000:R1:1 H1/15000:NEW:7 H1/20000:R2:2 H1/30000:R3:3 H1:t=2 H101:t=1 H102:t=1 H103:t=1');
        Observer.Verify();
    end;

    [Test]
    procedure A_Worksheet_R1of4_Both_Row1_UF_Ins_Same()
    begin
        Initialize(3, false, 'ITEM');
        AddHeads(0, 3);
        RunWorksheetBoth(1, 1, 2, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'L.AGCR(0  q=0 x=0)');
        Observer.Expect('new stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 H1:t=1 H101:t=1 H102:t=1 H103:t=1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW x=) L.V.end(0 NEW) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGCR(t=1 x.t=1)');
        Observer.Expect('item stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 H1:t=1 H101:t=1 H102:t=1 H103:t=1');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 H1:t=1 H101:t=1 H102:t=1 H103:t=1');
        Observer.Expect('item shown', 'line=0 item=NEW qty=0');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', 'L.Q(0 NEW q=7)');
        Observer.Expect('qty stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 H1:t=1 H101:t=1 H102:t=1 H103:t=1');
        Observer.Expect('last read ok', 'true');
        Observer.Expect('last read log', '');
        Observer.Expect('last read stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 H1:t=1 H101:t=1 H102:t=1 H103:t=1');
        Observer.Expect('last shown', 'line=0 item=NEW qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.INSR(15000 NEW q=7) T.INS(15000 NEW q=7)');
        Observer.Expect('close stored', 'rows H1/10000:R1:1 H1/15000:NEW:7 H1/20000:R2:2 H1/30000:R3:3 H1:t=1 H101:t=1 H102:t=1 H103:t=1');
        Observer.Verify();
    end;

    [Test]
    procedure A_Worksheet_R1of4_Both_Row1_UF_Ins_Chg()
    begin
        Initialize(3, false, 'ITEM HOST');
        AddHeads(0, 3);
        RunWorksheetBoth(1, 1, 2, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'L.AGCR(0  q=0 x=0)');
        Observer.Expect('new stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 H1:t=1 H101:t=1 H102:t=1 H103:t=1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW x=) L.V.end(0 NEW) H.AGR(t=2 x.t=1) H.AGR(t=1 x.t=2) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=2 x.t=1) H.AGR(t=2 x.t=2) H.AGCR(t=2 x.t=1)');
        Observer.Expect('item stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 H1:t=2 H101:t=1 H102:t=1 H103:t=1');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 H1:t=2 H101:t=1 H102:t=1 H103:t=1');
        Observer.Expect('item shown', 'line=0 item=NEW qty=0');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', 'L.Q(0 NEW q=7)');
        Observer.Expect('qty stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 H1:t=2 H101:t=1 H102:t=1 H103:t=1');
        Observer.Expect('last read ok', 'true');
        Observer.Expect('last read log', '');
        Observer.Expect('last read stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 H1:t=2 H101:t=1 H102:t=1 H103:t=1');
        Observer.Expect('last shown', 'line=0 item=NEW qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.INSR(15000 NEW q=7) T.INS(15000 NEW q=7)');
        Observer.Expect('close stored', 'rows H1/10000:R1:1 H1/15000:NEW:7 H1/20000:R2:2 H1/30000:R3:3 H1:t=2 H101:t=1 H102:t=1 H103:t=1');
        Observer.Verify();
    end;

    [Test]
    procedure A_Worksheet_R1of4_Both_Row1_UT_Deny_Same()
    begin
        Initialize(3, true, 'ITEM DENY');
        AddHeads(0, 3);
        RunWorksheetBoth(1, 1, 2, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'L.AGCR(0  q=0 x=0)');
        Observer.Expect('new stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 H1:t=1 H101:t=1 H102:t=1 H103:t=1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW x=) L.INSR(15000 NEW q=0) L.V.end(15000 NEW) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGCR(t=1 x.t=1) L.AGR(20000 R2 q=2 x=0) L.AGR(30000 R3 q=3 x=20000) L.AGR(20000 R2 q=2 x=30000) L.AGR(10000 R1 q=1 x=20000) L.AGR(20000 R2 q=2 x=10000) L.AGR(20000 R2 q=2 x=20000) L.AGCR(20000 R2 q=2 x=15000)');
        Observer.Expect('item stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 H1:t=1 H101:t=1 H102:t=1 H103:t=1');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 H1:t=1 H101:t=1 H102:t=1 H103:t=1');
        Observer.Expect('item shown', 'line=20000 item=R2 qty=2');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', 'L.Q(20000 R2 q=7)');
        Observer.Expect('qty stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 H1:t=1 H101:t=1 H102:t=1 H103:t=1');
        Observer.Expect('last read ok', 'true');
        Observer.Expect('last read log', '');
        Observer.Expect('last read stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 H1:t=1 H101:t=1 H102:t=1 H103:t=1');
        Observer.Expect('last shown', 'line=20000 item=R2 qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.MODR(20000 R2 q=7) T.MOD(20000 R2 q=7)');
        Observer.Expect('close stored', 'rows H1/10000:R1:1 H1/20000:R2:7 H1/30000:R3:3 H1:t=1 H101:t=1 H102:t=1 H103:t=1');
        Observer.Verify();
    end;

    [Test]
    procedure A_Worksheet_R1of4_Both_Row1_UT_Deny_Chg()
    begin
        Initialize(3, true, 'ITEM HOST DENY');
        AddHeads(0, 3);
        RunWorksheetBoth(1, 1, 2, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'L.AGCR(0  q=0 x=0)');
        Observer.Expect('new stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 H1:t=1 H101:t=1 H102:t=1 H103:t=1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW x=) L.INSR(15000 NEW q=0) L.V.end(15000 NEW) H.AGR(t=2 x.t=1) H.AGR(t=1 x.t=2) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=2 x.t=1) H.AGR(t=2 x.t=2) H.AGCR(t=2 x.t=1) L.AGR(20000 R2 q=2 x=0) L.AGR(30000 R3 q=3 x=20000) L.AGR(20000 R2 q=2 x=30000) L.AGR(10000 R1 q=1 x=20000) L.AGR(20000 R2 q=2 x=10000) L.AGR(20000 R2 q=2 x=20000) L.AGCR(20000 R2 q=2 x=15000)');
        Observer.Expect('item stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 H1:t=2 H101:t=1 H102:t=1 H103:t=1');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 H1:t=2 H101:t=1 H102:t=1 H103:t=1');
        Observer.Expect('item shown', 'line=20000 item=R2 qty=2');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', 'L.Q(20000 R2 q=7)');
        Observer.Expect('qty stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 H1:t=2 H101:t=1 H102:t=1 H103:t=1');
        Observer.Expect('last read ok', 'true');
        Observer.Expect('last read log', '');
        Observer.Expect('last read stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 H1:t=2 H101:t=1 H102:t=1 H103:t=1');
        Observer.Expect('last shown', 'line=20000 item=R2 qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.MODR(20000 R2 q=7) T.MOD(20000 R2 q=7)');
        Observer.Expect('close stored', 'rows H1/10000:R1:1 H1/20000:R2:7 H1/30000:R3:3 H1:t=2 H101:t=1 H102:t=1 H103:t=1');
        Observer.Verify();
    end;

    [Test]
    procedure A_Worksheet_R1of45_Both_Row1_UT_Ins_Same()
    begin
        Initialize(3, true, 'ITEM');
        AddHeads(0, 44);
        RunWorksheetBoth(1, 1, 2, false, false);
        IgnoreAfterItemRead();
        Observer.Ignore('item read stored');
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'L.AGCR(0  q=0 x=0)');
        Observer.Expect('new stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 H1:t=1 H101:t=1 H102:t=1 H103:t=1 H104:t=1 H105:t=1 H106:t=1 H107:t=1 H108:t=1 H109:t=1 H110:t=1 H111:t=1 H112:t=1 H113:t=1 H114:t=1 H115:t=1 H116:t=1 H117:t=1 H118:t=1 H119:t=1 H120:t=1 H121:t=1 H122:t=1 H123:t=1 H124:t=1 H125:t=1 H126:t=1 H127:t=1 H128:t=1 H129:t=1 H130:t=1 H131:t=1 H132:t=1 H133:t=1 H134:t=1 H135:t=1 H136:t=1 H137:t=1 H138:t=1 H139:t=1 H140:t=1 H141:t=1 H142:t=1 H143:t=1 H144:t=1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW x=) L.INSR(15000 NEW q=0) T.INS(15000 NEW q=0) L.V.end(15000 NEW) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGCR(t=1 x.t=1) L.AGR(15000 NEW q=0 x=0) L.AGR(20000 R2 q=2 x=15000) L.AGR(30000 R3 q=3 x=20000) L.AGR(15000 NEW q=0 x=30000) L.AGR(10000 R1 q=1 x=15000) L.AGR(15000 NEW q=0 x=10000) L.AGR(15000 NEW q=0 x=15000) L.AGCR(15000 NEW q=0 x=15000)');
        Observer.Expect('item stored', 'rows H1/10000:R1:1 H1/15000:NEW:0 H1/20000:R2:2 H1/30000:R3:3 H1:t=1 H101:t=1 H102:t=1 H103:t=1 H104:t=1 H105:t=1 H106:t=1 H107:t=1 H108:t=1 H109:t=1 H110:t=1 H111:t=1 H112:t=1 H113:t=1 H114:t=1 H115:t=1 H116:t=1 H117:t=1 H118:t=1 H119:t=1 H120:t=1 H121:t=1 H122:t=1 H123:t=1 H124:t=1 H125:t=1 H126:t=1 H127:t=1 H128:t=1 H129:t=1 H130:t=1 H131:t=1 H132:t=1 H133:t=1 H134:t=1 H135:t=1 H136:t=1 H137:t=1 H138:t=1 H139:t=1 H140:t=1 H141:t=1 H142:t=1 H143:t=1 H144:t=1');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Verify();
    end;

    [Test]
    procedure A_Worksheet_R1of45_Both_Row1_UT_Ins_Chg()
    begin
        Initialize(3, true, 'ITEM HOST');
        AddHeads(0, 44);
        RunWorksheetBoth(1, 1, 2, false, false);
        IgnoreAfterItemRead();
        Observer.Ignore('item read stored');
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'L.AGCR(0  q=0 x=0)');
        Observer.Expect('new stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 H1:t=1 H101:t=1 H102:t=1 H103:t=1 H104:t=1 H105:t=1 H106:t=1 H107:t=1 H108:t=1 H109:t=1 H110:t=1 H111:t=1 H112:t=1 H113:t=1 H114:t=1 H115:t=1 H116:t=1 H117:t=1 H118:t=1 H119:t=1 H120:t=1 H121:t=1 H122:t=1 H123:t=1 H124:t=1 H125:t=1 H126:t=1 H127:t=1 H128:t=1 H129:t=1 H130:t=1 H131:t=1 H132:t=1 H133:t=1 H134:t=1 H135:t=1 H136:t=1 H137:t=1 H138:t=1 H139:t=1 H140:t=1 H141:t=1 H142:t=1 H143:t=1 H144:t=1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW x=) L.INSR(15000 NEW q=0) T.INS(15000 NEW q=0) L.V.end(15000 NEW) H.AGR(t=2 x.t=1) H.AGR(t=1 x.t=2) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=2 x.t=1) H.AGR(t=2 x.t=2) H.AGCR(t=2 x.t=1) L.AGR(15000 NEW q=0 x=0) L.AGR(20000 R2 q=2 x=15000) L.AGR(30000 R3 q=3 x=20000) L.AGR(15000 NEW q=0 x=30000) L.AGR(10000 R1 q=1 x=15000) L.AGR(15000 NEW q=0 x=10000) L.AGR(15000 NEW q=0 x=15000) L.AGCR(15000 NEW q=0 x=15000)');
        Observer.Expect('item stored', 'rows H1/10000:R1:1 H1/15000:NEW:0 H1/20000:R2:2 H1/30000:R3:3 H1:t=2 H101:t=1 H102:t=1 H103:t=1 H104:t=1 H105:t=1 H106:t=1 H107:t=1 H108:t=1 H109:t=1 H110:t=1 H111:t=1 H112:t=1 H113:t=1 H114:t=1 H115:t=1 H116:t=1 H117:t=1 H118:t=1 H119:t=1 H120:t=1 H121:t=1 H122:t=1 H123:t=1 H124:t=1 H125:t=1 H126:t=1 H127:t=1 H128:t=1 H129:t=1 H130:t=1 H131:t=1 H132:t=1 H133:t=1 H134:t=1 H135:t=1 H136:t=1 H137:t=1 H138:t=1 H139:t=1 H140:t=1 H141:t=1 H142:t=1 H143:t=1 H144:t=1');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Verify();
    end;

    [Test]
    procedure A_Worksheet_R1of45_Both_Row1_UF_Ins_Same()
    begin
        Initialize(3, false, 'ITEM');
        AddHeads(0, 44);
        RunWorksheetBoth(1, 1, 2, false, false);
        IgnoreAfterItemRead();
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'L.AGCR(0  q=0 x=0)');
        Observer.Expect('new stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 H1:t=1 H101:t=1 H102:t=1 H103:t=1 H104:t=1 H105:t=1 H106:t=1 H107:t=1 H108:t=1 H109:t=1 H110:t=1 H111:t=1 H112:t=1 H113:t=1 H114:t=1 H115:t=1 H116:t=1 H117:t=1 H118:t=1 H119:t=1 H120:t=1 H121:t=1 H122:t=1 H123:t=1 H124:t=1 H125:t=1 H126:t=1 H127:t=1 H128:t=1 H129:t=1 H130:t=1 H131:t=1 H132:t=1 H133:t=1 H134:t=1 H135:t=1 H136:t=1 H137:t=1 H138:t=1 H139:t=1 H140:t=1 H141:t=1 H142:t=1 H143:t=1 H144:t=1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW x=) L.V.end(0 NEW) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGCR(t=1 x.t=1)');
        Observer.Expect('item stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 H1:t=1 H101:t=1 H102:t=1 H103:t=1 H104:t=1 H105:t=1 H106:t=1 H107:t=1 H108:t=1 H109:t=1 H110:t=1 H111:t=1 H112:t=1 H113:t=1 H114:t=1 H115:t=1 H116:t=1 H117:t=1 H118:t=1 H119:t=1 H120:t=1 H121:t=1 H122:t=1 H123:t=1 H124:t=1 H125:t=1 H126:t=1 H127:t=1 H128:t=1 H129:t=1 H130:t=1 H131:t=1 H132:t=1 H133:t=1 H134:t=1 H135:t=1 H136:t=1 H137:t=1 H138:t=1 H139:t=1 H140:t=1 H141:t=1 H142:t=1 H143:t=1 H144:t=1');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 H1:t=1 H101:t=1 H102:t=1 H103:t=1 H104:t=1 H105:t=1 H106:t=1 H107:t=1 H108:t=1 H109:t=1 H110:t=1 H111:t=1 H112:t=1 H113:t=1 H114:t=1 H115:t=1 H116:t=1 H117:t=1 H118:t=1 H119:t=1 H120:t=1 H121:t=1 H122:t=1 H123:t=1 H124:t=1 H125:t=1 H126:t=1 H127:t=1 H128:t=1 H129:t=1 H130:t=1 H131:t=1 H132:t=1 H133:t=1 H134:t=1 H135:t=1 H136:t=1 H137:t=1 H138:t=1 H139:t=1 H140:t=1 H141:t=1 H142:t=1 H143:t=1 H144:t=1');
        Observer.Verify();
    end;

    [Test]
    procedure A_Worksheet_R1of45_Both_Row1_UF_Ins_Chg()
    begin
        Initialize(3, false, 'ITEM HOST');
        AddHeads(0, 44);
        RunWorksheetBoth(1, 1, 2, false, false);
        IgnoreAfterItemRead();
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'L.AGCR(0  q=0 x=0)');
        Observer.Expect('new stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 H1:t=1 H101:t=1 H102:t=1 H103:t=1 H104:t=1 H105:t=1 H106:t=1 H107:t=1 H108:t=1 H109:t=1 H110:t=1 H111:t=1 H112:t=1 H113:t=1 H114:t=1 H115:t=1 H116:t=1 H117:t=1 H118:t=1 H119:t=1 H120:t=1 H121:t=1 H122:t=1 H123:t=1 H124:t=1 H125:t=1 H126:t=1 H127:t=1 H128:t=1 H129:t=1 H130:t=1 H131:t=1 H132:t=1 H133:t=1 H134:t=1 H135:t=1 H136:t=1 H137:t=1 H138:t=1 H139:t=1 H140:t=1 H141:t=1 H142:t=1 H143:t=1 H144:t=1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW x=) L.V.end(0 NEW) H.AGR(t=2 x.t=1) H.AGR(t=1 x.t=2) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=2 x.t=1) H.AGR(t=2 x.t=2) H.AGCR(t=2 x.t=1)');
        Observer.Expect('item stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 H1:t=2 H101:t=1 H102:t=1 H103:t=1 H104:t=1 H105:t=1 H106:t=1 H107:t=1 H108:t=1 H109:t=1 H110:t=1 H111:t=1 H112:t=1 H113:t=1 H114:t=1 H115:t=1 H116:t=1 H117:t=1 H118:t=1 H119:t=1 H120:t=1 H121:t=1 H122:t=1 H123:t=1 H124:t=1 H125:t=1 H126:t=1 H127:t=1 H128:t=1 H129:t=1 H130:t=1 H131:t=1 H132:t=1 H133:t=1 H134:t=1 H135:t=1 H136:t=1 H137:t=1 H138:t=1 H139:t=1 H140:t=1 H141:t=1 H142:t=1 H143:t=1 H144:t=1');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 H1:t=2 H101:t=1 H102:t=1 H103:t=1 H104:t=1 H105:t=1 H106:t=1 H107:t=1 H108:t=1 H109:t=1 H110:t=1 H111:t=1 H112:t=1 H113:t=1 H114:t=1 H115:t=1 H116:t=1 H117:t=1 H118:t=1 H119:t=1 H120:t=1 H121:t=1 H122:t=1 H123:t=1 H124:t=1 H125:t=1 H126:t=1 H127:t=1 H128:t=1 H129:t=1 H130:t=1 H131:t=1 H132:t=1 H133:t=1 H134:t=1 H135:t=1 H136:t=1 H137:t=1 H138:t=1 H139:t=1 H140:t=1 H141:t=1 H142:t=1 H143:t=1 H144:t=1');
        Observer.Verify();
    end;

    [Test]
    procedure A_Worksheet_R1of45_Both_Row1_UT_Deny_Same()
    begin
        Initialize(3, true, 'ITEM DENY');
        AddHeads(0, 44);
        RunWorksheetBoth(1, 1, 2, false, false);
        IgnoreAfterItemRead();
        Observer.Ignore('item read stored');
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'L.AGCR(0  q=0 x=0)');
        Observer.Expect('new stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 H1:t=1 H101:t=1 H102:t=1 H103:t=1 H104:t=1 H105:t=1 H106:t=1 H107:t=1 H108:t=1 H109:t=1 H110:t=1 H111:t=1 H112:t=1 H113:t=1 H114:t=1 H115:t=1 H116:t=1 H117:t=1 H118:t=1 H119:t=1 H120:t=1 H121:t=1 H122:t=1 H123:t=1 H124:t=1 H125:t=1 H126:t=1 H127:t=1 H128:t=1 H129:t=1 H130:t=1 H131:t=1 H132:t=1 H133:t=1 H134:t=1 H135:t=1 H136:t=1 H137:t=1 H138:t=1 H139:t=1 H140:t=1 H141:t=1 H142:t=1 H143:t=1 H144:t=1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW x=) L.INSR(15000 NEW q=0) L.V.end(15000 NEW) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGCR(t=1 x.t=1) L.AGR(20000 R2 q=2 x=0) L.AGR(30000 R3 q=3 x=20000) L.AGR(20000 R2 q=2 x=30000) L.AGR(10000 R1 q=1 x=20000) L.AGR(20000 R2 q=2 x=10000) L.AGR(20000 R2 q=2 x=20000) L.AGCR(20000 R2 q=2 x=15000)');
        Observer.Expect('item stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 H1:t=1 H101:t=1 H102:t=1 H103:t=1 H104:t=1 H105:t=1 H106:t=1 H107:t=1 H108:t=1 H109:t=1 H110:t=1 H111:t=1 H112:t=1 H113:t=1 H114:t=1 H115:t=1 H116:t=1 H117:t=1 H118:t=1 H119:t=1 H120:t=1 H121:t=1 H122:t=1 H123:t=1 H124:t=1 H125:t=1 H126:t=1 H127:t=1 H128:t=1 H129:t=1 H130:t=1 H131:t=1 H132:t=1 H133:t=1 H134:t=1 H135:t=1 H136:t=1 H137:t=1 H138:t=1 H139:t=1 H140:t=1 H141:t=1 H142:t=1 H143:t=1 H144:t=1');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Verify();
    end;

    [Test]
    procedure A_Worksheet_R1of45_Both_Row1_UT_Deny_Chg()
    begin
        Initialize(3, true, 'ITEM HOST DENY');
        AddHeads(0, 44);
        RunWorksheetBoth(1, 1, 2, false, false);
        IgnoreAfterItemRead();
        Observer.Ignore('item read stored');
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'L.AGCR(0  q=0 x=0)');
        Observer.Expect('new stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 H1:t=1 H101:t=1 H102:t=1 H103:t=1 H104:t=1 H105:t=1 H106:t=1 H107:t=1 H108:t=1 H109:t=1 H110:t=1 H111:t=1 H112:t=1 H113:t=1 H114:t=1 H115:t=1 H116:t=1 H117:t=1 H118:t=1 H119:t=1 H120:t=1 H121:t=1 H122:t=1 H123:t=1 H124:t=1 H125:t=1 H126:t=1 H127:t=1 H128:t=1 H129:t=1 H130:t=1 H131:t=1 H132:t=1 H133:t=1 H134:t=1 H135:t=1 H136:t=1 H137:t=1 H138:t=1 H139:t=1 H140:t=1 H141:t=1 H142:t=1 H143:t=1 H144:t=1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW x=) L.INSR(15000 NEW q=0) L.V.end(15000 NEW) H.AGR(t=2 x.t=1) H.AGR(t=1 x.t=2) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=2 x.t=1) H.AGR(t=2 x.t=2) H.AGCR(t=2 x.t=1) L.AGR(20000 R2 q=2 x=0) L.AGR(30000 R3 q=3 x=20000) L.AGR(20000 R2 q=2 x=30000) L.AGR(10000 R1 q=1 x=20000) L.AGR(20000 R2 q=2 x=10000) L.AGR(20000 R2 q=2 x=20000) L.AGCR(20000 R2 q=2 x=15000)');
        Observer.Expect('item stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 H1:t=2 H101:t=1 H102:t=1 H103:t=1 H104:t=1 H105:t=1 H106:t=1 H107:t=1 H108:t=1 H109:t=1 H110:t=1 H111:t=1 H112:t=1 H113:t=1 H114:t=1 H115:t=1 H116:t=1 H117:t=1 H118:t=1 H119:t=1 H120:t=1 H121:t=1 H122:t=1 H123:t=1 H124:t=1 H125:t=1 H126:t=1 H127:t=1 H128:t=1 H129:t=1 H130:t=1 H131:t=1 H132:t=1 H133:t=1 H134:t=1 H135:t=1 H136:t=1 H137:t=1 H138:t=1 H139:t=1 H140:t=1 H141:t=1 H142:t=1 H143:t=1 H144:t=1');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Verify();
    end;

    [Test]
    procedure A_Worksheet_R1of45_Both_Empty_UT_Ins_Same()
    begin
        Initialize(0, true, 'ITEM');
        AddHeads(0, 44);
        RunWorksheetBoth(1, 1, 2, false, false);
        IgnoreAfterItemRead();
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'L.AGCR(0  q=0 x=0)');
        Observer.Expect('new stored', 'rows H1:t=1 H101:t=1 H102:t=1 H103:t=1 H104:t=1 H105:t=1 H106:t=1 H107:t=1 H108:t=1 H109:t=1 H110:t=1 H111:t=1 H112:t=1 H113:t=1 H114:t=1 H115:t=1 H116:t=1 H117:t=1 H118:t=1 H119:t=1 H120:t=1 H121:t=1 H122:t=1 H123:t=1 H124:t=1 H125:t=1 H126:t=1 H127:t=1 H128:t=1 H129:t=1 H130:t=1 H131:t=1 H132:t=1 H133:t=1 H134:t=1 H135:t=1 H136:t=1 H137:t=1 H138:t=1 H139:t=1 H140:t=1 H141:t=1 H142:t=1 H143:t=1 H144:t=1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW x=) L.INSR(20000 NEW q=0) T.INS(20000 NEW q=0) L.V.end(20000 NEW) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGCR(t=1 x.t=1) L.AGR(20000 NEW q=0 x=0) L.AGR(20000 NEW q=0 x=20000) L.AGCR(20000 NEW q=0 x=20000)');
        Observer.Expect('item stored', 'rows H1/20000:NEW:0 H1:t=1 H101:t=1 H102:t=1 H103:t=1 H104:t=1 H105:t=1 H106:t=1 H107:t=1 H108:t=1 H109:t=1 H110:t=1 H111:t=1 H112:t=1 H113:t=1 H114:t=1 H115:t=1 H116:t=1 H117:t=1 H118:t=1 H119:t=1 H120:t=1 H121:t=1 H122:t=1 H123:t=1 H124:t=1 H125:t=1 H126:t=1 H127:t=1 H128:t=1 H129:t=1 H130:t=1 H131:t=1 H132:t=1 H133:t=1 H134:t=1 H135:t=1 H136:t=1 H137:t=1 H138:t=1 H139:t=1 H140:t=1 H141:t=1 H142:t=1 H143:t=1 H144:t=1');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'rows H1/20000:NEW:0 H1:t=1 H101:t=1 H102:t=1 H103:t=1 H104:t=1 H105:t=1 H106:t=1 H107:t=1 H108:t=1 H109:t=1 H110:t=1 H111:t=1 H112:t=1 H113:t=1 H114:t=1 H115:t=1 H116:t=1 H117:t=1 H118:t=1 H119:t=1 H120:t=1 H121:t=1 H122:t=1 H123:t=1 H124:t=1 H125:t=1 H126:t=1 H127:t=1 H128:t=1 H129:t=1 H130:t=1 H131:t=1 H132:t=1 H133:t=1 H134:t=1 H135:t=1 H136:t=1 H137:t=1 H138:t=1 H139:t=1 H140:t=1 H141:t=1 H142:t=1 H143:t=1 H144:t=1');
        Observer.Verify();
    end;

    [Test]
    procedure A_Worksheet_R1of45_Both_Empty_UT_Ins_Chg()
    begin
        Initialize(0, true, 'ITEM HOST');
        AddHeads(0, 44);
        RunWorksheetBoth(1, 1, 2, false, false);
        IgnoreAfterItemRead();
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'L.AGCR(0  q=0 x=0)');
        Observer.Expect('new stored', 'rows H1:t=1 H101:t=1 H102:t=1 H103:t=1 H104:t=1 H105:t=1 H106:t=1 H107:t=1 H108:t=1 H109:t=1 H110:t=1 H111:t=1 H112:t=1 H113:t=1 H114:t=1 H115:t=1 H116:t=1 H117:t=1 H118:t=1 H119:t=1 H120:t=1 H121:t=1 H122:t=1 H123:t=1 H124:t=1 H125:t=1 H126:t=1 H127:t=1 H128:t=1 H129:t=1 H130:t=1 H131:t=1 H132:t=1 H133:t=1 H134:t=1 H135:t=1 H136:t=1 H137:t=1 H138:t=1 H139:t=1 H140:t=1 H141:t=1 H142:t=1 H143:t=1 H144:t=1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW x=) L.INSR(20000 NEW q=0) T.INS(20000 NEW q=0) L.V.end(20000 NEW) H.AGR(t=2 x.t=1) H.AGR(t=1 x.t=2) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=2 x.t=1) H.AGR(t=2 x.t=2) H.AGCR(t=2 x.t=1) L.AGR(20000 NEW q=0 x=0) L.AGR(20000 NEW q=0 x=20000) L.AGCR(20000 NEW q=0 x=20000)');
        Observer.Expect('item stored', 'rows H1/20000:NEW:0 H1:t=2 H101:t=1 H102:t=1 H103:t=1 H104:t=1 H105:t=1 H106:t=1 H107:t=1 H108:t=1 H109:t=1 H110:t=1 H111:t=1 H112:t=1 H113:t=1 H114:t=1 H115:t=1 H116:t=1 H117:t=1 H118:t=1 H119:t=1 H120:t=1 H121:t=1 H122:t=1 H123:t=1 H124:t=1 H125:t=1 H126:t=1 H127:t=1 H128:t=1 H129:t=1 H130:t=1 H131:t=1 H132:t=1 H133:t=1 H134:t=1 H135:t=1 H136:t=1 H137:t=1 H138:t=1 H139:t=1 H140:t=1 H141:t=1 H142:t=1 H143:t=1 H144:t=1');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'rows H1/20000:NEW:0 H1:t=2 H101:t=1 H102:t=1 H103:t=1 H104:t=1 H105:t=1 H106:t=1 H107:t=1 H108:t=1 H109:t=1 H110:t=1 H111:t=1 H112:t=1 H113:t=1 H114:t=1 H115:t=1 H116:t=1 H117:t=1 H118:t=1 H119:t=1 H120:t=1 H121:t=1 H122:t=1 H123:t=1 H124:t=1 H125:t=1 H126:t=1 H127:t=1 H128:t=1 H129:t=1 H130:t=1 H131:t=1 H132:t=1 H133:t=1 H134:t=1 H135:t=1 H136:t=1 H137:t=1 H138:t=1 H139:t=1 H140:t=1 H141:t=1 H142:t=1 H143:t=1 H144:t=1');
        Observer.Verify();
    end;

    [Test]
    procedure A_Worksheet_R1of45_Both_Empty_UF_Ins_Same()
    begin
        Initialize(0, false, 'ITEM');
        AddHeads(0, 44);
        RunWorksheetBoth(1, 1, 2, false, false);
        IgnoreAfterItemRead();
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'L.AGCR(0  q=0 x=0)');
        Observer.Expect('new stored', 'rows H1:t=1 H101:t=1 H102:t=1 H103:t=1 H104:t=1 H105:t=1 H106:t=1 H107:t=1 H108:t=1 H109:t=1 H110:t=1 H111:t=1 H112:t=1 H113:t=1 H114:t=1 H115:t=1 H116:t=1 H117:t=1 H118:t=1 H119:t=1 H120:t=1 H121:t=1 H122:t=1 H123:t=1 H124:t=1 H125:t=1 H126:t=1 H127:t=1 H128:t=1 H129:t=1 H130:t=1 H131:t=1 H132:t=1 H133:t=1 H134:t=1 H135:t=1 H136:t=1 H137:t=1 H138:t=1 H139:t=1 H140:t=1 H141:t=1 H142:t=1 H143:t=1 H144:t=1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW x=) L.V.end(0 NEW) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGCR(t=1 x.t=1)');
        Observer.Expect('item stored', 'rows H1:t=1 H101:t=1 H102:t=1 H103:t=1 H104:t=1 H105:t=1 H106:t=1 H107:t=1 H108:t=1 H109:t=1 H110:t=1 H111:t=1 H112:t=1 H113:t=1 H114:t=1 H115:t=1 H116:t=1 H117:t=1 H118:t=1 H119:t=1 H120:t=1 H121:t=1 H122:t=1 H123:t=1 H124:t=1 H125:t=1 H126:t=1 H127:t=1 H128:t=1 H129:t=1 H130:t=1 H131:t=1 H132:t=1 H133:t=1 H134:t=1 H135:t=1 H136:t=1 H137:t=1 H138:t=1 H139:t=1 H140:t=1 H141:t=1 H142:t=1 H143:t=1 H144:t=1');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'rows H1:t=1 H101:t=1 H102:t=1 H103:t=1 H104:t=1 H105:t=1 H106:t=1 H107:t=1 H108:t=1 H109:t=1 H110:t=1 H111:t=1 H112:t=1 H113:t=1 H114:t=1 H115:t=1 H116:t=1 H117:t=1 H118:t=1 H119:t=1 H120:t=1 H121:t=1 H122:t=1 H123:t=1 H124:t=1 H125:t=1 H126:t=1 H127:t=1 H128:t=1 H129:t=1 H130:t=1 H131:t=1 H132:t=1 H133:t=1 H134:t=1 H135:t=1 H136:t=1 H137:t=1 H138:t=1 H139:t=1 H140:t=1 H141:t=1 H142:t=1 H143:t=1 H144:t=1');
        Observer.Verify();
    end;

    [Test]
    procedure A_Worksheet_R1of45_Both_Empty_UF_Ins_Chg()
    begin
        Initialize(0, false, 'ITEM HOST');
        AddHeads(0, 44);
        RunWorksheetBoth(1, 1, 2, false, false);
        IgnoreAfterItemRead();
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'L.AGCR(0  q=0 x=0)');
        Observer.Expect('new stored', 'rows H1:t=1 H101:t=1 H102:t=1 H103:t=1 H104:t=1 H105:t=1 H106:t=1 H107:t=1 H108:t=1 H109:t=1 H110:t=1 H111:t=1 H112:t=1 H113:t=1 H114:t=1 H115:t=1 H116:t=1 H117:t=1 H118:t=1 H119:t=1 H120:t=1 H121:t=1 H122:t=1 H123:t=1 H124:t=1 H125:t=1 H126:t=1 H127:t=1 H128:t=1 H129:t=1 H130:t=1 H131:t=1 H132:t=1 H133:t=1 H134:t=1 H135:t=1 H136:t=1 H137:t=1 H138:t=1 H139:t=1 H140:t=1 H141:t=1 H142:t=1 H143:t=1 H144:t=1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW x=) L.V.end(0 NEW) H.AGR(t=2 x.t=1) H.AGR(t=1 x.t=2) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=2 x.t=1) H.AGR(t=2 x.t=2) H.AGCR(t=2 x.t=1)');
        Observer.Expect('item stored', 'rows H1:t=2 H101:t=1 H102:t=1 H103:t=1 H104:t=1 H105:t=1 H106:t=1 H107:t=1 H108:t=1 H109:t=1 H110:t=1 H111:t=1 H112:t=1 H113:t=1 H114:t=1 H115:t=1 H116:t=1 H117:t=1 H118:t=1 H119:t=1 H120:t=1 H121:t=1 H122:t=1 H123:t=1 H124:t=1 H125:t=1 H126:t=1 H127:t=1 H128:t=1 H129:t=1 H130:t=1 H131:t=1 H132:t=1 H133:t=1 H134:t=1 H135:t=1 H136:t=1 H137:t=1 H138:t=1 H139:t=1 H140:t=1 H141:t=1 H142:t=1 H143:t=1 H144:t=1');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'rows H1:t=2 H101:t=1 H102:t=1 H103:t=1 H104:t=1 H105:t=1 H106:t=1 H107:t=1 H108:t=1 H109:t=1 H110:t=1 H111:t=1 H112:t=1 H113:t=1 H114:t=1 H115:t=1 H116:t=1 H117:t=1 H118:t=1 H119:t=1 H120:t=1 H121:t=1 H122:t=1 H123:t=1 H124:t=1 H125:t=1 H126:t=1 H127:t=1 H128:t=1 H129:t=1 H130:t=1 H131:t=1 H132:t=1 H133:t=1 H134:t=1 H135:t=1 H136:t=1 H137:t=1 H138:t=1 H139:t=1 H140:t=1 H141:t=1 H142:t=1 H143:t=1 H144:t=1');
        Observer.Verify();
    end;

    [Test]
    procedure A_Worksheet_R1of45_Both_Empty_UT_Deny_Same()
    begin
        Initialize(0, true, 'ITEM DENY');
        AddHeads(0, 44);
        RunWorksheetBoth(1, 1, 2, false, false);
        IgnoreAfterItemRead();
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'L.AGCR(0  q=0 x=0)');
        Observer.Expect('new stored', 'rows H1:t=1 H101:t=1 H102:t=1 H103:t=1 H104:t=1 H105:t=1 H106:t=1 H107:t=1 H108:t=1 H109:t=1 H110:t=1 H111:t=1 H112:t=1 H113:t=1 H114:t=1 H115:t=1 H116:t=1 H117:t=1 H118:t=1 H119:t=1 H120:t=1 H121:t=1 H122:t=1 H123:t=1 H124:t=1 H125:t=1 H126:t=1 H127:t=1 H128:t=1 H129:t=1 H130:t=1 H131:t=1 H132:t=1 H133:t=1 H134:t=1 H135:t=1 H136:t=1 H137:t=1 H138:t=1 H139:t=1 H140:t=1 H141:t=1 H142:t=1 H143:t=1 H144:t=1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW x=) L.INSR(20000 NEW q=0) L.V.end(20000 NEW) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGCR(t=1 x.t=1) L.AGCR(0  q=0 x=0) L.AGCR(0  q=0 x=0) L.AGCR(0  q=0 x=0)');
        Observer.Expect('item stored', 'rows H1:t=1 H101:t=1 H102:t=1 H103:t=1 H104:t=1 H105:t=1 H106:t=1 H107:t=1 H108:t=1 H109:t=1 H110:t=1 H111:t=1 H112:t=1 H113:t=1 H114:t=1 H115:t=1 H116:t=1 H117:t=1 H118:t=1 H119:t=1 H120:t=1 H121:t=1 H122:t=1 H123:t=1 H124:t=1 H125:t=1 H126:t=1 H127:t=1 H128:t=1 H129:t=1 H130:t=1 H131:t=1 H132:t=1 H133:t=1 H134:t=1 H135:t=1 H136:t=1 H137:t=1 H138:t=1 H139:t=1 H140:t=1 H141:t=1 H142:t=1 H143:t=1 H144:t=1');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'rows H1:t=1 H101:t=1 H102:t=1 H103:t=1 H104:t=1 H105:t=1 H106:t=1 H107:t=1 H108:t=1 H109:t=1 H110:t=1 H111:t=1 H112:t=1 H113:t=1 H114:t=1 H115:t=1 H116:t=1 H117:t=1 H118:t=1 H119:t=1 H120:t=1 H121:t=1 H122:t=1 H123:t=1 H124:t=1 H125:t=1 H126:t=1 H127:t=1 H128:t=1 H129:t=1 H130:t=1 H131:t=1 H132:t=1 H133:t=1 H134:t=1 H135:t=1 H136:t=1 H137:t=1 H138:t=1 H139:t=1 H140:t=1 H141:t=1 H142:t=1 H143:t=1 H144:t=1');
        Observer.Verify();
    end;

    [Test]
    procedure A_Worksheet_R1of45_Both_Empty_UT_Deny_Chg()
    begin
        Initialize(0, true, 'ITEM HOST DENY');
        AddHeads(0, 44);
        RunWorksheetBoth(1, 1, 2, false, false);
        IgnoreAfterItemRead();
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'L.AGCR(0  q=0 x=0)');
        Observer.Expect('new stored', 'rows H1:t=1 H101:t=1 H102:t=1 H103:t=1 H104:t=1 H105:t=1 H106:t=1 H107:t=1 H108:t=1 H109:t=1 H110:t=1 H111:t=1 H112:t=1 H113:t=1 H114:t=1 H115:t=1 H116:t=1 H117:t=1 H118:t=1 H119:t=1 H120:t=1 H121:t=1 H122:t=1 H123:t=1 H124:t=1 H125:t=1 H126:t=1 H127:t=1 H128:t=1 H129:t=1 H130:t=1 H131:t=1 H132:t=1 H133:t=1 H134:t=1 H135:t=1 H136:t=1 H137:t=1 H138:t=1 H139:t=1 H140:t=1 H141:t=1 H142:t=1 H143:t=1 H144:t=1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW x=) L.INSR(20000 NEW q=0) L.V.end(20000 NEW) H.AGR(t=2 x.t=1) H.AGR(t=1 x.t=2) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=2 x.t=1) H.AGR(t=2 x.t=2) H.AGCR(t=2 x.t=1) L.AGCR(0  q=0 x=0) L.AGCR(0  q=0 x=0) L.AGCR(0  q=0 x=0)');
        Observer.Expect('item stored', 'rows H1:t=2 H101:t=1 H102:t=1 H103:t=1 H104:t=1 H105:t=1 H106:t=1 H107:t=1 H108:t=1 H109:t=1 H110:t=1 H111:t=1 H112:t=1 H113:t=1 H114:t=1 H115:t=1 H116:t=1 H117:t=1 H118:t=1 H119:t=1 H120:t=1 H121:t=1 H122:t=1 H123:t=1 H124:t=1 H125:t=1 H126:t=1 H127:t=1 H128:t=1 H129:t=1 H130:t=1 H131:t=1 H132:t=1 H133:t=1 H134:t=1 H135:t=1 H136:t=1 H137:t=1 H138:t=1 H139:t=1 H140:t=1 H141:t=1 H142:t=1 H143:t=1 H144:t=1');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'rows H1:t=2 H101:t=1 H102:t=1 H103:t=1 H104:t=1 H105:t=1 H106:t=1 H107:t=1 H108:t=1 H109:t=1 H110:t=1 H111:t=1 H112:t=1 H113:t=1 H114:t=1 H115:t=1 H116:t=1 H117:t=1 H118:t=1 H119:t=1 H120:t=1 H121:t=1 H122:t=1 H123:t=1 H124:t=1 H125:t=1 H126:t=1 H127:t=1 H128:t=1 H129:t=1 H130:t=1 H131:t=1 H132:t=1 H133:t=1 H134:t=1 H135:t=1 H136:t=1 H137:t=1 H138:t=1 H139:t=1 H140:t=1 H141:t=1 H142:t=1 H143:t=1 H144:t=1');
        Observer.Verify();
    end;

    [Test]
    procedure A_Worksheet_R2of3_Both_Row1_UT_Ins_Same()
    begin
        Initialize(3, true, 'ITEM');
        AddHeads(1, 1);
        RunWorksheetBoth(1, 1, 2, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'L.AGCR(0  q=0 x=0)');
        Observer.Expect('new stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 A101:t=1 H1:t=1 H101:t=1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW x=) L.INSR(15000 NEW q=0) T.INS(15000 NEW q=0) L.V.end(15000 NEW) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGCR(t=1 x.t=1) L.AGR(15000 NEW q=0 x=0) L.AGR(20000 R2 q=2 x=15000) L.AGR(30000 R3 q=3 x=20000) L.AGR(15000 NEW q=0 x=30000) L.AGR(10000 R1 q=1 x=15000) L.AGR(15000 NEW q=0 x=10000) L.AGR(15000 NEW q=0 x=15000) L.AGCR(15000 NEW q=0 x=15000)');
        Observer.Expect('item stored', 'rows H1/10000:R1:1 H1/15000:NEW:0 H1/20000:R2:2 H1/30000:R3:3 A101:t=1 H1:t=1 H101:t=1');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'rows H1/10000:R1:1 H1/15000:NEW:0 H1/20000:R2:2 H1/30000:R3:3 A101:t=1 H1:t=1 H101:t=1');
        Observer.Expect('item shown', 'line=15000 item=NEW qty=0');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', 'L.Q(15000 NEW q=7)');
        Observer.Expect('qty stored', 'rows H1/10000:R1:1 H1/15000:NEW:0 H1/20000:R2:2 H1/30000:R3:3 A101:t=1 H1:t=1 H101:t=1');
        Observer.Expect('last read ok', 'true');
        Observer.Expect('last read log', '');
        Observer.Expect('last read stored', 'rows H1/10000:R1:1 H1/15000:NEW:0 H1/20000:R2:2 H1/30000:R3:3 A101:t=1 H1:t=1 H101:t=1');
        Observer.Expect('last shown', 'line=15000 item=NEW qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.MODR(15000 NEW q=7) T.MOD(15000 NEW q=7)');
        Observer.Expect('close stored', 'rows H1/10000:R1:1 H1/15000:NEW:7 H1/20000:R2:2 H1/30000:R3:3 A101:t=1 H1:t=1 H101:t=1');
        Observer.Verify();
    end;

    [Test]
    procedure A_Worksheet_R2of3_Both_Row1_UT_Ins_Chg()
    begin
        Initialize(3, true, 'ITEM HOST');
        AddHeads(1, 1);
        RunWorksheetBoth(1, 1, 2, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'L.AGCR(0  q=0 x=0)');
        Observer.Expect('new stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 A101:t=1 H1:t=1 H101:t=1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW x=) L.INSR(15000 NEW q=0) T.INS(15000 NEW q=0) L.V.end(15000 NEW) H.AGR(t=2 x.t=1) H.AGR(t=1 x.t=2) H.AGR(t=2 x.t=1) H.AGR(t=1 x.t=2) H.AGR(t=2 x.t=1) H.AGR(t=2 x.t=2) H.AGCR(t=2 x.t=1) L.AGR(15000 NEW q=0 x=0) L.AGR(20000 R2 q=2 x=15000) L.AGR(30000 R3 q=3 x=20000) L.AGR(15000 NEW q=0 x=30000) L.AGR(10000 R1 q=1 x=15000) L.AGR(15000 NEW q=0 x=10000) L.AGR(15000 NEW q=0 x=15000) L.AGCR(15000 NEW q=0 x=15000)');
        Observer.Expect('item stored', 'rows H1/10000:R1:1 H1/15000:NEW:0 H1/20000:R2:2 H1/30000:R3:3 A101:t=1 H1:t=2 H101:t=1');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'rows H1/10000:R1:1 H1/15000:NEW:0 H1/20000:R2:2 H1/30000:R3:3 A101:t=1 H1:t=2 H101:t=1');
        Observer.Expect('item shown', 'line=15000 item=NEW qty=0');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', 'L.Q(15000 NEW q=7)');
        Observer.Expect('qty stored', 'rows H1/10000:R1:1 H1/15000:NEW:0 H1/20000:R2:2 H1/30000:R3:3 A101:t=1 H1:t=2 H101:t=1');
        Observer.Expect('last read ok', 'true');
        Observer.Expect('last read log', '');
        Observer.Expect('last read stored', 'rows H1/10000:R1:1 H1/15000:NEW:0 H1/20000:R2:2 H1/30000:R3:3 A101:t=1 H1:t=2 H101:t=1');
        Observer.Expect('last shown', 'line=15000 item=NEW qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.MODR(15000 NEW q=7) T.MOD(15000 NEW q=7)');
        Observer.Expect('close stored', 'rows H1/10000:R1:1 H1/15000:NEW:7 H1/20000:R2:2 H1/30000:R3:3 A101:t=1 H1:t=2 H101:t=1');
        Observer.Verify();
    end;

    [Test]
    procedure A_Worksheet_R2of3_Both_Row1_UF_Ins_Same()
    begin
        Initialize(3, false, 'ITEM');
        AddHeads(1, 1);
        RunWorksheetBoth(1, 1, 2, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'L.AGCR(0  q=0 x=0)');
        Observer.Expect('new stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 A101:t=1 H1:t=1 H101:t=1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW x=) L.V.end(0 NEW) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGCR(t=1 x.t=1)');
        Observer.Expect('item stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 A101:t=1 H1:t=1 H101:t=1');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 A101:t=1 H1:t=1 H101:t=1');
        Observer.Expect('item shown', 'line=0 item=NEW qty=0');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', 'L.Q(0 NEW q=7)');
        Observer.Expect('qty stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 A101:t=1 H1:t=1 H101:t=1');
        Observer.Expect('last read ok', 'true');
        Observer.Expect('last read log', '');
        Observer.Expect('last read stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 A101:t=1 H1:t=1 H101:t=1');
        Observer.Expect('last shown', 'line=0 item=NEW qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.INSR(15000 NEW q=7) T.INS(15000 NEW q=7)');
        Observer.Expect('close stored', 'rows H1/10000:R1:1 H1/15000:NEW:7 H1/20000:R2:2 H1/30000:R3:3 A101:t=1 H1:t=1 H101:t=1');
        Observer.Verify();
    end;

    [Test]
    procedure A_Worksheet_R2of3_Both_Row1_UF_Ins_Chg()
    begin
        Initialize(3, false, 'ITEM HOST');
        AddHeads(1, 1);
        RunWorksheetBoth(1, 1, 2, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'L.AGCR(0  q=0 x=0)');
        Observer.Expect('new stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 A101:t=1 H1:t=1 H101:t=1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW x=) L.V.end(0 NEW) H.AGR(t=2 x.t=1) H.AGR(t=1 x.t=2) H.AGR(t=2 x.t=1) H.AGR(t=1 x.t=2) H.AGR(t=2 x.t=1) H.AGR(t=2 x.t=2) H.AGCR(t=2 x.t=1)');
        Observer.Expect('item stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 A101:t=1 H1:t=2 H101:t=1');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 A101:t=1 H1:t=2 H101:t=1');
        Observer.Expect('item shown', 'line=0 item=NEW qty=0');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', 'L.Q(0 NEW q=7)');
        Observer.Expect('qty stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 A101:t=1 H1:t=2 H101:t=1');
        Observer.Expect('last read ok', 'true');
        Observer.Expect('last read log', '');
        Observer.Expect('last read stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 A101:t=1 H1:t=2 H101:t=1');
        Observer.Expect('last shown', 'line=0 item=NEW qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.INSR(15000 NEW q=7) T.INS(15000 NEW q=7)');
        Observer.Expect('close stored', 'rows H1/10000:R1:1 H1/15000:NEW:7 H1/20000:R2:2 H1/30000:R3:3 A101:t=1 H1:t=2 H101:t=1');
        Observer.Verify();
    end;

    [Test]
    procedure A_Worksheet_R2of3_Both_Row1_UT_Deny_Same()
    begin
        Initialize(3, true, 'ITEM DENY');
        AddHeads(1, 1);
        RunWorksheetBoth(1, 1, 2, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'L.AGCR(0  q=0 x=0)');
        Observer.Expect('new stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 A101:t=1 H1:t=1 H101:t=1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW x=) L.INSR(15000 NEW q=0) L.V.end(15000 NEW) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGCR(t=1 x.t=1) L.AGR(20000 R2 q=2 x=0) L.AGR(30000 R3 q=3 x=20000) L.AGR(20000 R2 q=2 x=30000) L.AGR(10000 R1 q=1 x=20000) L.AGR(20000 R2 q=2 x=10000) L.AGR(20000 R2 q=2 x=20000) L.AGCR(20000 R2 q=2 x=15000)');
        Observer.Expect('item stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 A101:t=1 H1:t=1 H101:t=1');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 A101:t=1 H1:t=1 H101:t=1');
        Observer.Expect('item shown', 'line=20000 item=R2 qty=2');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', 'L.Q(20000 R2 q=7)');
        Observer.Expect('qty stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 A101:t=1 H1:t=1 H101:t=1');
        Observer.Expect('last read ok', 'true');
        Observer.Expect('last read log', '');
        Observer.Expect('last read stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 A101:t=1 H1:t=1 H101:t=1');
        Observer.Expect('last shown', 'line=20000 item=R2 qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.MODR(20000 R2 q=7) T.MOD(20000 R2 q=7)');
        Observer.Expect('close stored', 'rows H1/10000:R1:1 H1/20000:R2:7 H1/30000:R3:3 A101:t=1 H1:t=1 H101:t=1');
        Observer.Verify();
    end;

    [Test]
    procedure A_Worksheet_R2of3_Both_Row1_UT_Deny_Chg()
    begin
        Initialize(3, true, 'ITEM HOST DENY');
        AddHeads(1, 1);
        RunWorksheetBoth(1, 1, 2, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'L.AGCR(0  q=0 x=0)');
        Observer.Expect('new stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 A101:t=1 H1:t=1 H101:t=1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW x=) L.INSR(15000 NEW q=0) L.V.end(15000 NEW) H.AGR(t=2 x.t=1) H.AGR(t=1 x.t=2) H.AGR(t=2 x.t=1) H.AGR(t=1 x.t=2) H.AGR(t=2 x.t=1) H.AGR(t=2 x.t=2) H.AGCR(t=2 x.t=1) L.AGR(20000 R2 q=2 x=0) L.AGR(30000 R3 q=3 x=20000) L.AGR(20000 R2 q=2 x=30000) L.AGR(10000 R1 q=1 x=20000) L.AGR(20000 R2 q=2 x=10000) L.AGR(20000 R2 q=2 x=20000) L.AGCR(20000 R2 q=2 x=15000)');
        Observer.Expect('item stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 A101:t=1 H1:t=2 H101:t=1');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 A101:t=1 H1:t=2 H101:t=1');
        Observer.Expect('item shown', 'line=20000 item=R2 qty=2');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', 'L.Q(20000 R2 q=7)');
        Observer.Expect('qty stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 A101:t=1 H1:t=2 H101:t=1');
        Observer.Expect('last read ok', 'true');
        Observer.Expect('last read log', '');
        Observer.Expect('last read stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 A101:t=1 H1:t=2 H101:t=1');
        Observer.Expect('last shown', 'line=20000 item=R2 qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.MODR(20000 R2 q=7) T.MOD(20000 R2 q=7)');
        Observer.Expect('close stored', 'rows H1/10000:R1:1 H1/20000:R2:7 H1/30000:R3:3 A101:t=1 H1:t=2 H101:t=1');
        Observer.Verify();
    end;

    [Test]
    procedure A_Worksheet_R3of4_Both_Row1_UT_Ins_Same()
    begin
        Initialize(3, true, 'ITEM');
        AddHeads(2, 1);
        RunWorksheetBoth(1, 1, 2, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'L.AGCR(0  q=0 x=0)');
        Observer.Expect('new stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 A101:t=1 A102:t=1 H1:t=1 H101:t=1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW x=) L.INSR(15000 NEW q=0) T.INS(15000 NEW q=0) L.V.end(15000 NEW) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGCR(t=1 x.t=1) L.AGR(15000 NEW q=0 x=0) L.AGR(20000 R2 q=2 x=15000) L.AGR(30000 R3 q=3 x=20000) L.AGR(15000 NEW q=0 x=30000) L.AGR(10000 R1 q=1 x=15000) L.AGR(15000 NEW q=0 x=10000) L.AGR(15000 NEW q=0 x=15000) L.AGCR(15000 NEW q=0 x=15000)');
        Observer.Expect('item stored', 'rows H1/10000:R1:1 H1/15000:NEW:0 H1/20000:R2:2 H1/30000:R3:3 A101:t=1 A102:t=1 H1:t=1 H101:t=1');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'rows H1/10000:R1:1 H1/15000:NEW:0 H1/20000:R2:2 H1/30000:R3:3 A101:t=1 A102:t=1 H1:t=1 H101:t=1');
        Observer.Expect('item shown', 'line=15000 item=NEW qty=0');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', 'L.Q(15000 NEW q=7)');
        Observer.Expect('qty stored', 'rows H1/10000:R1:1 H1/15000:NEW:0 H1/20000:R2:2 H1/30000:R3:3 A101:t=1 A102:t=1 H1:t=1 H101:t=1');
        Observer.Expect('last read ok', 'true');
        Observer.Expect('last read log', '');
        Observer.Expect('last read stored', 'rows H1/10000:R1:1 H1/15000:NEW:0 H1/20000:R2:2 H1/30000:R3:3 A101:t=1 A102:t=1 H1:t=1 H101:t=1');
        Observer.Expect('last shown', 'line=15000 item=NEW qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.MODR(15000 NEW q=7) T.MOD(15000 NEW q=7)');
        Observer.Expect('close stored', 'rows H1/10000:R1:1 H1/15000:NEW:7 H1/20000:R2:2 H1/30000:R3:3 A101:t=1 A102:t=1 H1:t=1 H101:t=1');
        Observer.Verify();
    end;

    [Test]
    procedure A_Worksheet_R3of4_Both_Row1_UT_Ins_Chg()
    begin
        Initialize(3, true, 'ITEM HOST');
        AddHeads(2, 1);
        RunWorksheetBoth(1, 1, 2, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'L.AGCR(0  q=0 x=0)');
        Observer.Expect('new stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 A101:t=1 A102:t=1 H1:t=1 H101:t=1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW x=) L.INSR(15000 NEW q=0) T.INS(15000 NEW q=0) L.V.end(15000 NEW) H.AGR(t=2 x.t=1) H.AGR(t=1 x.t=2) H.AGR(t=2 x.t=1) H.AGR(t=1 x.t=2) H.AGR(t=1 x.t=1) H.AGR(t=2 x.t=1) H.AGR(t=2 x.t=2) H.AGCR(t=2 x.t=1) L.AGR(15000 NEW q=0 x=0) L.AGR(20000 R2 q=2 x=15000) L.AGR(30000 R3 q=3 x=20000) L.AGR(15000 NEW q=0 x=30000) L.AGR(10000 R1 q=1 x=15000) L.AGR(15000 NEW q=0 x=10000) L.AGR(15000 NEW q=0 x=15000) L.AGCR(15000 NEW q=0 x=15000)');
        Observer.Expect('item stored', 'rows H1/10000:R1:1 H1/15000:NEW:0 H1/20000:R2:2 H1/30000:R3:3 A101:t=1 A102:t=1 H1:t=2 H101:t=1');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'rows H1/10000:R1:1 H1/15000:NEW:0 H1/20000:R2:2 H1/30000:R3:3 A101:t=1 A102:t=1 H1:t=2 H101:t=1');
        Observer.Expect('item shown', 'line=15000 item=NEW qty=0');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', 'L.Q(15000 NEW q=7)');
        Observer.Expect('qty stored', 'rows H1/10000:R1:1 H1/15000:NEW:0 H1/20000:R2:2 H1/30000:R3:3 A101:t=1 A102:t=1 H1:t=2 H101:t=1');
        Observer.Expect('last read ok', 'true');
        Observer.Expect('last read log', '');
        Observer.Expect('last read stored', 'rows H1/10000:R1:1 H1/15000:NEW:0 H1/20000:R2:2 H1/30000:R3:3 A101:t=1 A102:t=1 H1:t=2 H101:t=1');
        Observer.Expect('last shown', 'line=15000 item=NEW qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.MODR(15000 NEW q=7) T.MOD(15000 NEW q=7)');
        Observer.Expect('close stored', 'rows H1/10000:R1:1 H1/15000:NEW:7 H1/20000:R2:2 H1/30000:R3:3 A101:t=1 A102:t=1 H1:t=2 H101:t=1');
        Observer.Verify();
    end;

    [Test]
    procedure A_Worksheet_R3of4_Both_Row1_UF_Ins_Same()
    begin
        Initialize(3, false, 'ITEM');
        AddHeads(2, 1);
        RunWorksheetBoth(1, 1, 2, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'L.AGCR(0  q=0 x=0)');
        Observer.Expect('new stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 A101:t=1 A102:t=1 H1:t=1 H101:t=1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW x=) L.V.end(0 NEW) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGCR(t=1 x.t=1)');
        Observer.Expect('item stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 A101:t=1 A102:t=1 H1:t=1 H101:t=1');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 A101:t=1 A102:t=1 H1:t=1 H101:t=1');
        Observer.Expect('item shown', 'line=0 item=NEW qty=0');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', 'L.Q(0 NEW q=7)');
        Observer.Expect('qty stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 A101:t=1 A102:t=1 H1:t=1 H101:t=1');
        Observer.Expect('last read ok', 'true');
        Observer.Expect('last read log', '');
        Observer.Expect('last read stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 A101:t=1 A102:t=1 H1:t=1 H101:t=1');
        Observer.Expect('last shown', 'line=0 item=NEW qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.INSR(15000 NEW q=7) T.INS(15000 NEW q=7)');
        Observer.Expect('close stored', 'rows H1/10000:R1:1 H1/15000:NEW:7 H1/20000:R2:2 H1/30000:R3:3 A101:t=1 A102:t=1 H1:t=1 H101:t=1');
        Observer.Verify();
    end;

    [Test]
    procedure A_Worksheet_R3of4_Both_Row1_UF_Ins_Chg()
    begin
        Initialize(3, false, 'ITEM HOST');
        AddHeads(2, 1);
        RunWorksheetBoth(1, 1, 2, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'L.AGCR(0  q=0 x=0)');
        Observer.Expect('new stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 A101:t=1 A102:t=1 H1:t=1 H101:t=1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW x=) L.V.end(0 NEW) H.AGR(t=2 x.t=1) H.AGR(t=1 x.t=2) H.AGR(t=2 x.t=1) H.AGR(t=1 x.t=2) H.AGR(t=1 x.t=1) H.AGR(t=2 x.t=1) H.AGR(t=2 x.t=2) H.AGCR(t=2 x.t=1)');
        Observer.Expect('item stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 A101:t=1 A102:t=1 H1:t=2 H101:t=1');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 A101:t=1 A102:t=1 H1:t=2 H101:t=1');
        Observer.Expect('item shown', 'line=0 item=NEW qty=0');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', 'L.Q(0 NEW q=7)');
        Observer.Expect('qty stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 A101:t=1 A102:t=1 H1:t=2 H101:t=1');
        Observer.Expect('last read ok', 'true');
        Observer.Expect('last read log', '');
        Observer.Expect('last read stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 A101:t=1 A102:t=1 H1:t=2 H101:t=1');
        Observer.Expect('last shown', 'line=0 item=NEW qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.INSR(15000 NEW q=7) T.INS(15000 NEW q=7)');
        Observer.Expect('close stored', 'rows H1/10000:R1:1 H1/15000:NEW:7 H1/20000:R2:2 H1/30000:R3:3 A101:t=1 A102:t=1 H1:t=2 H101:t=1');
        Observer.Verify();
    end;

    [Test]
    procedure A_Worksheet_R3of4_Both_Row1_UT_Deny_Same()
    begin
        Initialize(3, true, 'ITEM DENY');
        AddHeads(2, 1);
        RunWorksheetBoth(1, 1, 2, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'L.AGCR(0  q=0 x=0)');
        Observer.Expect('new stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 A101:t=1 A102:t=1 H1:t=1 H101:t=1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW x=) L.INSR(15000 NEW q=0) L.V.end(15000 NEW) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGCR(t=1 x.t=1) L.AGR(20000 R2 q=2 x=0) L.AGR(30000 R3 q=3 x=20000) L.AGR(20000 R2 q=2 x=30000) L.AGR(10000 R1 q=1 x=20000) L.AGR(20000 R2 q=2 x=10000) L.AGR(20000 R2 q=2 x=20000) L.AGCR(20000 R2 q=2 x=15000)');
        Observer.Expect('item stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 A101:t=1 A102:t=1 H1:t=1 H101:t=1');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 A101:t=1 A102:t=1 H1:t=1 H101:t=1');
        Observer.Expect('item shown', 'line=20000 item=R2 qty=2');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', 'L.Q(20000 R2 q=7)');
        Observer.Expect('qty stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 A101:t=1 A102:t=1 H1:t=1 H101:t=1');
        Observer.Expect('last read ok', 'true');
        Observer.Expect('last read log', '');
        Observer.Expect('last read stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 A101:t=1 A102:t=1 H1:t=1 H101:t=1');
        Observer.Expect('last shown', 'line=20000 item=R2 qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.MODR(20000 R2 q=7) T.MOD(20000 R2 q=7)');
        Observer.Expect('close stored', 'rows H1/10000:R1:1 H1/20000:R2:7 H1/30000:R3:3 A101:t=1 A102:t=1 H1:t=1 H101:t=1');
        Observer.Verify();
    end;

    [Test]
    procedure A_Worksheet_R3of4_Both_Row1_UT_Deny_Chg()
    begin
        Initialize(3, true, 'ITEM HOST DENY');
        AddHeads(2, 1);
        RunWorksheetBoth(1, 1, 2, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'L.AGCR(0  q=0 x=0)');
        Observer.Expect('new stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 A101:t=1 A102:t=1 H1:t=1 H101:t=1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW x=) L.INSR(15000 NEW q=0) L.V.end(15000 NEW) H.AGR(t=2 x.t=1) H.AGR(t=1 x.t=2) H.AGR(t=2 x.t=1) H.AGR(t=1 x.t=2) H.AGR(t=1 x.t=1) H.AGR(t=2 x.t=1) H.AGR(t=2 x.t=2) H.AGCR(t=2 x.t=1) L.AGR(20000 R2 q=2 x=0) L.AGR(30000 R3 q=3 x=20000) L.AGR(20000 R2 q=2 x=30000) L.AGR(10000 R1 q=1 x=20000) L.AGR(20000 R2 q=2 x=10000) L.AGR(20000 R2 q=2 x=20000) L.AGCR(20000 R2 q=2 x=15000)');
        Observer.Expect('item stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 A101:t=1 A102:t=1 H1:t=2 H101:t=1');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 A101:t=1 A102:t=1 H1:t=2 H101:t=1');
        Observer.Expect('item shown', 'line=20000 item=R2 qty=2');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', 'L.Q(20000 R2 q=7)');
        Observer.Expect('qty stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 A101:t=1 A102:t=1 H1:t=2 H101:t=1');
        Observer.Expect('last read ok', 'true');
        Observer.Expect('last read log', '');
        Observer.Expect('last read stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 A101:t=1 A102:t=1 H1:t=2 H101:t=1');
        Observer.Expect('last shown', 'line=20000 item=R2 qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.MODR(20000 R2 q=7) T.MOD(20000 R2 q=7)');
        Observer.Expect('close stored', 'rows H1/10000:R1:1 H1/20000:R2:7 H1/30000:R3:3 A101:t=1 A102:t=1 H1:t=2 H101:t=1');
        Observer.Verify();
    end;

    [Test]
    procedure A_Worksheet_R3of4_Both_Empty_UT_Ins_Same()
    begin
        Initialize(0, true, 'ITEM');
        AddHeads(2, 1);
        RunWorksheetBoth(1, 1, 2, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'L.AGCR(0  q=0 x=0)');
        Observer.Expect('new stored', 'rows A101:t=1 A102:t=1 H1:t=1 H101:t=1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW x=) L.INSR(20000 NEW q=0) T.INS(20000 NEW q=0) L.V.end(20000 NEW) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGCR(t=1 x.t=1) L.AGR(20000 NEW q=0 x=0) L.AGR(20000 NEW q=0 x=20000) L.AGCR(20000 NEW q=0 x=20000)');
        Observer.Expect('item stored', 'rows H1/20000:NEW:0 A101:t=1 A102:t=1 H1:t=1 H101:t=1');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'rows H1/20000:NEW:0 A101:t=1 A102:t=1 H1:t=1 H101:t=1');
        Observer.Expect('item shown', 'line=20000 item=NEW qty=0');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', 'L.Q(20000 NEW q=7)');
        Observer.Expect('qty stored', 'rows H1/20000:NEW:0 A101:t=1 A102:t=1 H1:t=1 H101:t=1');
        Observer.Expect('last read ok', 'true');
        Observer.Expect('last read log', '');
        Observer.Expect('last read stored', 'rows H1/20000:NEW:0 A101:t=1 A102:t=1 H1:t=1 H101:t=1');
        Observer.Expect('last shown', 'line=20000 item=NEW qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.MODR(20000 NEW q=7) T.MOD(20000 NEW q=7)');
        Observer.Expect('close stored', 'rows H1/20000:NEW:7 A101:t=1 A102:t=1 H1:t=1 H101:t=1');
        Observer.Verify();
    end;

    [Test]
    procedure A_Worksheet_R3of4_Both_Empty_UT_Ins_Chg()
    begin
        Initialize(0, true, 'ITEM HOST');
        AddHeads(2, 1);
        RunWorksheetBoth(1, 1, 2, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'L.AGCR(0  q=0 x=0)');
        Observer.Expect('new stored', 'rows A101:t=1 A102:t=1 H1:t=1 H101:t=1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW x=) L.INSR(20000 NEW q=0) T.INS(20000 NEW q=0) L.V.end(20000 NEW) H.AGR(t=2 x.t=1) H.AGR(t=1 x.t=2) H.AGR(t=2 x.t=1) H.AGR(t=1 x.t=2) H.AGR(t=1 x.t=1) H.AGR(t=2 x.t=1) H.AGR(t=2 x.t=2) H.AGCR(t=2 x.t=1) L.AGR(20000 NEW q=0 x=0) L.AGR(20000 NEW q=0 x=20000) L.AGCR(20000 NEW q=0 x=20000)');
        Observer.Expect('item stored', 'rows H1/20000:NEW:0 A101:t=1 A102:t=1 H1:t=2 H101:t=1');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'rows H1/20000:NEW:0 A101:t=1 A102:t=1 H1:t=2 H101:t=1');
        Observer.Expect('item shown', 'line=20000 item=NEW qty=0');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', 'L.Q(20000 NEW q=7)');
        Observer.Expect('qty stored', 'rows H1/20000:NEW:0 A101:t=1 A102:t=1 H1:t=2 H101:t=1');
        Observer.Expect('last read ok', 'true');
        Observer.Expect('last read log', '');
        Observer.Expect('last read stored', 'rows H1/20000:NEW:0 A101:t=1 A102:t=1 H1:t=2 H101:t=1');
        Observer.Expect('last shown', 'line=20000 item=NEW qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.MODR(20000 NEW q=7) T.MOD(20000 NEW q=7)');
        Observer.Expect('close stored', 'rows H1/20000:NEW:7 A101:t=1 A102:t=1 H1:t=2 H101:t=1');
        Observer.Verify();
    end;

    [Test]
    procedure A_Worksheet_R3of4_Both_Empty_UF_Ins_Same()
    begin
        Initialize(0, false, 'ITEM');
        AddHeads(2, 1);
        RunWorksheetBoth(1, 1, 2, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'L.AGCR(0  q=0 x=0)');
        Observer.Expect('new stored', 'rows A101:t=1 A102:t=1 H1:t=1 H101:t=1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW x=) L.V.end(0 NEW) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGCR(t=1 x.t=1)');
        Observer.Expect('item stored', 'rows A101:t=1 A102:t=1 H1:t=1 H101:t=1');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'rows A101:t=1 A102:t=1 H1:t=1 H101:t=1');
        Observer.Expect('item shown', 'line=0 item=NEW qty=0');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', 'L.Q(0 NEW q=7)');
        Observer.Expect('qty stored', 'rows A101:t=1 A102:t=1 H1:t=1 H101:t=1');
        Observer.Expect('last read ok', 'true');
        Observer.Expect('last read log', '');
        Observer.Expect('last read stored', 'rows A101:t=1 A102:t=1 H1:t=1 H101:t=1');
        Observer.Expect('last shown', 'line=0 item=NEW qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.INSR(20000 NEW q=7) T.INS(20000 NEW q=7)');
        Observer.Expect('close stored', 'rows H1/20000:NEW:7 A101:t=1 A102:t=1 H1:t=1 H101:t=1');
        Observer.Verify();
    end;

    [Test]
    procedure A_Worksheet_R3of4_Both_Empty_UF_Ins_Chg()
    begin
        Initialize(0, false, 'ITEM HOST');
        AddHeads(2, 1);
        RunWorksheetBoth(1, 1, 2, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'L.AGCR(0  q=0 x=0)');
        Observer.Expect('new stored', 'rows A101:t=1 A102:t=1 H1:t=1 H101:t=1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW x=) L.V.end(0 NEW) H.AGR(t=2 x.t=1) H.AGR(t=1 x.t=2) H.AGR(t=2 x.t=1) H.AGR(t=1 x.t=2) H.AGR(t=1 x.t=1) H.AGR(t=2 x.t=1) H.AGR(t=2 x.t=2) H.AGCR(t=2 x.t=1)');
        Observer.Expect('item stored', 'rows A101:t=1 A102:t=1 H1:t=2 H101:t=1');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'rows A101:t=1 A102:t=1 H1:t=2 H101:t=1');
        Observer.Expect('item shown', 'line=0 item=NEW qty=0');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', 'L.Q(0 NEW q=7)');
        Observer.Expect('qty stored', 'rows A101:t=1 A102:t=1 H1:t=2 H101:t=1');
        Observer.Expect('last read ok', 'true');
        Observer.Expect('last read log', '');
        Observer.Expect('last read stored', 'rows A101:t=1 A102:t=1 H1:t=2 H101:t=1');
        Observer.Expect('last shown', 'line=0 item=NEW qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.INSR(20000 NEW q=7) T.INS(20000 NEW q=7)');
        Observer.Expect('close stored', 'rows H1/20000:NEW:7 A101:t=1 A102:t=1 H1:t=2 H101:t=1');
        Observer.Verify();
    end;

    [Test]
    procedure A_Worksheet_R3of4_Both_Empty_UT_Deny_Same()
    begin
        Initialize(0, true, 'ITEM DENY');
        AddHeads(2, 1);
        RunWorksheetBoth(1, 1, 2, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'L.AGCR(0  q=0 x=0)');
        Observer.Expect('new stored', 'rows A101:t=1 A102:t=1 H1:t=1 H101:t=1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW x=) L.INSR(20000 NEW q=0) L.V.end(20000 NEW) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGCR(t=1 x.t=1) L.AGCR(0  q=0 x=0) L.AGCR(0  q=0 x=0) L.AGCR(0  q=0 x=0)');
        Observer.Expect('item stored', 'rows A101:t=1 A102:t=1 H1:t=1 H101:t=1');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'rows A101:t=1 A102:t=1 H1:t=1 H101:t=1');
        Observer.Expect('item shown', 'line=0 item= qty=0');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', 'L.Q(0  q=7)');
        Observer.Expect('qty stored', 'rows A101:t=1 A102:t=1 H1:t=1 H101:t=1');
        Observer.Expect('last read ok', 'true');
        Observer.Expect('last read log', '');
        Observer.Expect('last read stored', 'rows A101:t=1 A102:t=1 H1:t=1 H101:t=1');
        Observer.Expect('last shown', 'line=0 item= qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.INSR(10000  q=7)');
        Observer.Expect('close stored', 'rows A101:t=1 A102:t=1 H1:t=1 H101:t=1');
        Observer.Verify();
    end;

    [Test]
    procedure A_Worksheet_R3of4_Both_Empty_UT_Deny_Chg()
    begin
        Initialize(0, true, 'ITEM HOST DENY');
        AddHeads(2, 1);
        RunWorksheetBoth(1, 1, 2, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'L.AGCR(0  q=0 x=0)');
        Observer.Expect('new stored', 'rows A101:t=1 A102:t=1 H1:t=1 H101:t=1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW x=) L.INSR(20000 NEW q=0) L.V.end(20000 NEW) H.AGR(t=2 x.t=1) H.AGR(t=1 x.t=2) H.AGR(t=2 x.t=1) H.AGR(t=1 x.t=2) H.AGR(t=1 x.t=1) H.AGR(t=2 x.t=1) H.AGR(t=2 x.t=2) H.AGCR(t=2 x.t=1) L.AGCR(0  q=0 x=0) L.AGCR(0  q=0 x=0) L.AGCR(0  q=0 x=0)');
        Observer.Expect('item stored', 'rows A101:t=1 A102:t=1 H1:t=2 H101:t=1');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'rows A101:t=1 A102:t=1 H1:t=2 H101:t=1');
        Observer.Expect('item shown', 'line=0 item= qty=0');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', 'L.Q(0  q=7)');
        Observer.Expect('qty stored', 'rows A101:t=1 A102:t=1 H1:t=2 H101:t=1');
        Observer.Expect('last read ok', 'true');
        Observer.Expect('last read log', '');
        Observer.Expect('last read stored', 'rows A101:t=1 A102:t=1 H1:t=2 H101:t=1');
        Observer.Expect('last shown', 'line=0 item= qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.INSR(10000  q=7)');
        Observer.Expect('close stored', 'rows A101:t=1 A102:t=1 H1:t=2 H101:t=1');
        Observer.Verify();
    end;

    [Test]
    procedure A_Worksheet_R2of2_Both_Row1_UT_Ins_Same()
    begin
        Initialize(3, true, 'ITEM');
        AddHeads(1, 0);
        RunWorksheetBoth(1, 1, 2, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'L.AGCR(0  q=0 x=0)');
        Observer.Expect('new stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 A101:t=1 H1:t=1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW x=) L.INSR(15000 NEW q=0) T.INS(15000 NEW q=0) L.V.end(15000 NEW) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGCR(t=1 x.t=1) L.AGR(15000 NEW q=0 x=0) L.AGR(20000 R2 q=2 x=15000) L.AGR(30000 R3 q=3 x=20000) L.AGR(15000 NEW q=0 x=30000) L.AGR(10000 R1 q=1 x=15000) L.AGR(15000 NEW q=0 x=10000) L.AGR(15000 NEW q=0 x=15000) L.AGCR(15000 NEW q=0 x=15000)');
        Observer.Expect('item stored', 'rows H1/10000:R1:1 H1/15000:NEW:0 H1/20000:R2:2 H1/30000:R3:3 A101:t=1 H1:t=1');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'rows H1/10000:R1:1 H1/15000:NEW:0 H1/20000:R2:2 H1/30000:R3:3 A101:t=1 H1:t=1');
        Observer.Expect('item shown', 'line=15000 item=NEW qty=0');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', 'L.Q(15000 NEW q=7)');
        Observer.Expect('qty stored', 'rows H1/10000:R1:1 H1/15000:NEW:0 H1/20000:R2:2 H1/30000:R3:3 A101:t=1 H1:t=1');
        Observer.Expect('last read ok', 'true');
        Observer.Expect('last read log', '');
        Observer.Expect('last read stored', 'rows H1/10000:R1:1 H1/15000:NEW:0 H1/20000:R2:2 H1/30000:R3:3 A101:t=1 H1:t=1');
        Observer.Expect('last shown', 'line=15000 item=NEW qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.MODR(15000 NEW q=7) T.MOD(15000 NEW q=7)');
        Observer.Expect('close stored', 'rows H1/10000:R1:1 H1/15000:NEW:7 H1/20000:R2:2 H1/30000:R3:3 A101:t=1 H1:t=1');
        Observer.Verify();
    end;

    [Test]
    procedure A_Worksheet_R2of2_Both_Row1_UT_Ins_Chg()
    begin
        Initialize(3, true, 'ITEM HOST');
        AddHeads(1, 0);
        RunWorksheetBoth(1, 1, 2, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'L.AGCR(0  q=0 x=0)');
        Observer.Expect('new stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 A101:t=1 H1:t=1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW x=) L.INSR(15000 NEW q=0) T.INS(15000 NEW q=0) L.V.end(15000 NEW) H.AGR(t=2 x.t=1) H.AGR(t=1 x.t=2) H.AGR(t=2 x.t=1) H.AGR(t=2 x.t=2) H.AGCR(t=2 x.t=1) L.AGR(15000 NEW q=0 x=0) L.AGR(20000 R2 q=2 x=15000) L.AGR(30000 R3 q=3 x=20000) L.AGR(15000 NEW q=0 x=30000) L.AGR(10000 R1 q=1 x=15000) L.AGR(15000 NEW q=0 x=10000) L.AGR(15000 NEW q=0 x=15000) L.AGCR(15000 NEW q=0 x=15000)');
        Observer.Expect('item stored', 'rows H1/10000:R1:1 H1/15000:NEW:0 H1/20000:R2:2 H1/30000:R3:3 A101:t=1 H1:t=2');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'rows H1/10000:R1:1 H1/15000:NEW:0 H1/20000:R2:2 H1/30000:R3:3 A101:t=1 H1:t=2');
        Observer.Expect('item shown', 'line=15000 item=NEW qty=0');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', 'L.Q(15000 NEW q=7)');
        Observer.Expect('qty stored', 'rows H1/10000:R1:1 H1/15000:NEW:0 H1/20000:R2:2 H1/30000:R3:3 A101:t=1 H1:t=2');
        Observer.Expect('last read ok', 'true');
        Observer.Expect('last read log', '');
        Observer.Expect('last read stored', 'rows H1/10000:R1:1 H1/15000:NEW:0 H1/20000:R2:2 H1/30000:R3:3 A101:t=1 H1:t=2');
        Observer.Expect('last shown', 'line=15000 item=NEW qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.MODR(15000 NEW q=7) T.MOD(15000 NEW q=7)');
        Observer.Expect('close stored', 'rows H1/10000:R1:1 H1/15000:NEW:7 H1/20000:R2:2 H1/30000:R3:3 A101:t=1 H1:t=2');
        Observer.Verify();
    end;

    [Test]
    procedure A_Worksheet_R2of2_Both_Row1_UF_Ins_Same()
    begin
        Initialize(3, false, 'ITEM');
        AddHeads(1, 0);
        RunWorksheetBoth(1, 1, 2, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'L.AGCR(0  q=0 x=0)');
        Observer.Expect('new stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 A101:t=1 H1:t=1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW x=) L.V.end(0 NEW) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGCR(t=1 x.t=1)');
        Observer.Expect('item stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 A101:t=1 H1:t=1');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 A101:t=1 H1:t=1');
        Observer.Expect('item shown', 'line=0 item=NEW qty=0');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', 'L.Q(0 NEW q=7)');
        Observer.Expect('qty stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 A101:t=1 H1:t=1');
        Observer.Expect('last read ok', 'true');
        Observer.Expect('last read log', '');
        Observer.Expect('last read stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 A101:t=1 H1:t=1');
        Observer.Expect('last shown', 'line=0 item=NEW qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.INSR(15000 NEW q=7) T.INS(15000 NEW q=7)');
        Observer.Expect('close stored', 'rows H1/10000:R1:1 H1/15000:NEW:7 H1/20000:R2:2 H1/30000:R3:3 A101:t=1 H1:t=1');
        Observer.Verify();
    end;

    [Test]
    procedure A_Worksheet_R2of2_Both_Row1_UF_Ins_Chg()
    begin
        Initialize(3, false, 'ITEM HOST');
        AddHeads(1, 0);
        RunWorksheetBoth(1, 1, 2, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'L.AGCR(0  q=0 x=0)');
        Observer.Expect('new stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 A101:t=1 H1:t=1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW x=) L.V.end(0 NEW) H.AGR(t=2 x.t=1) H.AGR(t=1 x.t=2) H.AGR(t=2 x.t=1) H.AGR(t=2 x.t=2) H.AGCR(t=2 x.t=1)');
        Observer.Expect('item stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 A101:t=1 H1:t=2');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 A101:t=1 H1:t=2');
        Observer.Expect('item shown', 'line=0 item=NEW qty=0');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', 'L.Q(0 NEW q=7)');
        Observer.Expect('qty stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 A101:t=1 H1:t=2');
        Observer.Expect('last read ok', 'true');
        Observer.Expect('last read log', '');
        Observer.Expect('last read stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 A101:t=1 H1:t=2');
        Observer.Expect('last shown', 'line=0 item=NEW qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.INSR(15000 NEW q=7) T.INS(15000 NEW q=7)');
        Observer.Expect('close stored', 'rows H1/10000:R1:1 H1/15000:NEW:7 H1/20000:R2:2 H1/30000:R3:3 A101:t=1 H1:t=2');
        Observer.Verify();
    end;

    [Test]
    procedure A_Worksheet_R2of2_Both_Row1_UT_Deny_Same()
    begin
        Initialize(3, true, 'ITEM DENY');
        AddHeads(1, 0);
        RunWorksheetBoth(1, 1, 2, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'L.AGCR(0  q=0 x=0)');
        Observer.Expect('new stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 A101:t=1 H1:t=1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW x=) L.INSR(15000 NEW q=0) L.V.end(15000 NEW) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGCR(t=1 x.t=1) L.AGR(20000 R2 q=2 x=0) L.AGR(30000 R3 q=3 x=20000) L.AGR(20000 R2 q=2 x=30000) L.AGR(10000 R1 q=1 x=20000) L.AGR(20000 R2 q=2 x=10000) L.AGR(20000 R2 q=2 x=20000) L.AGCR(20000 R2 q=2 x=15000)');
        Observer.Expect('item stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 A101:t=1 H1:t=1');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 A101:t=1 H1:t=1');
        Observer.Expect('item shown', 'line=20000 item=R2 qty=2');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', 'L.Q(20000 R2 q=7)');
        Observer.Expect('qty stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 A101:t=1 H1:t=1');
        Observer.Expect('last read ok', 'true');
        Observer.Expect('last read log', '');
        Observer.Expect('last read stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 A101:t=1 H1:t=1');
        Observer.Expect('last shown', 'line=20000 item=R2 qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.MODR(20000 R2 q=7) T.MOD(20000 R2 q=7)');
        Observer.Expect('close stored', 'rows H1/10000:R1:1 H1/20000:R2:7 H1/30000:R3:3 A101:t=1 H1:t=1');
        Observer.Verify();
    end;

    [Test]
    procedure A_Worksheet_R2of2_Both_Row1_UT_Deny_Chg()
    begin
        Initialize(3, true, 'ITEM HOST DENY');
        AddHeads(1, 0);
        RunWorksheetBoth(1, 1, 2, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'L.AGCR(0  q=0 x=0)');
        Observer.Expect('new stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 A101:t=1 H1:t=1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW x=) L.INSR(15000 NEW q=0) L.V.end(15000 NEW) H.AGR(t=2 x.t=1) H.AGR(t=1 x.t=2) H.AGR(t=2 x.t=1) H.AGR(t=2 x.t=2) H.AGCR(t=2 x.t=1) L.AGR(20000 R2 q=2 x=0) L.AGR(30000 R3 q=3 x=20000) L.AGR(20000 R2 q=2 x=30000) L.AGR(10000 R1 q=1 x=20000) L.AGR(20000 R2 q=2 x=10000) L.AGR(20000 R2 q=2 x=20000) L.AGCR(20000 R2 q=2 x=15000)');
        Observer.Expect('item stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 A101:t=1 H1:t=2');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 A101:t=1 H1:t=2');
        Observer.Expect('item shown', 'line=20000 item=R2 qty=2');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', 'L.Q(20000 R2 q=7)');
        Observer.Expect('qty stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 A101:t=1 H1:t=2');
        Observer.Expect('last read ok', 'true');
        Observer.Expect('last read log', '');
        Observer.Expect('last read stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 A101:t=1 H1:t=2');
        Observer.Expect('last shown', 'line=20000 item=R2 qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.MODR(20000 R2 q=7) T.MOD(20000 R2 q=7)');
        Observer.Expect('close stored', 'rows H1/10000:R1:1 H1/20000:R2:7 H1/30000:R3:3 A101:t=1 H1:t=2');
        Observer.Verify();
    end;

    [Test]
    procedure A_Worksheet_R31of45_Both_Row1_UT_Ins_Same()
    begin
        Initialize(3, true, 'ITEM');
        AddHeads(30, 14);
        RunWorksheetBoth(1, 1, 2, false, false);
        IgnoreAfterItemRead();
        Observer.Ignore('item read log');
        Observer.Ignore('item read stored');
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'L.AGCR(0  q=0 x=0)');
        Observer.Expect('new stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 A101:t=1 A102:t=1 A103:t=1 A104:t=1 A105:t=1 A106:t=1 A107:t=1 A108:t=1 A109:t=1 A110:t=1 A111:t=1 A112:t=1 A113:t=1 A114:t=1 A115:t=1 A116:t=1 A117:t=1 A118:t=1 A119:t=1 A120:t=1 A121:t=1 A122:t=1 A123:t=1 A124:t=1 A125:t=1 A126:t=1 A127:t=1 A128:t=1 A129:t=1 A130:t=1 H1:t=1 H101:t=1 H102:t=1 H103:t=1 H104:t=1 H105:t=1 H106:t=1 H107:t=1 H108:t=1 H109:t=1 H110:t=1 H111:t=1 H112:t=1 H113:t=1 H114:t=1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW x=) L.INSR(15000 NEW q=0) T.INS(15000 NEW q=0) L.V.end(15000 NEW) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGCR(t=1 x.t=1) L.AGR(15000 NEW q=0 x=0) L.AGR(20000 R2 q=2 x=15000) L.AGR(30000 R3 q=3 x=20000) L.AGR(15000 NEW q=0 x=30000) L.AGR(10000 R1 q=1 x=15000) L.AGR(15000 NEW q=0 x=10000) L.AGR(15000 NEW q=0 x=15000) L.AGCR(15000 NEW q=0 x=15000)');
        Observer.Expect('item stored', 'rows H1/10000:R1:1 H1/15000:NEW:0 H1/20000:R2:2 H1/30000:R3:3 A101:t=1 A102:t=1 A103:t=1 A104:t=1 A105:t=1 A106:t=1 A107:t=1 A108:t=1 A109:t=1 A110:t=1 A111:t=1 A112:t=1 A113:t=1 A114:t=1 A115:t=1 A116:t=1 A117:t=1 A118:t=1 A119:t=1 A120:t=1 A121:t=1 A122:t=1 A123:t=1 A124:t=1 A125:t=1 A126:t=1 A127:t=1 A128:t=1 A129:t=1 A130:t=1 H1:t=1 H101:t=1 H102:t=1 H103:t=1 H104:t=1 H105:t=1 H106:t=1 H107:t=1 H108:t=1 H109:t=1 H110:t=1 H111:t=1 H112:t=1 H113:t=1 H114:t=1');
        Observer.Expect('item read ok', 'true');
        Observer.Verify();
    end;

    [Test]
    procedure A_Worksheet_R31of45_Both_Row1_UT_Ins_Chg()
    begin
        Initialize(3, true, 'ITEM HOST');
        AddHeads(30, 14);
        RunWorksheetBoth(1, 1, 2, false, false);
        IgnoreAfterItemRead();
        Observer.Ignore('item read log');
        Observer.Ignore('item read stored');
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'L.AGCR(0  q=0 x=0)');
        Observer.Expect('new stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 A101:t=1 A102:t=1 A103:t=1 A104:t=1 A105:t=1 A106:t=1 A107:t=1 A108:t=1 A109:t=1 A110:t=1 A111:t=1 A112:t=1 A113:t=1 A114:t=1 A115:t=1 A116:t=1 A117:t=1 A118:t=1 A119:t=1 A120:t=1 A121:t=1 A122:t=1 A123:t=1 A124:t=1 A125:t=1 A126:t=1 A127:t=1 A128:t=1 A129:t=1 A130:t=1 H1:t=1 H101:t=1 H102:t=1 H103:t=1 H104:t=1 H105:t=1 H106:t=1 H107:t=1 H108:t=1 H109:t=1 H110:t=1 H111:t=1 H112:t=1 H113:t=1 H114:t=1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW x=) L.INSR(15000 NEW q=0) T.INS(15000 NEW q=0) L.V.end(15000 NEW) H.AGR(t=2 x.t=1) H.AGR(t=1 x.t=2) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=2 x.t=1) H.AGR(t=1 x.t=2) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=2 x.t=1) H.AGR(t=2 x.t=2) H.AGCR(t=2 x.t=1) L.AGR(15000 NEW q=0 x=0) L.AGR(20000 R2 q=2 x=15000) L.AGR(30000 R3 q=3 x=20000) L.AGR(15000 NEW q=0 x=30000) L.AGR(10000 R1 q=1 x=15000) L.AGR(15000 NEW q=0 x=10000) L.AGR(15000 NEW q=0 x=15000) L.AGCR(15000 NEW q=0 x=15000)');
        Observer.Expect('item stored', 'rows H1/10000:R1:1 H1/15000:NEW:0 H1/20000:R2:2 H1/30000:R3:3 A101:t=1 A102:t=1 A103:t=1 A104:t=1 A105:t=1 A106:t=1 A107:t=1 A108:t=1 A109:t=1 A110:t=1 A111:t=1 A112:t=1 A113:t=1 A114:t=1 A115:t=1 A116:t=1 A117:t=1 A118:t=1 A119:t=1 A120:t=1 A121:t=1 A122:t=1 A123:t=1 A124:t=1 A125:t=1 A126:t=1 A127:t=1 A128:t=1 A129:t=1 A130:t=1 H1:t=2 H101:t=1 H102:t=1 H103:t=1 H104:t=1 H105:t=1 H106:t=1 H107:t=1 H108:t=1 H109:t=1 H110:t=1 H111:t=1 H112:t=1 H113:t=1 H114:t=1');
        Observer.Expect('item read ok', 'true');
        Observer.Verify();
    end;

    [Test]
    procedure A_Worksheet_R31of45_Both_Row1_UF_Ins_Same()
    begin
        Initialize(3, false, 'ITEM');
        AddHeads(30, 14);
        RunWorksheetBoth(1, 1, 2, false, false);
        IgnoreAfterItemRead();
        Observer.Ignore('item read stored');
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'L.AGCR(0  q=0 x=0)');
        Observer.Expect('new stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 A101:t=1 A102:t=1 A103:t=1 A104:t=1 A105:t=1 A106:t=1 A107:t=1 A108:t=1 A109:t=1 A110:t=1 A111:t=1 A112:t=1 A113:t=1 A114:t=1 A115:t=1 A116:t=1 A117:t=1 A118:t=1 A119:t=1 A120:t=1 A121:t=1 A122:t=1 A123:t=1 A124:t=1 A125:t=1 A126:t=1 A127:t=1 A128:t=1 A129:t=1 A130:t=1 H1:t=1 H101:t=1 H102:t=1 H103:t=1 H104:t=1 H105:t=1 H106:t=1 H107:t=1 H108:t=1 H109:t=1 H110:t=1 H111:t=1 H112:t=1 H113:t=1 H114:t=1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW x=) L.V.end(0 NEW) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGCR(t=1 x.t=1)');
        Observer.Expect('item stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 A101:t=1 A102:t=1 A103:t=1 A104:t=1 A105:t=1 A106:t=1 A107:t=1 A108:t=1 A109:t=1 A110:t=1 A111:t=1 A112:t=1 A113:t=1 A114:t=1 A115:t=1 A116:t=1 A117:t=1 A118:t=1 A119:t=1 A120:t=1 A121:t=1 A122:t=1 A123:t=1 A124:t=1 A125:t=1 A126:t=1 A127:t=1 A128:t=1 A129:t=1 A130:t=1 H1:t=1 H101:t=1 H102:t=1 H103:t=1 H104:t=1 H105:t=1 H106:t=1 H107:t=1 H108:t=1 H109:t=1 H110:t=1 H111:t=1 H112:t=1 H113:t=1 H114:t=1');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Verify();
    end;

    [Test]
    procedure A_Worksheet_R31of45_Both_Row1_UF_Ins_Chg()
    begin
        Initialize(3, false, 'ITEM HOST');
        AddHeads(30, 14);
        RunWorksheetBoth(1, 1, 2, false, false);
        IgnoreAfterItemRead();
        Observer.Ignore('item read stored');
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'L.AGCR(0  q=0 x=0)');
        Observer.Expect('new stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 A101:t=1 A102:t=1 A103:t=1 A104:t=1 A105:t=1 A106:t=1 A107:t=1 A108:t=1 A109:t=1 A110:t=1 A111:t=1 A112:t=1 A113:t=1 A114:t=1 A115:t=1 A116:t=1 A117:t=1 A118:t=1 A119:t=1 A120:t=1 A121:t=1 A122:t=1 A123:t=1 A124:t=1 A125:t=1 A126:t=1 A127:t=1 A128:t=1 A129:t=1 A130:t=1 H1:t=1 H101:t=1 H102:t=1 H103:t=1 H104:t=1 H105:t=1 H106:t=1 H107:t=1 H108:t=1 H109:t=1 H110:t=1 H111:t=1 H112:t=1 H113:t=1 H114:t=1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW x=) L.V.end(0 NEW) H.AGR(t=2 x.t=1) H.AGR(t=1 x.t=2) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=2 x.t=1) H.AGR(t=1 x.t=2) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=2 x.t=1) H.AGR(t=2 x.t=2) H.AGCR(t=2 x.t=1)');
        Observer.Expect('item stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 A101:t=1 A102:t=1 A103:t=1 A104:t=1 A105:t=1 A106:t=1 A107:t=1 A108:t=1 A109:t=1 A110:t=1 A111:t=1 A112:t=1 A113:t=1 A114:t=1 A115:t=1 A116:t=1 A117:t=1 A118:t=1 A119:t=1 A120:t=1 A121:t=1 A122:t=1 A123:t=1 A124:t=1 A125:t=1 A126:t=1 A127:t=1 A128:t=1 A129:t=1 A130:t=1 H1:t=2 H101:t=1 H102:t=1 H103:t=1 H104:t=1 H105:t=1 H106:t=1 H107:t=1 H108:t=1 H109:t=1 H110:t=1 H111:t=1 H112:t=1 H113:t=1 H114:t=1');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Verify();
    end;

    [Test]
    procedure A_Worksheet_R31of45_Both_Row1_UT_Deny_Same()
    begin
        Initialize(3, true, 'ITEM DENY');
        AddHeads(30, 14);
        RunWorksheetBoth(1, 1, 2, false, false);
        IgnoreAfterItemRead();
        Observer.Ignore('item read stored');
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'L.AGCR(0  q=0 x=0)');
        Observer.Expect('new stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 A101:t=1 A102:t=1 A103:t=1 A104:t=1 A105:t=1 A106:t=1 A107:t=1 A108:t=1 A109:t=1 A110:t=1 A111:t=1 A112:t=1 A113:t=1 A114:t=1 A115:t=1 A116:t=1 A117:t=1 A118:t=1 A119:t=1 A120:t=1 A121:t=1 A122:t=1 A123:t=1 A124:t=1 A125:t=1 A126:t=1 A127:t=1 A128:t=1 A129:t=1 A130:t=1 H1:t=1 H101:t=1 H102:t=1 H103:t=1 H104:t=1 H105:t=1 H106:t=1 H107:t=1 H108:t=1 H109:t=1 H110:t=1 H111:t=1 H112:t=1 H113:t=1 H114:t=1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW x=) L.INSR(15000 NEW q=0) L.V.end(15000 NEW) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGCR(t=1 x.t=1) L.AGR(20000 R2 q=2 x=0) L.AGR(30000 R3 q=3 x=20000) L.AGR(20000 R2 q=2 x=30000) L.AGR(10000 R1 q=1 x=20000) L.AGR(20000 R2 q=2 x=10000) L.AGR(20000 R2 q=2 x=20000) L.AGCR(20000 R2 q=2 x=15000)');
        Observer.Expect('item stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 A101:t=1 A102:t=1 A103:t=1 A104:t=1 A105:t=1 A106:t=1 A107:t=1 A108:t=1 A109:t=1 A110:t=1 A111:t=1 A112:t=1 A113:t=1 A114:t=1 A115:t=1 A116:t=1 A117:t=1 A118:t=1 A119:t=1 A120:t=1 A121:t=1 A122:t=1 A123:t=1 A124:t=1 A125:t=1 A126:t=1 A127:t=1 A128:t=1 A129:t=1 A130:t=1 H1:t=1 H101:t=1 H102:t=1 H103:t=1 H104:t=1 H105:t=1 H106:t=1 H107:t=1 H108:t=1 H109:t=1 H110:t=1 H111:t=1 H112:t=1 H113:t=1 H114:t=1');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Verify();
    end;

    [Test]
    procedure A_Worksheet_R31of45_Both_Row1_UT_Deny_Chg()
    begin
        Initialize(3, true, 'ITEM HOST DENY');
        AddHeads(30, 14);
        RunWorksheetBoth(1, 1, 2, false, false);
        IgnoreAfterItemRead();
        Observer.Ignore('item read stored');
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'L.AGCR(0  q=0 x=0)');
        Observer.Expect('new stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 A101:t=1 A102:t=1 A103:t=1 A104:t=1 A105:t=1 A106:t=1 A107:t=1 A108:t=1 A109:t=1 A110:t=1 A111:t=1 A112:t=1 A113:t=1 A114:t=1 A115:t=1 A116:t=1 A117:t=1 A118:t=1 A119:t=1 A120:t=1 A121:t=1 A122:t=1 A123:t=1 A124:t=1 A125:t=1 A126:t=1 A127:t=1 A128:t=1 A129:t=1 A130:t=1 H1:t=1 H101:t=1 H102:t=1 H103:t=1 H104:t=1 H105:t=1 H106:t=1 H107:t=1 H108:t=1 H109:t=1 H110:t=1 H111:t=1 H112:t=1 H113:t=1 H114:t=1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW x=) L.INSR(15000 NEW q=0) L.V.end(15000 NEW) H.AGR(t=2 x.t=1) H.AGR(t=1 x.t=2) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=2 x.t=1) H.AGR(t=1 x.t=2) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=1 x.t=1) H.AGR(t=2 x.t=1) H.AGR(t=2 x.t=2) H.AGCR(t=2 x.t=1) L.AGR(20000 R2 q=2 x=0) L.AGR(30000 R3 q=3 x=20000) L.AGR(20000 R2 q=2 x=30000) L.AGR(10000 R1 q=1 x=20000) L.AGR(20000 R2 q=2 x=10000) L.AGR(20000 R2 q=2 x=20000) L.AGCR(20000 R2 q=2 x=15000)');
        Observer.Expect('item stored', 'rows H1/10000:R1:1 H1/20000:R2:2 H1/30000:R3:3 A101:t=1 A102:t=1 A103:t=1 A104:t=1 A105:t=1 A106:t=1 A107:t=1 A108:t=1 A109:t=1 A110:t=1 A111:t=1 A112:t=1 A113:t=1 A114:t=1 A115:t=1 A116:t=1 A117:t=1 A118:t=1 A119:t=1 A120:t=1 A121:t=1 A122:t=1 A123:t=1 A124:t=1 A125:t=1 A126:t=1 A127:t=1 A128:t=1 A129:t=1 A130:t=1 H1:t=2 H101:t=1 H102:t=1 H103:t=1 H104:t=1 H105:t=1 H106:t=1 H107:t=1 H108:t=1 H109:t=1 H110:t=1 H111:t=1 H112:t=1 H113:t=1 H114:t=1');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Verify();
    end;
}
