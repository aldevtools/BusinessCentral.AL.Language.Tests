// Scope: in-scope. Fixtures used: Probe Observer (codeunit 69160); own fixtures in NewPartRowMatrixObjects.al and NewPartRowReview2Objects.al.
// BC Documentation: https://learn.microsoft.com/dynamics365/business-central/dev-itpro/developer/methods-auto/page/page-update-method
// Shapes beside the matrix, New() on the new row with two typed values: part triggers on row 2 with a refused insert and a changed
// host row, two host rows, no UpdatePropagation, two list parts without UpdatePropagation.
// Probe: measured on a local Business Central 28.5.
// BC versions: 27, 28, 29

codeunit 57014 "NPX R3 Neighbor Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Log: Codeunit "NPX R2 Log";
        Observer: Codeunit "Probe Observer";

    local procedure Initialize(Rows: Integer; Heads: Integer; SaveArg: Boolean; Flags: Text)
    var
        Head: Record "NPX R2 Head";
        Line: Record "NPX R2 Line";
        i: Integer;
    begin
        Clear(Observer);
        Line.DeleteAll(false);
        Head.DeleteAll(false);
        for i := 1 to Heads do begin
            Head."No." := 'H' + Format(i);
            Head.Total := 1;
            Head.Insert(false);
        end;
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
        Line: Record "NPX R2 Line";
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
    local procedure TryNew9(var Host: TestPage "NPX R3 K TwoParts Card")
    begin
        Host.Lines.New();
    end;

    [TryFunction]
    local procedure TryItem9(var Host: TestPage "NPX R3 K TwoParts Card")
    begin
        Host.Lines.ItemF.SetValue('NEW');
    end;

    [TryFunction]
    local procedure TryQty9(var Host: TestPage "NPX R3 K TwoParts Card")
    begin
        Host.Lines.QtyF.SetValue(7);
    end;

    [TryFunction]
    local procedure TryClose9(var Host: TestPage "NPX R3 K TwoParts Card")
    begin
        Host.Close();
    end;

    [TryFunction]
    local procedure TryNew10(var Host: TestPage "NPX R3 K TwoParts Worksheet")
    begin
        Host.Lines.New();
    end;

    [TryFunction]
    local procedure TryItem10(var Host: TestPage "NPX R3 K TwoParts Worksheet")
    begin
        Host.Lines.ItemF.SetValue('NEW');
    end;

    [TryFunction]
    local procedure TryQty10(var Host: TestPage "NPX R3 K TwoParts Worksheet")
    begin
        Host.Lines.QtyF.SetValue(7);
    end;

    [TryFunction]
    local procedure TryClose10(var Host: TestPage "NPX R3 K TwoParts Worksheet")
    begin
        Host.Close();
    end;

    [TryFunction]
    local procedure TryNew1(var Host: TestPage "NPX R3 B OnNewCard")
    begin
        Host.Lines.New();
    end;

    [TryFunction]
    local procedure TryItem1(var Host: TestPage "NPX R3 B OnNewCard")
    begin
        Host.Lines.ItemF.SetValue('NEW');
    end;

    [TryFunction]
    local procedure TryQty1(var Host: TestPage "NPX R3 B OnNewCard")
    begin
        Host.Lines.QtyF.SetValue(7);
    end;

    [TryFunction]
    local procedure TryClose1(var Host: TestPage "NPX R3 B OnNewCard")
    begin
        Host.Close();
    end;

    [TryFunction]
    local procedure TryNew2(var Host: TestPage "NPX R3 K OnFindRecord")
    begin
        Host.Lines.New();
    end;

    [TryFunction]
    local procedure TryItem2(var Host: TestPage "NPX R3 K OnFindRecord")
    begin
        Host.Lines.ItemF.SetValue('NEW');
    end;

    [TryFunction]
    local procedure TryQty2(var Host: TestPage "NPX R3 K OnFindRecord")
    begin
        Host.Lines.QtyF.SetValue(7);
    end;

    [TryFunction]
    local procedure TryClose2(var Host: TestPage "NPX R3 K OnFindRecord")
    begin
        Host.Close();
    end;

    [TryFunction]
    local procedure TryNew3(var Host: TestPage "NPX R3 K OnNextRecord")
    begin
        Host.Lines.New();
    end;

    [TryFunction]
    local procedure TryItem3(var Host: TestPage "NPX R3 K OnNextRecord")
    begin
        Host.Lines.ItemF.SetValue('NEW');
    end;

    [TryFunction]
    local procedure TryQty3(var Host: TestPage "NPX R3 K OnNextRecord")
    begin
        Host.Lines.QtyF.SetValue(7);
    end;

    [TryFunction]
    local procedure TryClose3(var Host: TestPage "NPX R3 K OnNextRecord")
    begin
        Host.Close();
    end;

    [TryFunction]
    local procedure TryNew4(var Host: TestPage "NPX R3 B NoAGCRCard")
    begin
        Host.Lines.New();
    end;

    [TryFunction]
    local procedure TryItem4(var Host: TestPage "NPX R3 B NoAGCRCard")
    begin
        Host.Lines.ItemF.SetValue('NEW');
    end;

    [TryFunction]
    local procedure TryQty4(var Host: TestPage "NPX R3 B NoAGCRCard")
    begin
        Host.Lines.QtyF.SetValue(7);
    end;

    [TryFunction]
    local procedure TryClose4(var Host: TestPage "NPX R3 B NoAGCRCard")
    begin
        Host.Close();
    end;

    [TryFunction]
    local procedure TryNew6(var Host: TestPage "NPX R3 A WorksheetBoth")
    begin
        Host.Lines.New();
    end;

    [TryFunction]
    local procedure TryItem6(var Host: TestPage "NPX R3 A WorksheetBoth")
    begin
        Host.Lines.ItemF.SetValue('NEW');
    end;

    [TryFunction]
    local procedure TryQty6(var Host: TestPage "NPX R3 A WorksheetBoth")
    begin
        Host.Lines.QtyF.SetValue(7);
    end;

    [TryFunction]
    local procedure TryClose6(var Host: TestPage "NPX R3 A WorksheetBoth")
    begin
        Host.Close();
    end;

    [TryFunction]
    local procedure TryNew7(var Host: TestPage "NPX R3 A ListBoth")
    begin
        Host.Lines.New();
    end;

    [TryFunction]
    local procedure TryItem7(var Host: TestPage "NPX R3 A ListBoth")
    begin
        Host.Lines.ItemF.SetValue('NEW');
    end;

    [TryFunction]
    local procedure TryQty7(var Host: TestPage "NPX R3 A ListBoth")
    begin
        Host.Lines.QtyF.SetValue(7);
    end;

    [TryFunction]
    local procedure TryClose7(var Host: TestPage "NPX R3 A ListBoth")
    begin
        Host.Close();
    end;

    [TryFunction]
    local procedure TryNew8(var Host: TestPage "NPX R3 A CardDef")
    begin
        Host.Lines.New();
    end;

    [TryFunction]
    local procedure TryItem8(var Host: TestPage "NPX R3 A CardDef")
    begin
        Host.Lines.ItemF.SetValue('NEW');
    end;

    [TryFunction]
    local procedure TryQty8(var Host: TestPage "NPX R3 A CardDef")
    begin
        Host.Lines.QtyF.SetValue(7);
    end;

    [TryFunction]
    local procedure TryClose8(var Host: TestPage "NPX R3 A CardDef")
    begin
        Host.Close();
    end;

    [Test]
    procedure OnNewRecord_Denied()
    var
        Host: TestPage "NPX R3 B OnNewCard";
    begin
        Initialize(3, 1, true, 'ITEM,DENY,HOST');
        Host.OpenEdit();
        Host.GoToKey('H1');
        Host.Lines.Next();
        Log.Take();
        ObserveStep('new', TryNew1(Host));
        ObserveStep('item', TryItem1(Host));
        ObserveStep('qty', TryQty1(Host));
        ObserveStep('close', TryClose1(Host));
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'L.NEW(below=true x=30000) L.AGCR(0  q=0 x=0)');
        Observer.Expect('new stored', 'rows 10000:R1:1 20000:R2:2 30000:R3:3');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW x=) L.INSR(25000 NEW q=0) L.V.end(25000 NEW) H.AGR(t=2 x.t=1) H.AGCR(t=2 x.t=1) L.AGR(30000 R3 q=3 x=0) L.AGR(20000 R2 q=2 x=30000) L.AGR(10000 R1 q=1 x=20000) L.AGR(30000 R3 q=3 x=10000) L.AGR(30000 R3 q=3 x=30000) L.AGCR(30000 R3 q=3 x=25000)');
        Observer.Expect('item stored', 'rows 10000:R1:1 20000:R2:2 30000:R3:3');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', 'L.Q(30000 R3 q=7)');
        Observer.Expect('qty stored', 'rows 10000:R1:1 20000:R2:2 30000:R3:3');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.MODR(30000 R3 q=7) T.MOD(30000 R3 q=7)');
        Observer.Expect('close stored', 'rows 10000:R1:1 20000:R2:2 30000:R3:7');
        Observer.Verify();
    end;

    [Test]
    procedure OnFindRecord_Denied()
    var
        Host: TestPage "NPX R3 K OnFindRecord";
    begin
        Initialize(3, 1, true, 'ITEM,DENY,HOST');
        Host.OpenEdit();
        Host.GoToKey('H1');
        Host.Lines.Next();
        Log.Take();
        ObserveStep('new', TryNew2(Host));
        ObserveStep('item', TryItem2(Host));
        ObserveStep('qty', TryQty2(Host));
        ObserveStep('close', TryClose2(Host));
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'L.AGCR(0  q=0 x=0)');
        Observer.Expect('new stored', 'rows 10000:R1:1 20000:R2:2 30000:R3:3');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW x=) L.INSR(25000 NEW q=0) L.V.end(25000 NEW) H.AGR(t=2 x.t=1) H.AGCR(t=2 x.t=1) O.FIND(=>< true 30000) L.AGR(30000 R3 q=3 x=0) L.AGR(20000 R2 q=2 x=30000) L.AGR(10000 R1 q=1 x=20000) L.AGR(30000 R3 q=3 x=10000) O.FIND(= true 30000) L.AGR(30000 R3 q=3 x=30000) L.AGCR(30000 R3 q=3 x=25000)');
        Observer.Expect('item stored', 'rows 10000:R1:1 20000:R2:2 30000:R3:3');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', 'L.Q(30000 R3 q=7)');
        Observer.Expect('qty stored', 'rows 10000:R1:1 20000:R2:2 30000:R3:3');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.MODR(30000 R3 q=7) T.MOD(30000 R3 q=7)');
        Observer.Expect('close stored', 'rows 10000:R1:1 20000:R2:2 30000:R3:7');
        Observer.Verify();
    end;

    [Test]
    procedure OnNextRecord_Denied()
    var
        Host: TestPage "NPX R3 K OnNextRecord";
    begin
        Initialize(3, 1, true, 'ITEM,DENY,HOST');
        Host.OpenEdit();
        Host.GoToKey('H1');
        Host.Lines.Next();
        Log.Take();
        ObserveStep('new', TryNew3(Host));
        ObserveStep('item', TryItem3(Host));
        ObserveStep('qty', TryQty3(Host));
        ObserveStep('close', TryClose3(Host));
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'L.AGCR(0  q=0 x=0)');
        Observer.Expect('new stored', 'rows 10000:R1:1 20000:R2:2 30000:R3:3');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW x=) L.INSR(25000 NEW q=0) L.V.end(25000 NEW) H.AGR(t=2 x.t=1) H.AGCR(t=2 x.t=1) L.AGR(30000 R3 q=3 x=0) O.NEXT(1 0 30000) O.NEXT(-1 -1 20000) L.AGR(20000 R2 q=2 x=30000) O.NEXT(-1 -1 10000) L.AGR(10000 R1 q=1 x=20000) O.NEXT(-1 0 10000) L.AGR(30000 R3 q=3 x=10000) L.AGR(30000 R3 q=3 x=30000) L.AGCR(30000 R3 q=3 x=25000)');
        Observer.Expect('item stored', 'rows 10000:R1:1 20000:R2:2 30000:R3:3');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', 'L.Q(30000 R3 q=7)');
        Observer.Expect('qty stored', 'rows 10000:R1:1 20000:R2:2 30000:R3:3');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.MODR(30000 R3 q=7) T.MOD(30000 R3 q=7)');
        Observer.Expect('close stored', 'rows 10000:R1:1 20000:R2:2 30000:R3:7');
        Observer.Verify();
    end;

    [Test]
    procedure NoAfterGetCurrRecord_Denied()
    var
        Host: TestPage "NPX R3 B NoAGCRCard";
    begin
        Initialize(3, 1, true, 'ITEM,DENY,HOST');
        Host.OpenEdit();
        Host.GoToKey('H1');
        Host.Lines.Next();
        Log.Take();
        ObserveStep('new', TryNew4(Host));
        ObserveStep('item', TryItem4(Host));
        ObserveStep('qty', TryQty4(Host));
        ObserveStep('close', TryClose4(Host));
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', '');
        Observer.Expect('new stored', 'rows 10000:R1:1 20000:R2:2 30000:R3:3');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW x=) L.INSR(25000 NEW q=0) L.V.end(25000 NEW) H.AGR(t=2 x.t=1) H.AGCR(t=2 x.t=1) L.AGR(30000 R3 q=3 x=0) L.AGR(20000 R2 q=2 x=30000) L.AGR(10000 R1 q=1 x=20000)');
        Observer.Expect('item stored', 'rows 10000:R1:1 20000:R2:2 30000:R3:3');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', 'L.AGR(30000 R3 q=3 x=10000) L.Q(30000 R3 q=7)');
        Observer.Expect('qty stored', 'rows 10000:R1:1 20000:R2:2 30000:R3:3');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.MODR(30000 R3 q=7) T.MOD(30000 R3 q=7)');
        Observer.Expect('close stored', 'rows 10000:R1:1 20000:R2:2 30000:R3:7');
        Observer.Verify();
    end;

    [Test]
    procedure WorksheetTwoHostRows_UpdateFalse()
    var
        Host: TestPage "NPX R3 A WorksheetBoth";
    begin
        Initialize(3, 2, false, 'ITEM,HOST');
        Host.OpenEdit();
        Host.GoToKey('H1');
        Host.Lines.Next();
        Log.Take();
        ObserveStep('new', TryNew6(Host));
        ObserveStep('item', TryItem6(Host));
        ObserveStep('qty', TryQty6(Host));
        ObserveStep('close', TryClose6(Host));
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'L.AGCR(0  q=0 x=0)');
        Observer.Expect('new stored', 'rows 10000:R1:1 20000:R2:2 30000:R3:3');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW x=) L.V.end(0 NEW) H.AGR(t=2 x.t=1) H.AGR(t=1 x.t=2) H.AGR(t=2 x.t=1) H.AGR(t=2 x.t=2) H.AGCR(t=2 x.t=1)');
        Observer.Expect('item stored', 'rows 10000:R1:1 20000:R2:2 30000:R3:3');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', 'L.Q(0 NEW q=7)');
        Observer.Expect('qty stored', 'rows 10000:R1:1 20000:R2:2 30000:R3:3');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.INSR(25000 NEW q=7) T.INS(25000 NEW q=7)');
        Observer.Expect('close stored', 'rows 10000:R1:1 20000:R2:2 25000:NEW:7 30000:R3:3');
        Observer.Verify();
    end;

    [Test]
    procedure ListTwoHostRows_Denied()
    var
        Host: TestPage "NPX R3 A ListBoth";
    begin
        Initialize(3, 2, true, 'ITEM,DENY,HOST');
        Host.OpenEdit();
        Host.GoToKey('H1');
        Host.Lines.Next();
        Log.Take();
        ObserveStep('new', TryNew7(Host));
        ObserveStep('item', TryItem7(Host));
        ObserveStep('qty', TryQty7(Host));
        ObserveStep('close', TryClose7(Host));
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'L.AGCR(0  q=0 x=0)');
        Observer.Expect('new stored', 'rows 10000:R1:1 20000:R2:2 30000:R3:3');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW x=) L.INSR(25000 NEW q=0) L.V.end(25000 NEW) H.AGR(t=2 x.t=1) H.AGR(t=1 x.t=2) H.AGR(t=2 x.t=1) H.AGR(t=2 x.t=2) H.AGCR(t=2 x.t=1) L.AGR(30000 R3 q=3 x=0) L.AGR(20000 R2 q=2 x=30000) L.AGR(10000 R1 q=1 x=20000) L.AGR(30000 R3 q=3 x=10000) L.AGR(30000 R3 q=3 x=30000) L.AGCR(30000 R3 q=3 x=25000)');
        Observer.Expect('item stored', 'rows 10000:R1:1 20000:R2:2 30000:R3:3');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', 'L.Q(30000 R3 q=7)');
        Observer.Expect('qty stored', 'rows 10000:R1:1 20000:R2:2 30000:R3:3');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.MODR(30000 R3 q=7) T.MOD(30000 R3 q=7)');
        Observer.Expect('close stored', 'rows 10000:R1:1 20000:R2:2 30000:R3:7');
        Observer.Verify();
    end;

    [Test]
    procedure WithoutBoth_Denied()
    var
        Host: TestPage "NPX R3 A CardDef";
    begin
        Initialize(3, 1, true, 'ITEM,DENY,HOST');
        Host.OpenEdit();
        Host.GoToKey('H1');
        Host.Lines.Next();
        Log.Take();
        ObserveStep('new', TryNew8(Host));
        ObserveStep('item', TryItem8(Host));
        ObserveStep('qty', TryQty8(Host));
        ObserveStep('close', TryClose8(Host));
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'L.AGCR(0  q=0 x=0)');
        Observer.Expect('new stored', 'rows 10000:R1:1 20000:R2:2 30000:R3:3');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW x=) L.INSR(25000 NEW q=0) L.V.end(25000 NEW) L.AGR(30000 R3 q=3 x=0) L.AGR(20000 R2 q=2 x=30000) L.AGR(10000 R1 q=1 x=20000) L.AGR(30000 R3 q=3 x=10000) L.AGR(30000 R3 q=3 x=30000) L.AGCR(30000 R3 q=3 x=25000) H.AGR(t=2 x.t=1) H.AGCR(t=2 x.t=1)');
        Observer.Expect('item stored', 'rows 10000:R1:1 20000:R2:2 30000:R3:3');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', 'L.Q(30000 R3 q=7)');
        Observer.Expect('qty stored', 'rows 10000:R1:1 20000:R2:2 30000:R3:3');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.MODR(30000 R3 q=7) T.MOD(30000 R3 q=7)');
        Observer.Expect('close stored', 'rows 10000:R1:1 20000:R2:2 30000:R3:7');
        Observer.Verify();
    end;

    [Test]
    procedure TwoPartsWithoutBoth_Denied()
    var
        Host: TestPage "NPX R3 K TwoParts Card";
    begin
        Initialize(3, 1, true, 'ITEM,DENY');
        Host.OpenEdit();
        Host.GoToKey('H1');
        Host.Lines.Next();
        Log.Take();
        ObserveStep('new', TryNew9(Host));
        ObserveStep('item', TryItem9(Host));
        ObserveStep('qty', TryQty9(Host));
        ObserveStep('close', TryClose9(Host));
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'L.AGCR(0  q=0 x=0)');
        Observer.Expect('new stored', 'rows 10000:R1:1 20000:R2:2 30000:R3:3');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW x=) L.INSR(25000 NEW q=0) L.V.end(25000 NEW) L.AGR(30000 R3 q=3 x=0) L.AGR(20000 R2 q=2 x=30000) L.AGR(10000 R1 q=1 x=20000) L.AGR(30000 R3 q=3 x=10000) L.AGR(30000 R3 q=3 x=30000) L.AGCR(30000 R3 q=3 x=25000)');
        Observer.Expect('item stored', 'rows 10000:R1:1 20000:R2:2 30000:R3:3');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', 'L.Q(30000 R3 q=7)');
        Observer.Expect('qty stored', 'rows 10000:R1:1 20000:R2:2 30000:R3:3');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.MODR(30000 R3 q=7) T.MOD(30000 R3 q=7)');
        Observer.Expect('close stored', 'rows 10000:R1:1 20000:R2:2 30000:R3:7');
        Observer.Verify();
    end;

    [Test]
    procedure WorksheetTwoPartsWithoutBoth_UpdateTrue()
    var
        Host: TestPage "NPX R3 K TwoParts Worksheet";
    begin
        Initialize(3, 1, true, 'ITEM');
        Host.OpenEdit();
        Host.GoToKey('H1');
        Log.Take();
        ObserveStep('new', TryNew10(Host));
        ObserveStep('item', TryItem10(Host));
        ObserveStep('qty', TryQty10(Host));
        ObserveStep('close', TryClose10(Host));
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'L.AGCR(0  q=0 x=0)');
        Observer.Expect('new stored', 'rows 10000:R1:1 20000:R2:2 30000:R3:3');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW x=) L.INSR(15000 NEW q=0) T.INS(15000 NEW q=0) L.V.end(15000 NEW) L.AGR(15000 NEW q=0 x=0) L.AGR(20000 R2 q=2 x=15000) L.AGR(30000 R3 q=3 x=20000) L.AGR(15000 NEW q=0 x=30000) L.AGR(10000 R1 q=1 x=15000) L.AGR(15000 NEW q=0 x=10000) L.AGR(15000 NEW q=0 x=15000) L.AGCR(15000 NEW q=0 x=15000) L.AGR(15000 NEW q=0 x=10000) L.AGR(15000 NEW q=0 x=15000) L.AGCR(15000 NEW q=0 x=0)');
        Observer.Expect('item stored', 'rows 10000:R1:1 15000:NEW:0 20000:R2:2 30000:R3:3');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', 'L.Q(15000 NEW q=7)');
        Observer.Expect('qty stored', 'rows 10000:R1:1 15000:NEW:0 20000:R2:2 30000:R3:3');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.MODR(15000 NEW q=7) T.MOD(15000 NEW q=7) L.AGR(10000 R1 q=1 x=15000)');
        Observer.Expect('close stored', 'rows 10000:R1:1 15000:NEW:7 20000:R2:2 30000:R3:3');
        Observer.Verify();
    end;

}
