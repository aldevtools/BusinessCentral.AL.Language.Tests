// Scope: in-scope. Fixtures used: Probe Observer (codeunit 69160); own fixtures in NewPartRowNoReadObjects.al.
// BC Documentation: https://learn.microsoft.com/dynamics365/business-central/dev-itpro/developer/methods-auto/page/page-update-method
// CurrPage.Update on a new row of a list part that has no OnAfterGetCurrRecord trigger (al-runner 11498). The part without
// OnAfterGetCurrRecord keeps OnAfterGetRecord, OnInsertRecord and OnModifyRecord. Three cells repeat it with OnAfterGetRecord
// as the only trigger (AGRO), and with no read trigger at all (NOREAD). Each test asserts the whole trigger log and the
// stored rows after New(), the typed Item, the typed Qty and the close.
// Caller of CurrPage.Update(SaveRecord): VAL = the OnValidate of Item; INSR = OnInsertRecord; AGR = the first
// OnAfterGetRecord after the OnValidate of Item. For INSR and AGR the OnValidate calls CurrPage.Update(true) first, and each
// calls CurrPage.Update only once. An OnInsertRecord that calls CurrPage.Update(true) every time runs into BC's recursion
// error; that is not a test here.
// Follows NewPartRowCallersTests.Codeunit.al and NewPartRowUpdateTests.Codeunit.al, whose parts all have OnAfterGetCurrRecord.
// Cells are named <host><part>_<stored rows>Rows_<caller>_Update<argument>; NC is the part without OnAfterGetCurrRecord.
// Probe: measured on a local Business Central 28.5; the CI run measures 27.5, 28.5 and 29.0.
// BC versions: 27, 28, 29

codeunit 85190 "NPX NoAGCR Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Log: Codeunit "NPX NR Log";
        Observer: Codeunit "Probe Observer";

    local procedure Initialize(Rows: Integer; SaveArg: Boolean; Caller: Text)
    var
        Head: Record "NPX NR Head";
        Line: Record "NPX NR Line";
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
        Line: Record "NPX NR Line";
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
    local procedure TryNewCardNC(var Host: TestPage "NPX NoAGCR Card")
    begin
        Host.Lines.New();
    end;

    [TryFunction]
    local procedure TryItemCardNC(var Host: TestPage "NPX NoAGCR Card")
    begin
        Host.Lines.ItemF.SetValue('NEW');
    end;

    [TryFunction]
    local procedure TryQtyCardNC(var Host: TestPage "NPX NoAGCR Card")
    begin
        Host.Lines.QtyF.SetValue(7);
    end;

    [TryFunction]
    local procedure TryShownCardNC(var Host: TestPage "NPX NoAGCR Card"; var Shown: Text)
    begin
        Shown := 'line=' + Host.Lines.LineNoF.Value() + ' item=' + Host.Lines.ItemF.Value() + ' qty=' + Host.Lines.QtyF.Value();
    end;

    local procedure RunCardNC()
    var
        Host: TestPage "NPX NoAGCR Card";
        Shown: Text;
    begin
        Host.OpenEdit();
        Host.GoToKey('H1');
        Log.Take();
        ObserveStep('new', TryNewCardNC(Host));
        ObserveStep('item', TryItemCardNC(Host));
        ObserveStep('item read', TryShownCardNC(Host, Shown));
        Observer.Observe('item shown', Shown);
        Shown := '';
        ObserveStep('qty', TryQtyCardNC(Host));
        ObserveStep('qty read', TryShownCardNC(Host, Shown));
        Observer.Observe('qty shown', Shown);
        Host.Close();
        ObserveStep('close', true);
    end;

    [TryFunction]
    local procedure TryNewDocNC(var Host: TestPage "NPX NoAGCR Doc")
    begin
        Host.Lines.New();
    end;

    [TryFunction]
    local procedure TryItemDocNC(var Host: TestPage "NPX NoAGCR Doc")
    begin
        Host.Lines.ItemF.SetValue('NEW');
    end;

    [TryFunction]
    local procedure TryQtyDocNC(var Host: TestPage "NPX NoAGCR Doc")
    begin
        Host.Lines.QtyF.SetValue(7);
    end;

    [TryFunction]
    local procedure TryShownDocNC(var Host: TestPage "NPX NoAGCR Doc"; var Shown: Text)
    begin
        Shown := 'line=' + Host.Lines.LineNoF.Value() + ' item=' + Host.Lines.ItemF.Value() + ' qty=' + Host.Lines.QtyF.Value();
    end;

    local procedure RunDocNC()
    var
        Host: TestPage "NPX NoAGCR Doc";
        Shown: Text;
    begin
        Host.OpenEdit();
        Host.GoToKey('H1');
        Log.Take();
        ObserveStep('new', TryNewDocNC(Host));
        ObserveStep('item', TryItemDocNC(Host));
        ObserveStep('item read', TryShownDocNC(Host, Shown));
        Observer.Observe('item shown', Shown);
        Shown := '';
        ObserveStep('qty', TryQtyDocNC(Host));
        ObserveStep('qty read', TryShownDocNC(Host, Shown));
        Observer.Observe('qty shown', Shown);
        Host.Close();
        ObserveStep('close', true);
    end;

    [TryFunction]
    local procedure TryNewPlusNC(var Host: TestPage "NPX NoAGCR Plus")
    begin
        Host.Lines.New();
    end;

    [TryFunction]
    local procedure TryItemPlusNC(var Host: TestPage "NPX NoAGCR Plus")
    begin
        Host.Lines.ItemF.SetValue('NEW');
    end;

    [TryFunction]
    local procedure TryQtyPlusNC(var Host: TestPage "NPX NoAGCR Plus")
    begin
        Host.Lines.QtyF.SetValue(7);
    end;

    [TryFunction]
    local procedure TryShownPlusNC(var Host: TestPage "NPX NoAGCR Plus"; var Shown: Text)
    begin
        Shown := 'line=' + Host.Lines.LineNoF.Value() + ' item=' + Host.Lines.ItemF.Value() + ' qty=' + Host.Lines.QtyF.Value();
    end;

    local procedure RunPlusNC()
    var
        Host: TestPage "NPX NoAGCR Plus";
        Shown: Text;
    begin
        Host.OpenEdit();
        Host.GoToKey('H1');
        Log.Take();
        ObserveStep('new', TryNewPlusNC(Host));
        ObserveStep('item', TryItemPlusNC(Host));
        ObserveStep('item read', TryShownPlusNC(Host, Shown));
        Observer.Observe('item shown', Shown);
        Shown := '';
        ObserveStep('qty', TryQtyPlusNC(Host));
        ObserveStep('qty read', TryShownPlusNC(Host, Shown));
        Observer.Observe('qty shown', Shown);
        Host.Close();
        ObserveStep('close', true);
    end;

    [TryFunction]
    local procedure TryNewCardAGRO(var Host: TestPage "NPX AGROnly Card")
    begin
        Host.Lines.New();
    end;

    [TryFunction]
    local procedure TryItemCardAGRO(var Host: TestPage "NPX AGROnly Card")
    begin
        Host.Lines.ItemF.SetValue('NEW');
    end;

    [TryFunction]
    local procedure TryQtyCardAGRO(var Host: TestPage "NPX AGROnly Card")
    begin
        Host.Lines.QtyF.SetValue(7);
    end;

    [TryFunction]
    local procedure TryShownCardAGRO(var Host: TestPage "NPX AGROnly Card"; var Shown: Text)
    begin
        Shown := 'line=' + Host.Lines.LineNoF.Value() + ' item=' + Host.Lines.ItemF.Value() + ' qty=' + Host.Lines.QtyF.Value();
    end;

    local procedure RunCardAGRO()
    var
        Host: TestPage "NPX AGROnly Card";
        Shown: Text;
    begin
        Host.OpenEdit();
        Host.GoToKey('H1');
        Log.Take();
        ObserveStep('new', TryNewCardAGRO(Host));
        ObserveStep('item', TryItemCardAGRO(Host));
        ObserveStep('item read', TryShownCardAGRO(Host, Shown));
        Observer.Observe('item shown', Shown);
        Shown := '';
        ObserveStep('qty', TryQtyCardAGRO(Host));
        ObserveStep('qty read', TryShownCardAGRO(Host, Shown));
        Observer.Observe('qty shown', Shown);
        Host.Close();
        ObserveStep('close', true);
    end;

    [TryFunction]
    local procedure TryNewCardNOREAD(var Host: TestPage "NPX NoRead Card")
    begin
        Host.Lines.New();
    end;

    [TryFunction]
    local procedure TryItemCardNOREAD(var Host: TestPage "NPX NoRead Card")
    begin
        Host.Lines.ItemF.SetValue('NEW');
    end;

    [TryFunction]
    local procedure TryQtyCardNOREAD(var Host: TestPage "NPX NoRead Card")
    begin
        Host.Lines.QtyF.SetValue(7);
    end;

    [TryFunction]
    local procedure TryShownCardNOREAD(var Host: TestPage "NPX NoRead Card"; var Shown: Text)
    begin
        Shown := 'line=' + Host.Lines.LineNoF.Value() + ' item=' + Host.Lines.ItemF.Value() + ' qty=' + Host.Lines.QtyF.Value();
    end;

    local procedure RunCardNOREAD()
    var
        Host: TestPage "NPX NoRead Card";
        Shown: Text;
    begin
        Host.OpenEdit();
        Host.GoToKey('H1');
        Log.Take();
        ObserveStep('new', TryNewCardNOREAD(Host));
        ObserveStep('item', TryItemCardNOREAD(Host));
        ObserveStep('item read', TryShownCardNOREAD(Host, Shown));
        Observer.Observe('item shown', Shown);
        Shown := '';
        ObserveStep('qty', TryQtyCardNOREAD(Host));
        ObserveStep('qty read', TryShownCardNOREAD(Host, Shown));
        Observer.Observe('qty shown', Shown);
        Host.Close();
        ObserveStep('close', true);
    end;

    [Test]
    procedure CardNC_0Rows_VAL_UpdateTrue()
    begin
        Initialize(0, true, 'VAL');
        RunCardNC();
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', '');
        Observer.Expect('new stored', 'rows');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW x=) L.INSR(20000 NEW q=0) T.INS(20000 NEW q=0) L.V.end(20000 NEW) L.AGR(20000 NEW q=0 x=0)');
        Observer.Expect('item stored', 'rows 20000:NEW:0');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'rows 20000:NEW:0');
        Observer.Expect('item shown', 'line=20000 item=NEW qty=0');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', '');
        Observer.Expect('qty stored', 'rows 20000:NEW:0');
        Observer.Expect('qty read ok', 'true');
        Observer.Expect('qty read log', '');
        Observer.Expect('qty read stored', 'rows 20000:NEW:0');
        Observer.Expect('qty shown', 'line=20000 item=NEW qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.MODR(20000 NEW q=7) T.MOD(20000 NEW q=7)');
        Observer.Expect('close stored', 'rows 20000:NEW:7');
        Observer.Verify();
    end;






    [Test]
    procedure CardNC_0Rows_VAL_UpdateFalse()
    begin
        Initialize(0, false, 'VAL');
        RunCardNC();
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', '');
        Observer.Expect('new stored', 'rows');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW x=) L.V.end(0 NEW)');
        Observer.Expect('item stored', 'rows');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'rows');
        Observer.Expect('item shown', 'line=0 item= qty=0');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', '');
        Observer.Expect('qty stored', 'rows');
        Observer.Expect('qty read ok', 'true');
        Observer.Expect('qty read log', '');
        Observer.Expect('qty read stored', 'rows');
        Observer.Expect('qty shown', 'line=0 item= qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.INSR(10000  q=7) T.INS(10000  q=7)');
        Observer.Expect('close stored', 'rows 10000::7');
        Observer.Verify();
    end;






    [Test]
    procedure CardNC_0Rows_INSR_UpdateTrue()
    begin
        Initialize(0, true, 'INSR');
        RunCardNC();
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', '');
        Observer.Expect('new stored', 'rows');
        Observer.Expect('item ok', 'false');
        Observer.Expect('item|text', 'Validation error for Field: ItemF,  Message = ''The record in table NPX NR Line already exists. Identification fields and values: Doc No.=''H1'',Line No.=''20000''''');
        Observer.Expect('item|code', 'TestValidation');
        Observer.Expect('item log', 'L.V(0 NEW x=) L.INSR(20000 NEW q=0) L.INSR(20000 NEW q=0) T.INS(20000 NEW q=0) L.INSR.upd.end T.INS(20000 NEW q=0) L.V.end(20000 NEW)');
        Observer.Expect('item stored', 'rows 20000:NEW:0');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'rows 20000:NEW:0');
        Observer.Expect('item shown', 'line=0 item= qty=0');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', 'L.V(0 NEW x=) L.INSR(30000 NEW q=7) L.INSR(30000 NEW q=7) T.INS(30000 NEW q=7) L.INSR.upd.end T.INS(30000 NEW q=7) L.V.end(30000 NEW)');
        Observer.Expect('qty stored', 'rows 20000:NEW:0 30000:NEW:7');
        Observer.Expect('qty read ok', 'true');
        Observer.Expect('qty read log', '');
        Observer.Expect('qty read stored', 'rows 20000:NEW:0 30000:NEW:7');
        Observer.Expect('qty shown', 'line=0 item= qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.INSR(25000  q=7) T.INS(25000  q=7) L.V(25000 NEW x=) L.MODR(25000 NEW q=7) T.MOD(25000 NEW q=7) L.V.end(25000 NEW)');
        Observer.Expect('close stored', 'rows 20000:NEW:0 25000:NEW:7 30000:NEW:7');
        Observer.Verify();
    end;






    [Test]
    procedure CardNC_0Rows_INSR_UpdateFalse()
    begin
        Initialize(0, false, 'INSR');
        RunCardNC();
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', '');
        Observer.Expect('new stored', 'rows');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW x=) L.INSR(20000 NEW q=0) L.INSR.upd.end T.INS(20000 NEW q=0) L.V.end(20000 NEW) L.AGR(20000 NEW q=0 x=0)');
        Observer.Expect('item stored', 'rows 20000:NEW:0');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'rows 20000:NEW:0');
        Observer.Expect('item shown', 'line=20000 item=NEW qty=0');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', '');
        Observer.Expect('qty stored', 'rows 20000:NEW:0');
        Observer.Expect('qty read ok', 'true');
        Observer.Expect('qty read log', '');
        Observer.Expect('qty read stored', 'rows 20000:NEW:0');
        Observer.Expect('qty shown', 'line=20000 item=NEW qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.MODR(20000 NEW q=7) T.MOD(20000 NEW q=7)');
        Observer.Expect('close stored', 'rows 20000:NEW:7');
        Observer.Verify();
    end;






    [Test]
    procedure CardNC_0Rows_AGR_UpdateTrue()
    begin
        Initialize(0, true, 'AGR');
        RunCardNC();
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', '');
        Observer.Expect('new stored', 'rows');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW x=) L.INSR(20000 NEW q=0) T.INS(20000 NEW q=0) L.V.end(20000 NEW) L.AGR(20000 NEW q=0 x=0) L.MODR(20000 NEW q=0) T.MOD(20000 NEW q=0) L.AGR.upd.end');
        Observer.Expect('item stored', 'rows 20000:NEW:0');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'rows 20000:NEW:0');
        Observer.Expect('item shown', 'line=20000 item=NEW qty=0');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', '');
        Observer.Expect('qty stored', 'rows 20000:NEW:0');
        Observer.Expect('qty read ok', 'true');
        Observer.Expect('qty read log', '');
        Observer.Expect('qty read stored', 'rows 20000:NEW:0');
        Observer.Expect('qty shown', 'line=20000 item=NEW qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.MODR(20000 NEW q=7) T.MOD(20000 NEW q=7)');
        Observer.Expect('close stored', 'rows 20000:NEW:7');
        Observer.Verify();
    end;






    [Test]
    procedure CardNC_0Rows_AGR_UpdateFalse()
    begin
        Initialize(0, false, 'AGR');
        RunCardNC();
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', '');
        Observer.Expect('new stored', 'rows');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW x=) L.INSR(20000 NEW q=0) T.INS(20000 NEW q=0) L.V.end(20000 NEW) L.AGR(20000 NEW q=0 x=0) L.AGR.upd.end');
        Observer.Expect('item stored', 'rows 20000:NEW:0');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'rows 20000:NEW:0');
        Observer.Expect('item shown', 'line=20000 item=NEW qty=0');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', '');
        Observer.Expect('qty stored', 'rows 20000:NEW:0');
        Observer.Expect('qty read ok', 'true');
        Observer.Expect('qty read log', '');
        Observer.Expect('qty read stored', 'rows 20000:NEW:0');
        Observer.Expect('qty shown', 'line=20000 item=NEW qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.MODR(20000 NEW q=7) T.MOD(20000 NEW q=7)');
        Observer.Expect('close stored', 'rows 20000:NEW:7');
        Observer.Verify();
    end;






    [Test]
    procedure CardNC_1Rows_VAL_UpdateTrue()
    begin
        Initialize(1, true, 'VAL');
        RunCardNC();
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
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', '');
        Observer.Expect('qty stored', 'rows 10000:R1:1 20000:NEW:0');
        Observer.Expect('qty read ok', 'true');
        Observer.Expect('qty read log', '');
        Observer.Expect('qty read stored', 'rows 10000:R1:1 20000:NEW:0');
        Observer.Expect('qty shown', 'line=20000 item=NEW qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.AGR(20000 NEW q=0 x=10000) L.MODR(20000 NEW q=7) T.MOD(20000 NEW q=7)');
        Observer.Expect('close stored', 'rows 10000:R1:1 20000:NEW:7');
        Observer.Verify();
    end;






    [Test]
    procedure CardNC_1Rows_VAL_UpdateFalse()
    begin
        Initialize(1, false, 'VAL');
        RunCardNC();
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', '');
        Observer.Expect('new stored', 'rows 10000:R1:1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW x=) L.V.end(0 NEW) L.AGR(10000 R1 q=1 x=0) L.AGR(10000 R1 q=1 x=10000)');
        Observer.Expect('item stored', 'rows 10000:R1:1');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'rows 10000:R1:1');
        Observer.Expect('item shown', 'line=0 item= qty=0');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', '');
        Observer.Expect('qty stored', 'rows 10000:R1:1');
        Observer.Expect('qty read ok', 'true');
        Observer.Expect('qty read log', '');
        Observer.Expect('qty read stored', 'rows 10000:R1:1');
        Observer.Expect('qty shown', 'line=0 item= qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.INSR(20000  q=7) T.INS(20000  q=7)');
        Observer.Expect('close stored', 'rows 10000:R1:1 20000::7');
        Observer.Verify();
    end;






    [Test]
    procedure CardNC_1Rows_INSR_UpdateTrue()
    begin
        Initialize(1, true, 'INSR');
        RunCardNC();
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', '');
        Observer.Expect('new stored', 'rows 10000:R1:1');
        Observer.Expect('item ok', 'false');
        Observer.Expect('item|text', 'Validation error for Field: ItemF,  Message = ''The record in table NPX NR Line already exists. Identification fields and values: Doc No.=''H1'',Line No.=''20000''''');
        Observer.Expect('item|code', 'TestValidation');
        Observer.Expect('item log', 'L.V(0 NEW x=) L.INSR(20000 NEW q=0) L.INSR(20000 NEW q=0) T.INS(20000 NEW q=0) L.INSR.upd.end T.INS(20000 NEW q=0) L.V.end(20000 NEW)');
        Observer.Expect('item stored', 'rows 10000:R1:1 20000:NEW:0');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'rows 10000:R1:1 20000:NEW:0');
        Observer.Expect('item shown', 'line=0 item= qty=0');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', 'L.V(0 NEW x=) L.INSR(30000 NEW q=7) L.INSR(30000 NEW q=7) T.INS(30000 NEW q=7) L.INSR.upd.end T.INS(30000 NEW q=7) L.V.end(30000 NEW)');
        Observer.Expect('qty stored', 'rows 10000:R1:1 20000:NEW:0 30000:NEW:7');
        Observer.Expect('qty read ok', 'true');
        Observer.Expect('qty read log', '');
        Observer.Expect('qty read stored', 'rows 10000:R1:1 20000:NEW:0 30000:NEW:7');
        Observer.Expect('qty shown', 'line=0 item= qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.INSR(25000  q=7) T.INS(25000  q=7) L.V(25000 NEW x=) L.MODR(25000 NEW q=7) T.MOD(25000 NEW q=7) L.V.end(25000 NEW)');
        Observer.Expect('close stored', 'rows 10000:R1:1 20000:NEW:0 25000:NEW:7 30000:NEW:7');
        Observer.Verify();
    end;






    [Test]
    procedure CardNC_1Rows_INSR_UpdateFalse()
    begin
        Initialize(1, false, 'INSR');
        RunCardNC();
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', '');
        Observer.Expect('new stored', 'rows 10000:R1:1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW x=) L.INSR(20000 NEW q=0) L.INSR.upd.end T.INS(20000 NEW q=0) L.V.end(20000 NEW) L.AGR(20000 NEW q=0 x=0) L.AGR(10000 R1 q=1 x=20000)');
        Observer.Expect('item stored', 'rows 10000:R1:1 20000:NEW:0');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'rows 10000:R1:1 20000:NEW:0');
        Observer.Expect('item shown', 'line=20000 item=NEW qty=0');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', '');
        Observer.Expect('qty stored', 'rows 10000:R1:1 20000:NEW:0');
        Observer.Expect('qty read ok', 'true');
        Observer.Expect('qty read log', '');
        Observer.Expect('qty read stored', 'rows 10000:R1:1 20000:NEW:0');
        Observer.Expect('qty shown', 'line=20000 item=NEW qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.AGR(20000 NEW q=0 x=10000) L.MODR(20000 NEW q=7) T.MOD(20000 NEW q=7)');
        Observer.Expect('close stored', 'rows 10000:R1:1 20000:NEW:7');
        Observer.Verify();
    end;






    [Test]
    procedure CardNC_1Rows_AGR_UpdateTrue()
    begin
        Initialize(1, true, 'AGR');
        RunCardNC();
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', '');
        Observer.Expect('new stored', 'rows 10000:R1:1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW x=) L.INSR(20000 NEW q=0) T.INS(20000 NEW q=0) L.V.end(20000 NEW) L.AGR(20000 NEW q=0 x=0) L.MODR(20000 NEW q=0) T.MOD(20000 NEW q=0) L.AGR.upd.end L.AGR(10000 R1 q=1 x=20000)');
        Observer.Expect('item stored', 'rows 10000:R1:1 20000:NEW:0');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'rows 10000:R1:1 20000:NEW:0');
        Observer.Expect('item shown', 'line=20000 item=NEW qty=0');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', '');
        Observer.Expect('qty stored', 'rows 10000:R1:1 20000:NEW:0');
        Observer.Expect('qty read ok', 'true');
        Observer.Expect('qty read log', '');
        Observer.Expect('qty read stored', 'rows 10000:R1:1 20000:NEW:0');
        Observer.Expect('qty shown', 'line=20000 item=NEW qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.AGR(20000 NEW q=0 x=10000) L.MODR(20000 NEW q=7) T.MOD(20000 NEW q=7)');
        Observer.Expect('close stored', 'rows 10000:R1:1 20000:NEW:7');
        Observer.Verify();
    end;






    [Test]
    procedure CardNC_1Rows_AGR_UpdateFalse()
    begin
        Initialize(1, false, 'AGR');
        RunCardNC();
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', '');
        Observer.Expect('new stored', 'rows 10000:R1:1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW x=) L.INSR(20000 NEW q=0) T.INS(20000 NEW q=0) L.V.end(20000 NEW) L.AGR(20000 NEW q=0 x=0) L.AGR.upd.end L.AGR(10000 R1 q=1 x=20000)');
        Observer.Expect('item stored', 'rows 10000:R1:1 20000:NEW:0');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'rows 10000:R1:1 20000:NEW:0');
        Observer.Expect('item shown', 'line=20000 item=NEW qty=0');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', '');
        Observer.Expect('qty stored', 'rows 10000:R1:1 20000:NEW:0');
        Observer.Expect('qty read ok', 'true');
        Observer.Expect('qty read log', '');
        Observer.Expect('qty read stored', 'rows 10000:R1:1 20000:NEW:0');
        Observer.Expect('qty shown', 'line=20000 item=NEW qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.AGR(20000 NEW q=0 x=10000) L.MODR(20000 NEW q=7) T.MOD(20000 NEW q=7)');
        Observer.Expect('close stored', 'rows 10000:R1:1 20000:NEW:7');
        Observer.Verify();
    end;






    [Test]
    procedure CardNC_2Rows_VAL_UpdateTrue()
    begin
        Initialize(2, true, 'VAL');
        RunCardNC();
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', '');
        Observer.Expect('new stored', 'rows 10000:R1:1 20000:R2:2');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW x=) L.INSR(15000 NEW q=0) T.INS(15000 NEW q=0) L.V.end(15000 NEW) L.AGR(15000 NEW q=0 x=0) L.AGR(20000 R2 q=2 x=15000) L.AGR(15000 NEW q=0 x=20000) L.AGR(10000 R1 q=1 x=15000)');
        Observer.Expect('item stored', 'rows 10000:R1:1 15000:NEW:0 20000:R2:2');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'rows 10000:R1:1 15000:NEW:0 20000:R2:2');
        Observer.Expect('item shown', 'line=15000 item=NEW qty=0');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', '');
        Observer.Expect('qty stored', 'rows 10000:R1:1 15000:NEW:0 20000:R2:2');
        Observer.Expect('qty read ok', 'true');
        Observer.Expect('qty read log', '');
        Observer.Expect('qty read stored', 'rows 10000:R1:1 15000:NEW:0 20000:R2:2');
        Observer.Expect('qty shown', 'line=15000 item=NEW qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.AGR(15000 NEW q=0 x=10000) L.MODR(15000 NEW q=7) T.MOD(15000 NEW q=7)');
        Observer.Expect('close stored', 'rows 10000:R1:1 15000:NEW:7 20000:R2:2');
        Observer.Verify();
    end;






    [Test]
    procedure CardNC_2Rows_VAL_UpdateFalse()
    begin
        Initialize(2, false, 'VAL');
        RunCardNC();
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', '');
        Observer.Expect('new stored', 'rows 10000:R1:1 20000:R2:2');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW x=) L.V.end(0 NEW) L.AGR(10000 R1 q=1 x=0) L.AGR(10000 R1 q=1 x=10000) L.AGR(20000 R2 q=2 x=10000) L.AGR(10000 R1 q=1 x=20000)');
        Observer.Expect('item stored', 'rows 10000:R1:1 20000:R2:2');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'rows 10000:R1:1 20000:R2:2');
        Observer.Expect('item shown', 'line=0 item= qty=0');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', '');
        Observer.Expect('qty stored', 'rows 10000:R1:1 20000:R2:2');
        Observer.Expect('qty read ok', 'true');
        Observer.Expect('qty read log', '');
        Observer.Expect('qty read stored', 'rows 10000:R1:1 20000:R2:2');
        Observer.Expect('qty shown', 'line=0 item= qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.INSR(30000  q=7) T.INS(30000  q=7)');
        Observer.Expect('close stored', 'rows 10000:R1:1 20000:R2:2 30000::7');
        Observer.Verify();
    end;






    [Test]
    procedure CardNC_2Rows_INSR_UpdateTrue()
    begin
        Initialize(2, true, 'INSR');
        RunCardNC();
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', '');
        Observer.Expect('new stored', 'rows 10000:R1:1 20000:R2:2');
        Observer.Expect('item ok', 'false');
        Observer.Expect('item|text', 'Validation error for Field: ItemF,  Message = ''The record in table NPX NR Line already exists. Identification fields and values: Doc No.=''H1'',Line No.=''15000''''');
        Observer.Expect('item|code', 'TestValidation');
        Observer.Expect('item log', 'L.V(0 NEW x=) L.INSR(15000 NEW q=0) L.INSR(15000 NEW q=0) T.INS(15000 NEW q=0) L.INSR.upd.end T.INS(15000 NEW q=0) L.V.end(15000 NEW)');
        Observer.Expect('item stored', 'rows 10000:R1:1 15000:NEW:0 20000:R2:2');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'rows 10000:R1:1 15000:NEW:0 20000:R2:2');
        Observer.Expect('item shown', 'line=0 item= qty=0');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', 'L.V(0 NEW x=) L.INSR(17500 NEW q=7) L.INSR(17500 NEW q=7) T.INS(17500 NEW q=7) L.INSR.upd.end T.INS(17500 NEW q=7) L.V.end(17500 NEW)');
        Observer.Expect('qty stored', 'rows 10000:R1:1 15000:NEW:0 17500:NEW:7 20000:R2:2');
        Observer.Expect('qty read ok', 'true');
        Observer.Expect('qty read log', '');
        Observer.Expect('qty read stored', 'rows 10000:R1:1 15000:NEW:0 17500:NEW:7 20000:R2:2');
        Observer.Expect('qty shown', 'line=0 item= qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.INSR(16250  q=7) T.INS(16250  q=7) L.V(16250 NEW x=) L.MODR(16250 NEW q=7) T.MOD(16250 NEW q=7) L.V.end(16250 NEW)');
        Observer.Expect('close stored', 'rows 10000:R1:1 15000:NEW:0 16250:NEW:7 17500:NEW:7 20000:R2:2');
        Observer.Verify();
    end;






    [Test]
    procedure CardNC_2Rows_INSR_UpdateFalse()
    begin
        Initialize(2, false, 'INSR');
        RunCardNC();
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', '');
        Observer.Expect('new stored', 'rows 10000:R1:1 20000:R2:2');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW x=) L.INSR(15000 NEW q=0) L.INSR.upd.end T.INS(15000 NEW q=0) L.V.end(15000 NEW) L.AGR(15000 NEW q=0 x=0) L.AGR(20000 R2 q=2 x=15000) L.AGR(15000 NEW q=0 x=20000) L.AGR(10000 R1 q=1 x=15000)');
        Observer.Expect('item stored', 'rows 10000:R1:1 15000:NEW:0 20000:R2:2');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'rows 10000:R1:1 15000:NEW:0 20000:R2:2');
        Observer.Expect('item shown', 'line=15000 item=NEW qty=0');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', '');
        Observer.Expect('qty stored', 'rows 10000:R1:1 15000:NEW:0 20000:R2:2');
        Observer.Expect('qty read ok', 'true');
        Observer.Expect('qty read log', '');
        Observer.Expect('qty read stored', 'rows 10000:R1:1 15000:NEW:0 20000:R2:2');
        Observer.Expect('qty shown', 'line=15000 item=NEW qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.AGR(15000 NEW q=0 x=10000) L.MODR(15000 NEW q=7) T.MOD(15000 NEW q=7)');
        Observer.Expect('close stored', 'rows 10000:R1:1 15000:NEW:7 20000:R2:2');
        Observer.Verify();
    end;






    [Test]
    procedure CardNC_2Rows_AGR_UpdateTrue()
    begin
        Initialize(2, true, 'AGR');
        RunCardNC();
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', '');
        Observer.Expect('new stored', 'rows 10000:R1:1 20000:R2:2');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW x=) L.INSR(15000 NEW q=0) T.INS(15000 NEW q=0) L.V.end(15000 NEW) L.AGR(15000 NEW q=0 x=0) L.MODR(15000 NEW q=0) T.MOD(15000 NEW q=0) L.AGR.upd.end L.AGR(20000 R2 q=2 x=15000) L.AGR(15000 NEW q=0 x=20000) L.AGR(10000 R1 q=1 x=15000)');
        Observer.Expect('item stored', 'rows 10000:R1:1 15000:NEW:0 20000:R2:2');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'rows 10000:R1:1 15000:NEW:0 20000:R2:2');
        Observer.Expect('item shown', 'line=15000 item=NEW qty=0');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', '');
        Observer.Expect('qty stored', 'rows 10000:R1:1 15000:NEW:0 20000:R2:2');
        Observer.Expect('qty read ok', 'true');
        Observer.Expect('qty read log', '');
        Observer.Expect('qty read stored', 'rows 10000:R1:1 15000:NEW:0 20000:R2:2');
        Observer.Expect('qty shown', 'line=15000 item=NEW qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.AGR(15000 NEW q=0 x=10000) L.MODR(15000 NEW q=7) T.MOD(15000 NEW q=7)');
        Observer.Expect('close stored', 'rows 10000:R1:1 15000:NEW:7 20000:R2:2');
        Observer.Verify();
    end;






    [Test]
    procedure CardNC_2Rows_AGR_UpdateFalse()
    begin
        Initialize(2, false, 'AGR');
        RunCardNC();
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', '');
        Observer.Expect('new stored', 'rows 10000:R1:1 20000:R2:2');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW x=) L.INSR(15000 NEW q=0) T.INS(15000 NEW q=0) L.V.end(15000 NEW) L.AGR(15000 NEW q=0 x=0) L.AGR.upd.end L.AGR(20000 R2 q=2 x=15000) L.AGR(15000 NEW q=0 x=20000) L.AGR(10000 R1 q=1 x=15000)');
        Observer.Expect('item stored', 'rows 10000:R1:1 15000:NEW:0 20000:R2:2');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'rows 10000:R1:1 15000:NEW:0 20000:R2:2');
        Observer.Expect('item shown', 'line=15000 item=NEW qty=0');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', '');
        Observer.Expect('qty stored', 'rows 10000:R1:1 15000:NEW:0 20000:R2:2');
        Observer.Expect('qty read ok', 'true');
        Observer.Expect('qty read log', '');
        Observer.Expect('qty read stored', 'rows 10000:R1:1 15000:NEW:0 20000:R2:2');
        Observer.Expect('qty shown', 'line=15000 item=NEW qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.AGR(15000 NEW q=0 x=10000) L.MODR(15000 NEW q=7) T.MOD(15000 NEW q=7)');
        Observer.Expect('close stored', 'rows 10000:R1:1 15000:NEW:7 20000:R2:2');
        Observer.Verify();
    end;






    [Test]
    procedure DocNC_0Rows_VAL_UpdateTrue()
    begin
        Initialize(0, true, 'VAL');
        RunDocNC();
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', '');
        Observer.Expect('new stored', 'rows');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW x=) L.INSR(20000 NEW q=0) T.INS(20000 NEW q=0) L.V.end(20000 NEW) L.AGR(20000 NEW q=0 x=0)');
        Observer.Expect('item stored', 'rows 20000:NEW:0');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'rows 20000:NEW:0');
        Observer.Expect('item shown', 'line=20000 item=NEW qty=0');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', '');
        Observer.Expect('qty stored', 'rows 20000:NEW:0');
        Observer.Expect('qty read ok', 'true');
        Observer.Expect('qty read log', '');
        Observer.Expect('qty read stored', 'rows 20000:NEW:0');
        Observer.Expect('qty shown', 'line=20000 item=NEW qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.MODR(20000 NEW q=7) T.MOD(20000 NEW q=7)');
        Observer.Expect('close stored', 'rows 20000:NEW:7');
        Observer.Verify();
    end;






    [Test]
    procedure DocNC_0Rows_VAL_UpdateFalse()
    begin
        Initialize(0, false, 'VAL');
        RunDocNC();
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', '');
        Observer.Expect('new stored', 'rows');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW x=) L.V.end(0 NEW)');
        Observer.Expect('item stored', 'rows');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'rows');
        Observer.Expect('item shown', 'line=0 item= qty=0');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', '');
        Observer.Expect('qty stored', 'rows');
        Observer.Expect('qty read ok', 'true');
        Observer.Expect('qty read log', '');
        Observer.Expect('qty read stored', 'rows');
        Observer.Expect('qty shown', 'line=0 item= qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.INSR(10000  q=7) T.INS(10000  q=7)');
        Observer.Expect('close stored', 'rows 10000::7');
        Observer.Verify();
    end;






    [Test]
    procedure DocNC_0Rows_INSR_UpdateTrue()
    begin
        Initialize(0, true, 'INSR');
        RunDocNC();
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', '');
        Observer.Expect('new stored', 'rows');
        Observer.Expect('item ok', 'false');
        Observer.Expect('item|text', 'Validation error for Field: ItemF,  Message = ''The record in table NPX NR Line already exists. Identification fields and values: Doc No.=''H1'',Line No.=''20000''''');
        Observer.Expect('item|code', 'TestValidation');
        Observer.Expect('item log', 'L.V(0 NEW x=) L.INSR(20000 NEW q=0) L.INSR(20000 NEW q=0) T.INS(20000 NEW q=0) L.INSR.upd.end T.INS(20000 NEW q=0) L.V.end(20000 NEW)');
        Observer.Expect('item stored', 'rows 20000:NEW:0');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'rows 20000:NEW:0');
        Observer.Expect('item shown', 'line=0 item= qty=0');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', 'L.V(0 NEW x=) L.INSR(30000 NEW q=7) L.INSR(30000 NEW q=7) T.INS(30000 NEW q=7) L.INSR.upd.end T.INS(30000 NEW q=7) L.V.end(30000 NEW)');
        Observer.Expect('qty stored', 'rows 20000:NEW:0 30000:NEW:7');
        Observer.Expect('qty read ok', 'true');
        Observer.Expect('qty read log', '');
        Observer.Expect('qty read stored', 'rows 20000:NEW:0 30000:NEW:7');
        Observer.Expect('qty shown', 'line=0 item= qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.INSR(25000  q=7) T.INS(25000  q=7) L.V(25000 NEW x=) L.MODR(25000 NEW q=7) T.MOD(25000 NEW q=7) L.V.end(25000 NEW)');
        Observer.Expect('close stored', 'rows 20000:NEW:0 25000:NEW:7 30000:NEW:7');
        Observer.Verify();
    end;






    [Test]
    procedure DocNC_0Rows_INSR_UpdateFalse()
    begin
        Initialize(0, false, 'INSR');
        RunDocNC();
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', '');
        Observer.Expect('new stored', 'rows');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW x=) L.INSR(20000 NEW q=0) L.INSR.upd.end T.INS(20000 NEW q=0) L.V.end(20000 NEW) L.AGR(20000 NEW q=0 x=0)');
        Observer.Expect('item stored', 'rows 20000:NEW:0');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'rows 20000:NEW:0');
        Observer.Expect('item shown', 'line=20000 item=NEW qty=0');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', '');
        Observer.Expect('qty stored', 'rows 20000:NEW:0');
        Observer.Expect('qty read ok', 'true');
        Observer.Expect('qty read log', '');
        Observer.Expect('qty read stored', 'rows 20000:NEW:0');
        Observer.Expect('qty shown', 'line=20000 item=NEW qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.MODR(20000 NEW q=7) T.MOD(20000 NEW q=7)');
        Observer.Expect('close stored', 'rows 20000:NEW:7');
        Observer.Verify();
    end;






    [Test]
    procedure DocNC_0Rows_AGR_UpdateTrue()
    begin
        Initialize(0, true, 'AGR');
        RunDocNC();
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', '');
        Observer.Expect('new stored', 'rows');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW x=) L.INSR(20000 NEW q=0) T.INS(20000 NEW q=0) L.V.end(20000 NEW) L.AGR(20000 NEW q=0 x=0) L.MODR(20000 NEW q=0) T.MOD(20000 NEW q=0) L.AGR.upd.end');
        Observer.Expect('item stored', 'rows 20000:NEW:0');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'rows 20000:NEW:0');
        Observer.Expect('item shown', 'line=20000 item=NEW qty=0');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', '');
        Observer.Expect('qty stored', 'rows 20000:NEW:0');
        Observer.Expect('qty read ok', 'true');
        Observer.Expect('qty read log', '');
        Observer.Expect('qty read stored', 'rows 20000:NEW:0');
        Observer.Expect('qty shown', 'line=20000 item=NEW qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.MODR(20000 NEW q=7) T.MOD(20000 NEW q=7)');
        Observer.Expect('close stored', 'rows 20000:NEW:7');
        Observer.Verify();
    end;






    [Test]
    procedure DocNC_0Rows_AGR_UpdateFalse()
    begin
        Initialize(0, false, 'AGR');
        RunDocNC();
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', '');
        Observer.Expect('new stored', 'rows');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW x=) L.INSR(20000 NEW q=0) T.INS(20000 NEW q=0) L.V.end(20000 NEW) L.AGR(20000 NEW q=0 x=0) L.AGR.upd.end');
        Observer.Expect('item stored', 'rows 20000:NEW:0');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'rows 20000:NEW:0');
        Observer.Expect('item shown', 'line=20000 item=NEW qty=0');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', '');
        Observer.Expect('qty stored', 'rows 20000:NEW:0');
        Observer.Expect('qty read ok', 'true');
        Observer.Expect('qty read log', '');
        Observer.Expect('qty read stored', 'rows 20000:NEW:0');
        Observer.Expect('qty shown', 'line=20000 item=NEW qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.MODR(20000 NEW q=7) T.MOD(20000 NEW q=7)');
        Observer.Expect('close stored', 'rows 20000:NEW:7');
        Observer.Verify();
    end;






    [Test]
    procedure DocNC_1Rows_VAL_UpdateTrue()
    begin
        Initialize(1, true, 'VAL');
        RunDocNC();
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
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', '');
        Observer.Expect('qty stored', 'rows 10000:R1:1 20000:NEW:0');
        Observer.Expect('qty read ok', 'true');
        Observer.Expect('qty read log', '');
        Observer.Expect('qty read stored', 'rows 10000:R1:1 20000:NEW:0');
        Observer.Expect('qty shown', 'line=20000 item=NEW qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.AGR(20000 NEW q=0 x=10000) L.MODR(20000 NEW q=7) T.MOD(20000 NEW q=7)');
        Observer.Expect('close stored', 'rows 10000:R1:1 20000:NEW:7');
        Observer.Verify();
    end;






    [Test]
    procedure DocNC_1Rows_VAL_UpdateFalse()
    begin
        Initialize(1, false, 'VAL');
        RunDocNC();
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', '');
        Observer.Expect('new stored', 'rows 10000:R1:1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW x=) L.V.end(0 NEW) L.AGR(10000 R1 q=1 x=0) L.AGR(10000 R1 q=1 x=10000)');
        Observer.Expect('item stored', 'rows 10000:R1:1');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'rows 10000:R1:1');
        Observer.Expect('item shown', 'line=0 item= qty=0');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', '');
        Observer.Expect('qty stored', 'rows 10000:R1:1');
        Observer.Expect('qty read ok', 'true');
        Observer.Expect('qty read log', '');
        Observer.Expect('qty read stored', 'rows 10000:R1:1');
        Observer.Expect('qty shown', 'line=0 item= qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.INSR(20000  q=7) T.INS(20000  q=7)');
        Observer.Expect('close stored', 'rows 10000:R1:1 20000::7');
        Observer.Verify();
    end;






    [Test]
    procedure DocNC_1Rows_INSR_UpdateTrue()
    begin
        Initialize(1, true, 'INSR');
        RunDocNC();
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', '');
        Observer.Expect('new stored', 'rows 10000:R1:1');
        Observer.Expect('item ok', 'false');
        Observer.Expect('item|text', 'Validation error for Field: ItemF,  Message = ''The record in table NPX NR Line already exists. Identification fields and values: Doc No.=''H1'',Line No.=''20000''''');
        Observer.Expect('item|code', 'TestValidation');
        Observer.Expect('item log', 'L.V(0 NEW x=) L.INSR(20000 NEW q=0) L.INSR(20000 NEW q=0) T.INS(20000 NEW q=0) L.INSR.upd.end T.INS(20000 NEW q=0) L.V.end(20000 NEW)');
        Observer.Expect('item stored', 'rows 10000:R1:1 20000:NEW:0');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'rows 10000:R1:1 20000:NEW:0');
        Observer.Expect('item shown', 'line=0 item= qty=0');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', 'L.V(0 NEW x=) L.INSR(30000 NEW q=7) L.INSR(30000 NEW q=7) T.INS(30000 NEW q=7) L.INSR.upd.end T.INS(30000 NEW q=7) L.V.end(30000 NEW)');
        Observer.Expect('qty stored', 'rows 10000:R1:1 20000:NEW:0 30000:NEW:7');
        Observer.Expect('qty read ok', 'true');
        Observer.Expect('qty read log', '');
        Observer.Expect('qty read stored', 'rows 10000:R1:1 20000:NEW:0 30000:NEW:7');
        Observer.Expect('qty shown', 'line=0 item= qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.INSR(25000  q=7) T.INS(25000  q=7) L.V(25000 NEW x=) L.MODR(25000 NEW q=7) T.MOD(25000 NEW q=7) L.V.end(25000 NEW)');
        Observer.Expect('close stored', 'rows 10000:R1:1 20000:NEW:0 25000:NEW:7 30000:NEW:7');
        Observer.Verify();
    end;






    [Test]
    procedure DocNC_1Rows_INSR_UpdateFalse()
    begin
        Initialize(1, false, 'INSR');
        RunDocNC();
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', '');
        Observer.Expect('new stored', 'rows 10000:R1:1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW x=) L.INSR(20000 NEW q=0) L.INSR.upd.end T.INS(20000 NEW q=0) L.V.end(20000 NEW) L.AGR(20000 NEW q=0 x=0) L.AGR(10000 R1 q=1 x=20000)');
        Observer.Expect('item stored', 'rows 10000:R1:1 20000:NEW:0');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'rows 10000:R1:1 20000:NEW:0');
        Observer.Expect('item shown', 'line=20000 item=NEW qty=0');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', '');
        Observer.Expect('qty stored', 'rows 10000:R1:1 20000:NEW:0');
        Observer.Expect('qty read ok', 'true');
        Observer.Expect('qty read log', '');
        Observer.Expect('qty read stored', 'rows 10000:R1:1 20000:NEW:0');
        Observer.Expect('qty shown', 'line=20000 item=NEW qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.AGR(20000 NEW q=0 x=10000) L.MODR(20000 NEW q=7) T.MOD(20000 NEW q=7)');
        Observer.Expect('close stored', 'rows 10000:R1:1 20000:NEW:7');
        Observer.Verify();
    end;






    [Test]
    procedure DocNC_1Rows_AGR_UpdateTrue()
    begin
        Initialize(1, true, 'AGR');
        RunDocNC();
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', '');
        Observer.Expect('new stored', 'rows 10000:R1:1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW x=) L.INSR(20000 NEW q=0) T.INS(20000 NEW q=0) L.V.end(20000 NEW) L.AGR(20000 NEW q=0 x=0) L.MODR(20000 NEW q=0) T.MOD(20000 NEW q=0) L.AGR.upd.end L.AGR(10000 R1 q=1 x=20000)');
        Observer.Expect('item stored', 'rows 10000:R1:1 20000:NEW:0');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'rows 10000:R1:1 20000:NEW:0');
        Observer.Expect('item shown', 'line=20000 item=NEW qty=0');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', '');
        Observer.Expect('qty stored', 'rows 10000:R1:1 20000:NEW:0');
        Observer.Expect('qty read ok', 'true');
        Observer.Expect('qty read log', '');
        Observer.Expect('qty read stored', 'rows 10000:R1:1 20000:NEW:0');
        Observer.Expect('qty shown', 'line=20000 item=NEW qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.AGR(20000 NEW q=0 x=10000) L.MODR(20000 NEW q=7) T.MOD(20000 NEW q=7)');
        Observer.Expect('close stored', 'rows 10000:R1:1 20000:NEW:7');
        Observer.Verify();
    end;






    [Test]
    procedure DocNC_1Rows_AGR_UpdateFalse()
    begin
        Initialize(1, false, 'AGR');
        RunDocNC();
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', '');
        Observer.Expect('new stored', 'rows 10000:R1:1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW x=) L.INSR(20000 NEW q=0) T.INS(20000 NEW q=0) L.V.end(20000 NEW) L.AGR(20000 NEW q=0 x=0) L.AGR.upd.end L.AGR(10000 R1 q=1 x=20000)');
        Observer.Expect('item stored', 'rows 10000:R1:1 20000:NEW:0');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'rows 10000:R1:1 20000:NEW:0');
        Observer.Expect('item shown', 'line=20000 item=NEW qty=0');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', '');
        Observer.Expect('qty stored', 'rows 10000:R1:1 20000:NEW:0');
        Observer.Expect('qty read ok', 'true');
        Observer.Expect('qty read log', '');
        Observer.Expect('qty read stored', 'rows 10000:R1:1 20000:NEW:0');
        Observer.Expect('qty shown', 'line=20000 item=NEW qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.AGR(20000 NEW q=0 x=10000) L.MODR(20000 NEW q=7) T.MOD(20000 NEW q=7)');
        Observer.Expect('close stored', 'rows 10000:R1:1 20000:NEW:7');
        Observer.Verify();
    end;






    [Test]
    procedure DocNC_2Rows_VAL_UpdateTrue()
    begin
        Initialize(2, true, 'VAL');
        RunDocNC();
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', '');
        Observer.Expect('new stored', 'rows 10000:R1:1 20000:R2:2');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW x=) L.INSR(15000 NEW q=0) T.INS(15000 NEW q=0) L.V.end(15000 NEW) L.AGR(15000 NEW q=0 x=0) L.AGR(20000 R2 q=2 x=15000) L.AGR(15000 NEW q=0 x=20000) L.AGR(10000 R1 q=1 x=15000)');
        Observer.Expect('item stored', 'rows 10000:R1:1 15000:NEW:0 20000:R2:2');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'rows 10000:R1:1 15000:NEW:0 20000:R2:2');
        Observer.Expect('item shown', 'line=15000 item=NEW qty=0');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', '');
        Observer.Expect('qty stored', 'rows 10000:R1:1 15000:NEW:0 20000:R2:2');
        Observer.Expect('qty read ok', 'true');
        Observer.Expect('qty read log', '');
        Observer.Expect('qty read stored', 'rows 10000:R1:1 15000:NEW:0 20000:R2:2');
        Observer.Expect('qty shown', 'line=15000 item=NEW qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.AGR(15000 NEW q=0 x=10000) L.MODR(15000 NEW q=7) T.MOD(15000 NEW q=7)');
        Observer.Expect('close stored', 'rows 10000:R1:1 15000:NEW:7 20000:R2:2');
        Observer.Verify();
    end;






    [Test]
    procedure DocNC_2Rows_VAL_UpdateFalse()
    begin
        Initialize(2, false, 'VAL');
        RunDocNC();
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', '');
        Observer.Expect('new stored', 'rows 10000:R1:1 20000:R2:2');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW x=) L.V.end(0 NEW) L.AGR(10000 R1 q=1 x=0) L.AGR(10000 R1 q=1 x=10000) L.AGR(20000 R2 q=2 x=10000) L.AGR(10000 R1 q=1 x=20000)');
        Observer.Expect('item stored', 'rows 10000:R1:1 20000:R2:2');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'rows 10000:R1:1 20000:R2:2');
        Observer.Expect('item shown', 'line=0 item= qty=0');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', '');
        Observer.Expect('qty stored', 'rows 10000:R1:1 20000:R2:2');
        Observer.Expect('qty read ok', 'true');
        Observer.Expect('qty read log', '');
        Observer.Expect('qty read stored', 'rows 10000:R1:1 20000:R2:2');
        Observer.Expect('qty shown', 'line=0 item= qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.INSR(30000  q=7) T.INS(30000  q=7)');
        Observer.Expect('close stored', 'rows 10000:R1:1 20000:R2:2 30000::7');
        Observer.Verify();
    end;






    [Test]
    procedure DocNC_2Rows_INSR_UpdateTrue()
    begin
        Initialize(2, true, 'INSR');
        RunDocNC();
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', '');
        Observer.Expect('new stored', 'rows 10000:R1:1 20000:R2:2');
        Observer.Expect('item ok', 'false');
        Observer.Expect('item|text', 'Validation error for Field: ItemF,  Message = ''The record in table NPX NR Line already exists. Identification fields and values: Doc No.=''H1'',Line No.=''15000''''');
        Observer.Expect('item|code', 'TestValidation');
        Observer.Expect('item log', 'L.V(0 NEW x=) L.INSR(15000 NEW q=0) L.INSR(15000 NEW q=0) T.INS(15000 NEW q=0) L.INSR.upd.end T.INS(15000 NEW q=0) L.V.end(15000 NEW)');
        Observer.Expect('item stored', 'rows 10000:R1:1 15000:NEW:0 20000:R2:2');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'rows 10000:R1:1 15000:NEW:0 20000:R2:2');
        Observer.Expect('item shown', 'line=0 item= qty=0');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', 'L.V(0 NEW x=) L.INSR(17500 NEW q=7) L.INSR(17500 NEW q=7) T.INS(17500 NEW q=7) L.INSR.upd.end T.INS(17500 NEW q=7) L.V.end(17500 NEW)');
        Observer.Expect('qty stored', 'rows 10000:R1:1 15000:NEW:0 17500:NEW:7 20000:R2:2');
        Observer.Expect('qty read ok', 'true');
        Observer.Expect('qty read log', '');
        Observer.Expect('qty read stored', 'rows 10000:R1:1 15000:NEW:0 17500:NEW:7 20000:R2:2');
        Observer.Expect('qty shown', 'line=0 item= qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.INSR(16250  q=7) T.INS(16250  q=7) L.V(16250 NEW x=) L.MODR(16250 NEW q=7) T.MOD(16250 NEW q=7) L.V.end(16250 NEW)');
        Observer.Expect('close stored', 'rows 10000:R1:1 15000:NEW:0 16250:NEW:7 17500:NEW:7 20000:R2:2');
        Observer.Verify();
    end;






    [Test]
    procedure DocNC_2Rows_INSR_UpdateFalse()
    begin
        Initialize(2, false, 'INSR');
        RunDocNC();
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', '');
        Observer.Expect('new stored', 'rows 10000:R1:1 20000:R2:2');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW x=) L.INSR(15000 NEW q=0) L.INSR.upd.end T.INS(15000 NEW q=0) L.V.end(15000 NEW) L.AGR(15000 NEW q=0 x=0) L.AGR(20000 R2 q=2 x=15000) L.AGR(15000 NEW q=0 x=20000) L.AGR(10000 R1 q=1 x=15000)');
        Observer.Expect('item stored', 'rows 10000:R1:1 15000:NEW:0 20000:R2:2');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'rows 10000:R1:1 15000:NEW:0 20000:R2:2');
        Observer.Expect('item shown', 'line=15000 item=NEW qty=0');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', '');
        Observer.Expect('qty stored', 'rows 10000:R1:1 15000:NEW:0 20000:R2:2');
        Observer.Expect('qty read ok', 'true');
        Observer.Expect('qty read log', '');
        Observer.Expect('qty read stored', 'rows 10000:R1:1 15000:NEW:0 20000:R2:2');
        Observer.Expect('qty shown', 'line=15000 item=NEW qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.AGR(15000 NEW q=0 x=10000) L.MODR(15000 NEW q=7) T.MOD(15000 NEW q=7)');
        Observer.Expect('close stored', 'rows 10000:R1:1 15000:NEW:7 20000:R2:2');
        Observer.Verify();
    end;






    [Test]
    procedure DocNC_2Rows_AGR_UpdateTrue()
    begin
        Initialize(2, true, 'AGR');
        RunDocNC();
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', '');
        Observer.Expect('new stored', 'rows 10000:R1:1 20000:R2:2');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW x=) L.INSR(15000 NEW q=0) T.INS(15000 NEW q=0) L.V.end(15000 NEW) L.AGR(15000 NEW q=0 x=0) L.MODR(15000 NEW q=0) T.MOD(15000 NEW q=0) L.AGR.upd.end L.AGR(20000 R2 q=2 x=15000) L.AGR(15000 NEW q=0 x=20000) L.AGR(10000 R1 q=1 x=15000)');
        Observer.Expect('item stored', 'rows 10000:R1:1 15000:NEW:0 20000:R2:2');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'rows 10000:R1:1 15000:NEW:0 20000:R2:2');
        Observer.Expect('item shown', 'line=15000 item=NEW qty=0');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', '');
        Observer.Expect('qty stored', 'rows 10000:R1:1 15000:NEW:0 20000:R2:2');
        Observer.Expect('qty read ok', 'true');
        Observer.Expect('qty read log', '');
        Observer.Expect('qty read stored', 'rows 10000:R1:1 15000:NEW:0 20000:R2:2');
        Observer.Expect('qty shown', 'line=15000 item=NEW qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.AGR(15000 NEW q=0 x=10000) L.MODR(15000 NEW q=7) T.MOD(15000 NEW q=7)');
        Observer.Expect('close stored', 'rows 10000:R1:1 15000:NEW:7 20000:R2:2');
        Observer.Verify();
    end;






    [Test]
    procedure DocNC_2Rows_AGR_UpdateFalse()
    begin
        Initialize(2, false, 'AGR');
        RunDocNC();
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', '');
        Observer.Expect('new stored', 'rows 10000:R1:1 20000:R2:2');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW x=) L.INSR(15000 NEW q=0) T.INS(15000 NEW q=0) L.V.end(15000 NEW) L.AGR(15000 NEW q=0 x=0) L.AGR.upd.end L.AGR(20000 R2 q=2 x=15000) L.AGR(15000 NEW q=0 x=20000) L.AGR(10000 R1 q=1 x=15000)');
        Observer.Expect('item stored', 'rows 10000:R1:1 15000:NEW:0 20000:R2:2');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'rows 10000:R1:1 15000:NEW:0 20000:R2:2');
        Observer.Expect('item shown', 'line=15000 item=NEW qty=0');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', '');
        Observer.Expect('qty stored', 'rows 10000:R1:1 15000:NEW:0 20000:R2:2');
        Observer.Expect('qty read ok', 'true');
        Observer.Expect('qty read log', '');
        Observer.Expect('qty read stored', 'rows 10000:R1:1 15000:NEW:0 20000:R2:2');
        Observer.Expect('qty shown', 'line=15000 item=NEW qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.AGR(15000 NEW q=0 x=10000) L.MODR(15000 NEW q=7) T.MOD(15000 NEW q=7)');
        Observer.Expect('close stored', 'rows 10000:R1:1 15000:NEW:7 20000:R2:2');
        Observer.Verify();
    end;






    [Test]
    procedure PlusNC_0Rows_VAL_UpdateTrue()
    begin
        Initialize(0, true, 'VAL');
        RunPlusNC();
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', '');
        Observer.Expect('new stored', 'rows');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW x=) L.INSR(20000 NEW q=0) T.INS(20000 NEW q=0) L.V.end(20000 NEW) L.AGR(20000 NEW q=0 x=0)');
        Observer.Expect('item stored', 'rows 20000:NEW:0');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'rows 20000:NEW:0');
        Observer.Expect('item shown', 'line=20000 item=NEW qty=0');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', '');
        Observer.Expect('qty stored', 'rows 20000:NEW:0');
        Observer.Expect('qty read ok', 'true');
        Observer.Expect('qty read log', '');
        Observer.Expect('qty read stored', 'rows 20000:NEW:0');
        Observer.Expect('qty shown', 'line=20000 item=NEW qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.MODR(20000 NEW q=7) T.MOD(20000 NEW q=7)');
        Observer.Expect('close stored', 'rows 20000:NEW:7');
        Observer.Verify();
    end;






    [Test]
    procedure PlusNC_0Rows_VAL_UpdateFalse()
    begin
        Initialize(0, false, 'VAL');
        RunPlusNC();
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', '');
        Observer.Expect('new stored', 'rows');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW x=) L.V.end(0 NEW)');
        Observer.Expect('item stored', 'rows');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'rows');
        Observer.Expect('item shown', 'line=0 item= qty=0');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', '');
        Observer.Expect('qty stored', 'rows');
        Observer.Expect('qty read ok', 'true');
        Observer.Expect('qty read log', '');
        Observer.Expect('qty read stored', 'rows');
        Observer.Expect('qty shown', 'line=0 item= qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.INSR(10000  q=7) T.INS(10000  q=7)');
        Observer.Expect('close stored', 'rows 10000::7');
        Observer.Verify();
    end;






    [Test]
    procedure PlusNC_0Rows_INSR_UpdateTrue()
    begin
        Initialize(0, true, 'INSR');
        RunPlusNC();
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', '');
        Observer.Expect('new stored', 'rows');
        Observer.Expect('item ok', 'false');
        Observer.Expect('item|text', 'Validation error for Field: ItemF,  Message = ''The record in table NPX NR Line already exists. Identification fields and values: Doc No.=''H1'',Line No.=''20000''''');
        Observer.Expect('item|code', 'TestValidation');
        Observer.Expect('item log', 'L.V(0 NEW x=) L.INSR(20000 NEW q=0) L.INSR(20000 NEW q=0) T.INS(20000 NEW q=0) L.INSR.upd.end T.INS(20000 NEW q=0) L.V.end(20000 NEW)');
        Observer.Expect('item stored', 'rows 20000:NEW:0');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'rows 20000:NEW:0');
        Observer.Expect('item shown', 'line=0 item= qty=0');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', 'L.V(0 NEW x=) L.INSR(30000 NEW q=7) L.INSR(30000 NEW q=7) T.INS(30000 NEW q=7) L.INSR.upd.end T.INS(30000 NEW q=7) L.V.end(30000 NEW)');
        Observer.Expect('qty stored', 'rows 20000:NEW:0 30000:NEW:7');
        Observer.Expect('qty read ok', 'true');
        Observer.Expect('qty read log', '');
        Observer.Expect('qty read stored', 'rows 20000:NEW:0 30000:NEW:7');
        Observer.Expect('qty shown', 'line=0 item= qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.INSR(25000  q=7) T.INS(25000  q=7) L.V(25000 NEW x=) L.MODR(25000 NEW q=7) T.MOD(25000 NEW q=7) L.V.end(25000 NEW)');
        Observer.Expect('close stored', 'rows 20000:NEW:0 25000:NEW:7 30000:NEW:7');
        Observer.Verify();
    end;






    [Test]
    procedure PlusNC_0Rows_INSR_UpdateFalse()
    begin
        Initialize(0, false, 'INSR');
        RunPlusNC();
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', '');
        Observer.Expect('new stored', 'rows');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW x=) L.INSR(20000 NEW q=0) L.INSR.upd.end T.INS(20000 NEW q=0) L.V.end(20000 NEW) L.AGR(20000 NEW q=0 x=0)');
        Observer.Expect('item stored', 'rows 20000:NEW:0');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'rows 20000:NEW:0');
        Observer.Expect('item shown', 'line=20000 item=NEW qty=0');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', '');
        Observer.Expect('qty stored', 'rows 20000:NEW:0');
        Observer.Expect('qty read ok', 'true');
        Observer.Expect('qty read log', '');
        Observer.Expect('qty read stored', 'rows 20000:NEW:0');
        Observer.Expect('qty shown', 'line=20000 item=NEW qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.MODR(20000 NEW q=7) T.MOD(20000 NEW q=7)');
        Observer.Expect('close stored', 'rows 20000:NEW:7');
        Observer.Verify();
    end;






    [Test]
    procedure PlusNC_0Rows_AGR_UpdateTrue()
    begin
        Initialize(0, true, 'AGR');
        RunPlusNC();
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', '');
        Observer.Expect('new stored', 'rows');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW x=) L.INSR(20000 NEW q=0) T.INS(20000 NEW q=0) L.V.end(20000 NEW) L.AGR(20000 NEW q=0 x=0) L.MODR(20000 NEW q=0) T.MOD(20000 NEW q=0) L.AGR.upd.end');
        Observer.Expect('item stored', 'rows 20000:NEW:0');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'rows 20000:NEW:0');
        Observer.Expect('item shown', 'line=20000 item=NEW qty=0');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', '');
        Observer.Expect('qty stored', 'rows 20000:NEW:0');
        Observer.Expect('qty read ok', 'true');
        Observer.Expect('qty read log', '');
        Observer.Expect('qty read stored', 'rows 20000:NEW:0');
        Observer.Expect('qty shown', 'line=20000 item=NEW qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.MODR(20000 NEW q=7) T.MOD(20000 NEW q=7)');
        Observer.Expect('close stored', 'rows 20000:NEW:7');
        Observer.Verify();
    end;






    [Test]
    procedure PlusNC_0Rows_AGR_UpdateFalse()
    begin
        Initialize(0, false, 'AGR');
        RunPlusNC();
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', '');
        Observer.Expect('new stored', 'rows');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW x=) L.INSR(20000 NEW q=0) T.INS(20000 NEW q=0) L.V.end(20000 NEW) L.AGR(20000 NEW q=0 x=0) L.AGR.upd.end');
        Observer.Expect('item stored', 'rows 20000:NEW:0');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'rows 20000:NEW:0');
        Observer.Expect('item shown', 'line=20000 item=NEW qty=0');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', '');
        Observer.Expect('qty stored', 'rows 20000:NEW:0');
        Observer.Expect('qty read ok', 'true');
        Observer.Expect('qty read log', '');
        Observer.Expect('qty read stored', 'rows 20000:NEW:0');
        Observer.Expect('qty shown', 'line=20000 item=NEW qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.MODR(20000 NEW q=7) T.MOD(20000 NEW q=7)');
        Observer.Expect('close stored', 'rows 20000:NEW:7');
        Observer.Verify();
    end;






    [Test]
    procedure PlusNC_1Rows_VAL_UpdateTrue()
    begin
        Initialize(1, true, 'VAL');
        RunPlusNC();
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
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', '');
        Observer.Expect('qty stored', 'rows 10000:R1:1 20000:NEW:0');
        Observer.Expect('qty read ok', 'true');
        Observer.Expect('qty read log', '');
        Observer.Expect('qty read stored', 'rows 10000:R1:1 20000:NEW:0');
        Observer.Expect('qty shown', 'line=20000 item=NEW qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.AGR(20000 NEW q=0 x=10000) L.MODR(20000 NEW q=7) T.MOD(20000 NEW q=7)');
        Observer.Expect('close stored', 'rows 10000:R1:1 20000:NEW:7');
        Observer.Verify();
    end;






    [Test]
    procedure PlusNC_1Rows_VAL_UpdateFalse()
    begin
        Initialize(1, false, 'VAL');
        RunPlusNC();
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', '');
        Observer.Expect('new stored', 'rows 10000:R1:1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW x=) L.V.end(0 NEW) L.AGR(10000 R1 q=1 x=0) L.AGR(10000 R1 q=1 x=10000)');
        Observer.Expect('item stored', 'rows 10000:R1:1');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'rows 10000:R1:1');
        Observer.Expect('item shown', 'line=0 item= qty=0');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', '');
        Observer.Expect('qty stored', 'rows 10000:R1:1');
        Observer.Expect('qty read ok', 'true');
        Observer.Expect('qty read log', '');
        Observer.Expect('qty read stored', 'rows 10000:R1:1');
        Observer.Expect('qty shown', 'line=0 item= qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.INSR(20000  q=7) T.INS(20000  q=7)');
        Observer.Expect('close stored', 'rows 10000:R1:1 20000::7');
        Observer.Verify();
    end;






    [Test]
    procedure PlusNC_1Rows_INSR_UpdateTrue()
    begin
        Initialize(1, true, 'INSR');
        RunPlusNC();
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', '');
        Observer.Expect('new stored', 'rows 10000:R1:1');
        Observer.Expect('item ok', 'false');
        Observer.Expect('item|text', 'Validation error for Field: ItemF,  Message = ''The record in table NPX NR Line already exists. Identification fields and values: Doc No.=''H1'',Line No.=''20000''''');
        Observer.Expect('item|code', 'TestValidation');
        Observer.Expect('item log', 'L.V(0 NEW x=) L.INSR(20000 NEW q=0) L.INSR(20000 NEW q=0) T.INS(20000 NEW q=0) L.INSR.upd.end T.INS(20000 NEW q=0) L.V.end(20000 NEW)');
        Observer.Expect('item stored', 'rows 10000:R1:1 20000:NEW:0');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'rows 10000:R1:1 20000:NEW:0');
        Observer.Expect('item shown', 'line=0 item= qty=0');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', 'L.V(0 NEW x=) L.INSR(30000 NEW q=7) L.INSR(30000 NEW q=7) T.INS(30000 NEW q=7) L.INSR.upd.end T.INS(30000 NEW q=7) L.V.end(30000 NEW)');
        Observer.Expect('qty stored', 'rows 10000:R1:1 20000:NEW:0 30000:NEW:7');
        Observer.Expect('qty read ok', 'true');
        Observer.Expect('qty read log', '');
        Observer.Expect('qty read stored', 'rows 10000:R1:1 20000:NEW:0 30000:NEW:7');
        Observer.Expect('qty shown', 'line=0 item= qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.INSR(25000  q=7) T.INS(25000  q=7) L.V(25000 NEW x=) L.MODR(25000 NEW q=7) T.MOD(25000 NEW q=7) L.V.end(25000 NEW)');
        Observer.Expect('close stored', 'rows 10000:R1:1 20000:NEW:0 25000:NEW:7 30000:NEW:7');
        Observer.Verify();
    end;






    [Test]
    procedure PlusNC_1Rows_INSR_UpdateFalse()
    begin
        Initialize(1, false, 'INSR');
        RunPlusNC();
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', '');
        Observer.Expect('new stored', 'rows 10000:R1:1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW x=) L.INSR(20000 NEW q=0) L.INSR.upd.end T.INS(20000 NEW q=0) L.V.end(20000 NEW) L.AGR(20000 NEW q=0 x=0) L.AGR(10000 R1 q=1 x=20000)');
        Observer.Expect('item stored', 'rows 10000:R1:1 20000:NEW:0');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'rows 10000:R1:1 20000:NEW:0');
        Observer.Expect('item shown', 'line=20000 item=NEW qty=0');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', '');
        Observer.Expect('qty stored', 'rows 10000:R1:1 20000:NEW:0');
        Observer.Expect('qty read ok', 'true');
        Observer.Expect('qty read log', '');
        Observer.Expect('qty read stored', 'rows 10000:R1:1 20000:NEW:0');
        Observer.Expect('qty shown', 'line=20000 item=NEW qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.AGR(20000 NEW q=0 x=10000) L.MODR(20000 NEW q=7) T.MOD(20000 NEW q=7)');
        Observer.Expect('close stored', 'rows 10000:R1:1 20000:NEW:7');
        Observer.Verify();
    end;






    [Test]
    procedure PlusNC_1Rows_AGR_UpdateTrue()
    begin
        Initialize(1, true, 'AGR');
        RunPlusNC();
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', '');
        Observer.Expect('new stored', 'rows 10000:R1:1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW x=) L.INSR(20000 NEW q=0) T.INS(20000 NEW q=0) L.V.end(20000 NEW) L.AGR(20000 NEW q=0 x=0) L.MODR(20000 NEW q=0) T.MOD(20000 NEW q=0) L.AGR.upd.end L.AGR(10000 R1 q=1 x=20000)');
        Observer.Expect('item stored', 'rows 10000:R1:1 20000:NEW:0');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'rows 10000:R1:1 20000:NEW:0');
        Observer.Expect('item shown', 'line=20000 item=NEW qty=0');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', '');
        Observer.Expect('qty stored', 'rows 10000:R1:1 20000:NEW:0');
        Observer.Expect('qty read ok', 'true');
        Observer.Expect('qty read log', '');
        Observer.Expect('qty read stored', 'rows 10000:R1:1 20000:NEW:0');
        Observer.Expect('qty shown', 'line=20000 item=NEW qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.AGR(20000 NEW q=0 x=10000) L.MODR(20000 NEW q=7) T.MOD(20000 NEW q=7)');
        Observer.Expect('close stored', 'rows 10000:R1:1 20000:NEW:7');
        Observer.Verify();
    end;






    [Test]
    procedure PlusNC_1Rows_AGR_UpdateFalse()
    begin
        Initialize(1, false, 'AGR');
        RunPlusNC();
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', '');
        Observer.Expect('new stored', 'rows 10000:R1:1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW x=) L.INSR(20000 NEW q=0) T.INS(20000 NEW q=0) L.V.end(20000 NEW) L.AGR(20000 NEW q=0 x=0) L.AGR.upd.end L.AGR(10000 R1 q=1 x=20000)');
        Observer.Expect('item stored', 'rows 10000:R1:1 20000:NEW:0');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'rows 10000:R1:1 20000:NEW:0');
        Observer.Expect('item shown', 'line=20000 item=NEW qty=0');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', '');
        Observer.Expect('qty stored', 'rows 10000:R1:1 20000:NEW:0');
        Observer.Expect('qty read ok', 'true');
        Observer.Expect('qty read log', '');
        Observer.Expect('qty read stored', 'rows 10000:R1:1 20000:NEW:0');
        Observer.Expect('qty shown', 'line=20000 item=NEW qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.AGR(20000 NEW q=0 x=10000) L.MODR(20000 NEW q=7) T.MOD(20000 NEW q=7)');
        Observer.Expect('close stored', 'rows 10000:R1:1 20000:NEW:7');
        Observer.Verify();
    end;






    [Test]
    procedure PlusNC_2Rows_VAL_UpdateTrue()
    begin
        Initialize(2, true, 'VAL');
        RunPlusNC();
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', '');
        Observer.Expect('new stored', 'rows 10000:R1:1 20000:R2:2');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW x=) L.INSR(15000 NEW q=0) T.INS(15000 NEW q=0) L.V.end(15000 NEW) L.AGR(15000 NEW q=0 x=0) L.AGR(20000 R2 q=2 x=15000) L.AGR(15000 NEW q=0 x=20000) L.AGR(10000 R1 q=1 x=15000)');
        Observer.Expect('item stored', 'rows 10000:R1:1 15000:NEW:0 20000:R2:2');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'rows 10000:R1:1 15000:NEW:0 20000:R2:2');
        Observer.Expect('item shown', 'line=15000 item=NEW qty=0');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', '');
        Observer.Expect('qty stored', 'rows 10000:R1:1 15000:NEW:0 20000:R2:2');
        Observer.Expect('qty read ok', 'true');
        Observer.Expect('qty read log', '');
        Observer.Expect('qty read stored', 'rows 10000:R1:1 15000:NEW:0 20000:R2:2');
        Observer.Expect('qty shown', 'line=15000 item=NEW qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.AGR(15000 NEW q=0 x=10000) L.MODR(15000 NEW q=7) T.MOD(15000 NEW q=7)');
        Observer.Expect('close stored', 'rows 10000:R1:1 15000:NEW:7 20000:R2:2');
        Observer.Verify();
    end;






    [Test]
    procedure PlusNC_2Rows_VAL_UpdateFalse()
    begin
        Initialize(2, false, 'VAL');
        RunPlusNC();
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', '');
        Observer.Expect('new stored', 'rows 10000:R1:1 20000:R2:2');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW x=) L.V.end(0 NEW) L.AGR(10000 R1 q=1 x=0) L.AGR(10000 R1 q=1 x=10000) L.AGR(20000 R2 q=2 x=10000) L.AGR(10000 R1 q=1 x=20000)');
        Observer.Expect('item stored', 'rows 10000:R1:1 20000:R2:2');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'rows 10000:R1:1 20000:R2:2');
        Observer.Expect('item shown', 'line=0 item= qty=0');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', '');
        Observer.Expect('qty stored', 'rows 10000:R1:1 20000:R2:2');
        Observer.Expect('qty read ok', 'true');
        Observer.Expect('qty read log', '');
        Observer.Expect('qty read stored', 'rows 10000:R1:1 20000:R2:2');
        Observer.Expect('qty shown', 'line=0 item= qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.INSR(30000  q=7) T.INS(30000  q=7)');
        Observer.Expect('close stored', 'rows 10000:R1:1 20000:R2:2 30000::7');
        Observer.Verify();
    end;






    [Test]
    procedure PlusNC_2Rows_INSR_UpdateTrue()
    begin
        Initialize(2, true, 'INSR');
        RunPlusNC();
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', '');
        Observer.Expect('new stored', 'rows 10000:R1:1 20000:R2:2');
        Observer.Expect('item ok', 'false');
        Observer.Expect('item|text', 'Validation error for Field: ItemF,  Message = ''The record in table NPX NR Line already exists. Identification fields and values: Doc No.=''H1'',Line No.=''15000''''');
        Observer.Expect('item|code', 'TestValidation');
        Observer.Expect('item log', 'L.V(0 NEW x=) L.INSR(15000 NEW q=0) L.INSR(15000 NEW q=0) T.INS(15000 NEW q=0) L.INSR.upd.end T.INS(15000 NEW q=0) L.V.end(15000 NEW)');
        Observer.Expect('item stored', 'rows 10000:R1:1 15000:NEW:0 20000:R2:2');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'rows 10000:R1:1 15000:NEW:0 20000:R2:2');
        Observer.Expect('item shown', 'line=0 item= qty=0');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', 'L.V(0 NEW x=) L.INSR(17500 NEW q=7) L.INSR(17500 NEW q=7) T.INS(17500 NEW q=7) L.INSR.upd.end T.INS(17500 NEW q=7) L.V.end(17500 NEW)');
        Observer.Expect('qty stored', 'rows 10000:R1:1 15000:NEW:0 17500:NEW:7 20000:R2:2');
        Observer.Expect('qty read ok', 'true');
        Observer.Expect('qty read log', '');
        Observer.Expect('qty read stored', 'rows 10000:R1:1 15000:NEW:0 17500:NEW:7 20000:R2:2');
        Observer.Expect('qty shown', 'line=0 item= qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.INSR(16250  q=7) T.INS(16250  q=7) L.V(16250 NEW x=) L.MODR(16250 NEW q=7) T.MOD(16250 NEW q=7) L.V.end(16250 NEW)');
        Observer.Expect('close stored', 'rows 10000:R1:1 15000:NEW:0 16250:NEW:7 17500:NEW:7 20000:R2:2');
        Observer.Verify();
    end;






    [Test]
    procedure PlusNC_2Rows_INSR_UpdateFalse()
    begin
        Initialize(2, false, 'INSR');
        RunPlusNC();
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', '');
        Observer.Expect('new stored', 'rows 10000:R1:1 20000:R2:2');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW x=) L.INSR(15000 NEW q=0) L.INSR.upd.end T.INS(15000 NEW q=0) L.V.end(15000 NEW) L.AGR(15000 NEW q=0 x=0) L.AGR(20000 R2 q=2 x=15000) L.AGR(15000 NEW q=0 x=20000) L.AGR(10000 R1 q=1 x=15000)');
        Observer.Expect('item stored', 'rows 10000:R1:1 15000:NEW:0 20000:R2:2');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'rows 10000:R1:1 15000:NEW:0 20000:R2:2');
        Observer.Expect('item shown', 'line=15000 item=NEW qty=0');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', '');
        Observer.Expect('qty stored', 'rows 10000:R1:1 15000:NEW:0 20000:R2:2');
        Observer.Expect('qty read ok', 'true');
        Observer.Expect('qty read log', '');
        Observer.Expect('qty read stored', 'rows 10000:R1:1 15000:NEW:0 20000:R2:2');
        Observer.Expect('qty shown', 'line=15000 item=NEW qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.AGR(15000 NEW q=0 x=10000) L.MODR(15000 NEW q=7) T.MOD(15000 NEW q=7)');
        Observer.Expect('close stored', 'rows 10000:R1:1 15000:NEW:7 20000:R2:2');
        Observer.Verify();
    end;






    [Test]
    procedure PlusNC_2Rows_AGR_UpdateTrue()
    begin
        Initialize(2, true, 'AGR');
        RunPlusNC();
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', '');
        Observer.Expect('new stored', 'rows 10000:R1:1 20000:R2:2');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW x=) L.INSR(15000 NEW q=0) T.INS(15000 NEW q=0) L.V.end(15000 NEW) L.AGR(15000 NEW q=0 x=0) L.MODR(15000 NEW q=0) T.MOD(15000 NEW q=0) L.AGR.upd.end L.AGR(20000 R2 q=2 x=15000) L.AGR(15000 NEW q=0 x=20000) L.AGR(10000 R1 q=1 x=15000)');
        Observer.Expect('item stored', 'rows 10000:R1:1 15000:NEW:0 20000:R2:2');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'rows 10000:R1:1 15000:NEW:0 20000:R2:2');
        Observer.Expect('item shown', 'line=15000 item=NEW qty=0');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', '');
        Observer.Expect('qty stored', 'rows 10000:R1:1 15000:NEW:0 20000:R2:2');
        Observer.Expect('qty read ok', 'true');
        Observer.Expect('qty read log', '');
        Observer.Expect('qty read stored', 'rows 10000:R1:1 15000:NEW:0 20000:R2:2');
        Observer.Expect('qty shown', 'line=15000 item=NEW qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.AGR(15000 NEW q=0 x=10000) L.MODR(15000 NEW q=7) T.MOD(15000 NEW q=7)');
        Observer.Expect('close stored', 'rows 10000:R1:1 15000:NEW:7 20000:R2:2');
        Observer.Verify();
    end;






    [Test]
    procedure PlusNC_2Rows_AGR_UpdateFalse()
    begin
        Initialize(2, false, 'AGR');
        RunPlusNC();
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', '');
        Observer.Expect('new stored', 'rows 10000:R1:1 20000:R2:2');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW x=) L.INSR(15000 NEW q=0) T.INS(15000 NEW q=0) L.V.end(15000 NEW) L.AGR(15000 NEW q=0 x=0) L.AGR.upd.end L.AGR(20000 R2 q=2 x=15000) L.AGR(15000 NEW q=0 x=20000) L.AGR(10000 R1 q=1 x=15000)');
        Observer.Expect('item stored', 'rows 10000:R1:1 15000:NEW:0 20000:R2:2');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'rows 10000:R1:1 15000:NEW:0 20000:R2:2');
        Observer.Expect('item shown', 'line=15000 item=NEW qty=0');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', '');
        Observer.Expect('qty stored', 'rows 10000:R1:1 15000:NEW:0 20000:R2:2');
        Observer.Expect('qty read ok', 'true');
        Observer.Expect('qty read log', '');
        Observer.Expect('qty read stored', 'rows 10000:R1:1 15000:NEW:0 20000:R2:2');
        Observer.Expect('qty shown', 'line=15000 item=NEW qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.AGR(15000 NEW q=0 x=10000) L.MODR(15000 NEW q=7) T.MOD(15000 NEW q=7)');
        Observer.Expect('close stored', 'rows 10000:R1:1 15000:NEW:7 20000:R2:2');
        Observer.Verify();
    end;






    [Test]
    procedure CardAGRO_0Rows_VAL_UpdateFalse()
    begin
        Initialize(0, false, 'VAL');
        RunCardAGRO();
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', '');
        Observer.Expect('new stored', 'rows');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW x=) L.V.end(0 NEW)');
        Observer.Expect('item stored', 'rows');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'rows');
        Observer.Expect('item shown', 'line=0 item= qty=0');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', '');
        Observer.Expect('qty stored', 'rows');
        Observer.Expect('qty read ok', 'true');
        Observer.Expect('qty read log', '');
        Observer.Expect('qty read stored', 'rows');
        Observer.Expect('qty shown', 'line=0 item= qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'T.INS(10000  q=7)');
        Observer.Expect('close stored', 'rows 10000::7');
        Observer.Verify();
    end;






    [Test]
    procedure CardAGRO_2Rows_VAL_UpdateFalse()
    begin
        Initialize(2, false, 'VAL');
        RunCardAGRO();
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', '');
        Observer.Expect('new stored', 'rows 10000:R1:1 20000:R2:2');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW x=) L.V.end(0 NEW) L.AGR(10000 R1 q=1 x=0) L.AGR(10000 R1 q=1 x=10000) L.AGR(20000 R2 q=2 x=10000) L.AGR(10000 R1 q=1 x=20000)');
        Observer.Expect('item stored', 'rows 10000:R1:1 20000:R2:2');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'rows 10000:R1:1 20000:R2:2');
        Observer.Expect('item shown', 'line=0 item= qty=0');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', '');
        Observer.Expect('qty stored', 'rows 10000:R1:1 20000:R2:2');
        Observer.Expect('qty read ok', 'true');
        Observer.Expect('qty read log', '');
        Observer.Expect('qty read stored', 'rows 10000:R1:1 20000:R2:2');
        Observer.Expect('qty shown', 'line=0 item= qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'T.INS(30000  q=7)');
        Observer.Expect('close stored', 'rows 10000:R1:1 20000:R2:2 30000::7');
        Observer.Verify();
    end;






    [Test]
    procedure CardAGRO_1Rows_VAL_UpdateTrue()
    begin
        Initialize(1, true, 'VAL');
        RunCardAGRO();
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', '');
        Observer.Expect('new stored', 'rows 10000:R1:1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW x=) T.INS(20000 NEW q=0) L.V.end(20000 NEW) L.AGR(20000 NEW q=0 x=0) L.AGR(10000 R1 q=1 x=20000)');
        Observer.Expect('item stored', 'rows 10000:R1:1 20000:NEW:0');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'rows 10000:R1:1 20000:NEW:0');
        Observer.Expect('item shown', 'line=20000 item=NEW qty=0');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', '');
        Observer.Expect('qty stored', 'rows 10000:R1:1 20000:NEW:0');
        Observer.Expect('qty read ok', 'true');
        Observer.Expect('qty read log', '');
        Observer.Expect('qty read stored', 'rows 10000:R1:1 20000:NEW:0');
        Observer.Expect('qty shown', 'line=20000 item=NEW qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.AGR(20000 NEW q=0 x=10000) T.MOD(20000 NEW q=7)');
        Observer.Expect('close stored', 'rows 10000:R1:1 20000:NEW:7');
        Observer.Verify();
    end;






    [Test]
    procedure CardNOREAD_0Rows_VAL_UpdateFalse()
    begin
        Initialize(0, false, 'VAL');
        RunCardNOREAD();
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', '');
        Observer.Expect('new stored', 'rows');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW x=) L.V.end(0 NEW)');
        Observer.Expect('item stored', 'rows');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'rows');
        Observer.Expect('item shown', 'line=0 item= qty=0');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', '');
        Observer.Expect('qty stored', 'rows');
        Observer.Expect('qty read ok', 'true');
        Observer.Expect('qty read log', '');
        Observer.Expect('qty read stored', 'rows');
        Observer.Expect('qty shown', 'line=0 item= qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.INSR(10000  q=7) T.INS(10000  q=7)');
        Observer.Expect('close stored', 'rows 10000::7');
        Observer.Verify();
    end;






    [Test]
    procedure CardNOREAD_2Rows_VAL_UpdateFalse()
    begin
        Initialize(2, false, 'VAL');
        RunCardNOREAD();
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', '');
        Observer.Expect('new stored', 'rows 10000:R1:1 20000:R2:2');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW x=) L.V.end(0 NEW)');
        Observer.Expect('item stored', 'rows 10000:R1:1 20000:R2:2');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'rows 10000:R1:1 20000:R2:2');
        Observer.Expect('item shown', 'line=0 item= qty=0');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', '');
        Observer.Expect('qty stored', 'rows 10000:R1:1 20000:R2:2');
        Observer.Expect('qty read ok', 'true');
        Observer.Expect('qty read log', '');
        Observer.Expect('qty read stored', 'rows 10000:R1:1 20000:R2:2');
        Observer.Expect('qty shown', 'line=0 item= qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.INSR(30000  q=7) T.INS(30000  q=7)');
        Observer.Expect('close stored', 'rows 10000:R1:1 20000:R2:2 30000::7');
        Observer.Verify();
    end;






    [Test]
    procedure CardNOREAD_1Rows_VAL_UpdateTrue()
    begin
        Initialize(1, true, 'VAL');
        RunCardNOREAD();
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', '');
        Observer.Expect('new stored', 'rows 10000:R1:1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW x=) L.INSR(20000 NEW q=0) T.INS(20000 NEW q=0) L.V.end(20000 NEW)');
        Observer.Expect('item stored', 'rows 10000:R1:1 20000:NEW:0');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'rows 10000:R1:1 20000:NEW:0');
        Observer.Expect('item shown', 'line=20000 item=NEW qty=0');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', '');
        Observer.Expect('qty stored', 'rows 10000:R1:1 20000:NEW:0');
        Observer.Expect('qty read ok', 'true');
        Observer.Expect('qty read log', '');
        Observer.Expect('qty read stored', 'rows 10000:R1:1 20000:NEW:0');
        Observer.Expect('qty shown', 'line=20000 item=NEW qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.MODR(20000 NEW q=7) T.MOD(20000 NEW q=7)');
        Observer.Expect('close stored', 'rows 10000:R1:1 20000:NEW:7');
        Observer.Verify();
    end;





}
