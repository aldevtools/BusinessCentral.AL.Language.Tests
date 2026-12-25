// Scope: in-scope. Fixtures used: Probe Observer (codeunit 69160); own fixtures in NewPartRowUpdateObjects.al.
// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/page/page-update-method
// Claim: what CurrPage.Update(true) and CurrPage.Update(false) in the OnValidate of a control do when the ListPart stands on its new row: which triggers
//   run on the part and the host, whether the typed row is stored, dropped or kept, and where the next typed value goes.
// Area (one test per cell):
//   host: Card, Card with UpdatePropagation = Both, Document, ListPlus; part: with and without OnNewRecord; rows in the part before New(): 0, 1
//   (2 for the two parts on a Card); argument true, false; the OnValidate changes the stored host row or not.
//   Part "NPR Lines Var" (controls over page variables, OnInsertRecord with its own line number and CurrPage.Update(false), a row inserted by code) on a
//   Card and a Document host, opened by the test and by Page.RunModal.
// Already measured in LTQJLog.Codeunit.al (Update(false), one row, a part without OnNewRecord) and not repeated: QL_Default_NewPartRow_PartModifiesHost and
//   QN_Default_NewPartRow_PartUpdate_HostRowUnchanged (Document), QN_Card_NewPartRow_PartUpdate_HostRowUnchanged (Card).
// The host table has a Blob field that no code writes: an empty Blob must not make the host row look changed.
// Not measured: UpdatePropagation = SubPart, DelayedInsert = false, a host with an unsaved edit, a List or Worksheet host.
// Results: the asserted values were measured on a Business Central 28.5 container, all 81 cells; the CI run of the branch checks 27.5 and 29.0.
//   Update(true) inserts the row at once and stays on it. Update(false) on a host with UpdatePropagation = Both stores nothing and keeps the
//   typed values; the row is inserted when it is left. Update(false) without Both drops the typed row: the part reads its stored rows again and
//   ends on a new blank line. The host reads its row again with Both always and before the part, without Both only when its stored row changed
//   and after the part.
// BC versions: 27, 28, 29

codeunit 86930 "NPR Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Log: Codeunit "NPR Log";
        Observer: Codeunit "Probe Observer";

    local procedure Initialize(Rows: Integer; SaveArg: Boolean; ChangeHost: Boolean)
    var
        Head: Record "NPR Head";
        Line: Record "NPR Line";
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
        Log.Setup(SaveArg, ChangeHost);
    end;

    local procedure Stored(): Text
    var
        Head: Record "NPR Head";
        Line: Record "NPR Line";
        Result: Text;
    begin
        Head.Get('H1');
        Result := 't=' + Format(Head.Total);
        if Line.FindSet() then
            repeat
                Result += ' ' + Format(Line."Line No.") + ':' + Line.Item + ':' + Format(Line.Qty);
            until Line.Next() = 0;
        exit(Result);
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
    local procedure TryNewCardPlain(var Host: TestPage "NPR Card Plain")
    begin
        Host.Lines.New();
    end;

    [TryFunction]
    local procedure TryItemCardPlain(var Host: TestPage "NPR Card Plain")
    begin
        Host.Lines.ItemF.SetValue('NEW');
    end;

    [TryFunction]
    local procedure TryQtyCardPlain(var Host: TestPage "NPR Card Plain")
    begin
        Host.Lines.QtyF.SetValue(7);
    end;

    [TryFunction]
    local procedure TryShownCardPlain(var Host: TestPage "NPR Card Plain"; var Shown: Text)
    begin
        Shown := 'line=' + Host.Lines.LineNoF.Value() + ' item=' + Host.Lines.ItemF.Value() + ' qty=' + Host.Lines.QtyF.Value() + ' total=' + Host.TotalF.Value();
    end;

    local procedure StepsCardPlain(var Host: TestPage "NPR Card Plain")
    var
        Shown: Text;
    begin
        Log.Take();
        ObserveStep('new', TryNewCardPlain(Host));
        ObserveStep('item', TryItemCardPlain(Host));
        ObserveStep('item read', TryShownCardPlain(Host, Shown));
        Observer.Observe('item shown', Shown);
        Shown := '';
        ObserveStep('qty', TryQtyCardPlain(Host));
        ObserveStep('qty read', TryShownCardPlain(Host, Shown));
        Observer.Observe('qty shown', Shown);
    end;

    local procedure RunCardPlain()
    var
        Host: TestPage "NPR Card Plain";
    begin
        Host.OpenEdit();
        Host.GoToKey('H1');
        StepsCardPlain(Host);
        Host.Close();
        ObserveStep('close', true);
    end;

    [TryFunction]
    local procedure TryNewCardNew(var Host: TestPage "NPR Card New")
    begin
        Host.Lines.New();
    end;

    [TryFunction]
    local procedure TryItemCardNew(var Host: TestPage "NPR Card New")
    begin
        Host.Lines.ItemF.SetValue('NEW');
    end;

    [TryFunction]
    local procedure TryQtyCardNew(var Host: TestPage "NPR Card New")
    begin
        Host.Lines.QtyF.SetValue(7);
    end;

    [TryFunction]
    local procedure TryShownCardNew(var Host: TestPage "NPR Card New"; var Shown: Text)
    begin
        Shown := 'line=' + Host.Lines.LineNoF.Value() + ' item=' + Host.Lines.ItemF.Value() + ' qty=' + Host.Lines.QtyF.Value() + ' total=' + Host.TotalF.Value();
    end;

    local procedure StepsCardNew(var Host: TestPage "NPR Card New")
    var
        Shown: Text;
    begin
        Log.Take();
        ObserveStep('new', TryNewCardNew(Host));
        ObserveStep('item', TryItemCardNew(Host));
        ObserveStep('item read', TryShownCardNew(Host, Shown));
        Observer.Observe('item shown', Shown);
        Shown := '';
        ObserveStep('qty', TryQtyCardNew(Host));
        ObserveStep('qty read', TryShownCardNew(Host, Shown));
        Observer.Observe('qty shown', Shown);
    end;

    local procedure RunCardNew()
    var
        Host: TestPage "NPR Card New";
    begin
        Host.OpenEdit();
        Host.GoToKey('H1');
        StepsCardNew(Host);
        Host.Close();
        ObserveStep('close', true);
    end;

    [TryFunction]
    local procedure TryNewCardBothPlain(var Host: TestPage "NPR CardBoth Plain")
    begin
        Host.Lines.New();
    end;

    [TryFunction]
    local procedure TryItemCardBothPlain(var Host: TestPage "NPR CardBoth Plain")
    begin
        Host.Lines.ItemF.SetValue('NEW');
    end;

    [TryFunction]
    local procedure TryQtyCardBothPlain(var Host: TestPage "NPR CardBoth Plain")
    begin
        Host.Lines.QtyF.SetValue(7);
    end;

    [TryFunction]
    local procedure TryShownCardBothPlain(var Host: TestPage "NPR CardBoth Plain"; var Shown: Text)
    begin
        Shown := 'line=' + Host.Lines.LineNoF.Value() + ' item=' + Host.Lines.ItemF.Value() + ' qty=' + Host.Lines.QtyF.Value() + ' total=' + Host.TotalF.Value();
    end;

    local procedure StepsCardBothPlain(var Host: TestPage "NPR CardBoth Plain")
    var
        Shown: Text;
    begin
        Log.Take();
        ObserveStep('new', TryNewCardBothPlain(Host));
        ObserveStep('item', TryItemCardBothPlain(Host));
        ObserveStep('item read', TryShownCardBothPlain(Host, Shown));
        Observer.Observe('item shown', Shown);
        Shown := '';
        ObserveStep('qty', TryQtyCardBothPlain(Host));
        ObserveStep('qty read', TryShownCardBothPlain(Host, Shown));
        Observer.Observe('qty shown', Shown);
    end;

    local procedure RunCardBothPlain()
    var
        Host: TestPage "NPR CardBoth Plain";
    begin
        Host.OpenEdit();
        Host.GoToKey('H1');
        StepsCardBothPlain(Host);
        Host.Close();
        ObserveStep('close', true);
    end;

    [TryFunction]
    local procedure TryNewCardBothNew(var Host: TestPage "NPR CardBoth New")
    begin
        Host.Lines.New();
    end;

    [TryFunction]
    local procedure TryItemCardBothNew(var Host: TestPage "NPR CardBoth New")
    begin
        Host.Lines.ItemF.SetValue('NEW');
    end;

    [TryFunction]
    local procedure TryQtyCardBothNew(var Host: TestPage "NPR CardBoth New")
    begin
        Host.Lines.QtyF.SetValue(7);
    end;

    [TryFunction]
    local procedure TryShownCardBothNew(var Host: TestPage "NPR CardBoth New"; var Shown: Text)
    begin
        Shown := 'line=' + Host.Lines.LineNoF.Value() + ' item=' + Host.Lines.ItemF.Value() + ' qty=' + Host.Lines.QtyF.Value() + ' total=' + Host.TotalF.Value();
    end;

    local procedure StepsCardBothNew(var Host: TestPage "NPR CardBoth New")
    var
        Shown: Text;
    begin
        Log.Take();
        ObserveStep('new', TryNewCardBothNew(Host));
        ObserveStep('item', TryItemCardBothNew(Host));
        ObserveStep('item read', TryShownCardBothNew(Host, Shown));
        Observer.Observe('item shown', Shown);
        Shown := '';
        ObserveStep('qty', TryQtyCardBothNew(Host));
        ObserveStep('qty read', TryShownCardBothNew(Host, Shown));
        Observer.Observe('qty shown', Shown);
    end;

    local procedure RunCardBothNew()
    var
        Host: TestPage "NPR CardBoth New";
    begin
        Host.OpenEdit();
        Host.GoToKey('H1');
        StepsCardBothNew(Host);
        Host.Close();
        ObserveStep('close', true);
    end;

    [TryFunction]
    local procedure TryNewDocumentPlain(var Host: TestPage "NPR Document Plain")
    begin
        Host.Lines.New();
    end;

    [TryFunction]
    local procedure TryItemDocumentPlain(var Host: TestPage "NPR Document Plain")
    begin
        Host.Lines.ItemF.SetValue('NEW');
    end;

    [TryFunction]
    local procedure TryQtyDocumentPlain(var Host: TestPage "NPR Document Plain")
    begin
        Host.Lines.QtyF.SetValue(7);
    end;

    [TryFunction]
    local procedure TryShownDocumentPlain(var Host: TestPage "NPR Document Plain"; var Shown: Text)
    begin
        Shown := 'line=' + Host.Lines.LineNoF.Value() + ' item=' + Host.Lines.ItemF.Value() + ' qty=' + Host.Lines.QtyF.Value() + ' total=' + Host.TotalF.Value();
    end;

    local procedure StepsDocumentPlain(var Host: TestPage "NPR Document Plain")
    var
        Shown: Text;
    begin
        Log.Take();
        ObserveStep('new', TryNewDocumentPlain(Host));
        ObserveStep('item', TryItemDocumentPlain(Host));
        ObserveStep('item read', TryShownDocumentPlain(Host, Shown));
        Observer.Observe('item shown', Shown);
        Shown := '';
        ObserveStep('qty', TryQtyDocumentPlain(Host));
        ObserveStep('qty read', TryShownDocumentPlain(Host, Shown));
        Observer.Observe('qty shown', Shown);
    end;

    local procedure RunDocumentPlain()
    var
        Host: TestPage "NPR Document Plain";
    begin
        Host.OpenEdit();
        Host.GoToKey('H1');
        StepsDocumentPlain(Host);
        Host.Close();
        ObserveStep('close', true);
    end;

    [TryFunction]
    local procedure TryNewDocumentNew(var Host: TestPage "NPR Document New")
    begin
        Host.Lines.New();
    end;

    [TryFunction]
    local procedure TryItemDocumentNew(var Host: TestPage "NPR Document New")
    begin
        Host.Lines.ItemF.SetValue('NEW');
    end;

    [TryFunction]
    local procedure TryQtyDocumentNew(var Host: TestPage "NPR Document New")
    begin
        Host.Lines.QtyF.SetValue(7);
    end;

    [TryFunction]
    local procedure TryShownDocumentNew(var Host: TestPage "NPR Document New"; var Shown: Text)
    begin
        Shown := 'line=' + Host.Lines.LineNoF.Value() + ' item=' + Host.Lines.ItemF.Value() + ' qty=' + Host.Lines.QtyF.Value() + ' total=' + Host.TotalF.Value();
    end;

    local procedure StepsDocumentNew(var Host: TestPage "NPR Document New")
    var
        Shown: Text;
    begin
        Log.Take();
        ObserveStep('new', TryNewDocumentNew(Host));
        ObserveStep('item', TryItemDocumentNew(Host));
        ObserveStep('item read', TryShownDocumentNew(Host, Shown));
        Observer.Observe('item shown', Shown);
        Shown := '';
        ObserveStep('qty', TryQtyDocumentNew(Host));
        ObserveStep('qty read', TryShownDocumentNew(Host, Shown));
        Observer.Observe('qty shown', Shown);
    end;

    local procedure RunDocumentNew()
    var
        Host: TestPage "NPR Document New";
    begin
        Host.OpenEdit();
        Host.GoToKey('H1');
        StepsDocumentNew(Host);
        Host.Close();
        ObserveStep('close', true);
    end;

    [TryFunction]
    local procedure TryNewListPlusPlain(var Host: TestPage "NPR ListPlus Plain")
    begin
        Host.Lines.New();
    end;

    [TryFunction]
    local procedure TryItemListPlusPlain(var Host: TestPage "NPR ListPlus Plain")
    begin
        Host.Lines.ItemF.SetValue('NEW');
    end;

    [TryFunction]
    local procedure TryQtyListPlusPlain(var Host: TestPage "NPR ListPlus Plain")
    begin
        Host.Lines.QtyF.SetValue(7);
    end;

    [TryFunction]
    local procedure TryShownListPlusPlain(var Host: TestPage "NPR ListPlus Plain"; var Shown: Text)
    begin
        Shown := 'line=' + Host.Lines.LineNoF.Value() + ' item=' + Host.Lines.ItemF.Value() + ' qty=' + Host.Lines.QtyF.Value() + ' total=' + Host.TotalF.Value();
    end;

    local procedure StepsListPlusPlain(var Host: TestPage "NPR ListPlus Plain")
    var
        Shown: Text;
    begin
        Log.Take();
        ObserveStep('new', TryNewListPlusPlain(Host));
        ObserveStep('item', TryItemListPlusPlain(Host));
        ObserveStep('item read', TryShownListPlusPlain(Host, Shown));
        Observer.Observe('item shown', Shown);
        Shown := '';
        ObserveStep('qty', TryQtyListPlusPlain(Host));
        ObserveStep('qty read', TryShownListPlusPlain(Host, Shown));
        Observer.Observe('qty shown', Shown);
    end;

    local procedure RunListPlusPlain()
    var
        Host: TestPage "NPR ListPlus Plain";
    begin
        Host.OpenEdit();
        Host.GoToKey('H1');
        StepsListPlusPlain(Host);
        Host.Close();
        ObserveStep('close', true);
    end;

    [TryFunction]
    local procedure TryNewListPlusNew(var Host: TestPage "NPR ListPlus New")
    begin
        Host.Lines.New();
    end;

    [TryFunction]
    local procedure TryItemListPlusNew(var Host: TestPage "NPR ListPlus New")
    begin
        Host.Lines.ItemF.SetValue('NEW');
    end;

    [TryFunction]
    local procedure TryQtyListPlusNew(var Host: TestPage "NPR ListPlus New")
    begin
        Host.Lines.QtyF.SetValue(7);
    end;

    [TryFunction]
    local procedure TryShownListPlusNew(var Host: TestPage "NPR ListPlus New"; var Shown: Text)
    begin
        Shown := 'line=' + Host.Lines.LineNoF.Value() + ' item=' + Host.Lines.ItemF.Value() + ' qty=' + Host.Lines.QtyF.Value() + ' total=' + Host.TotalF.Value();
    end;

    local procedure StepsListPlusNew(var Host: TestPage "NPR ListPlus New")
    var
        Shown: Text;
    begin
        Log.Take();
        ObserveStep('new', TryNewListPlusNew(Host));
        ObserveStep('item', TryItemListPlusNew(Host));
        ObserveStep('item read', TryShownListPlusNew(Host, Shown));
        Observer.Observe('item shown', Shown);
        Shown := '';
        ObserveStep('qty', TryQtyListPlusNew(Host));
        ObserveStep('qty read', TryShownListPlusNew(Host, Shown));
        Observer.Observe('qty shown', Shown);
    end;

    local procedure RunListPlusNew()
    var
        Host: TestPage "NPR ListPlus New";
    begin
        Host.OpenEdit();
        Host.GoToKey('H1');
        StepsListPlusNew(Host);
        Host.Close();
        ObserveStep('close', true);
    end;

    [TryFunction]
    local procedure TryNewCardVar(var Host: TestPage "NPR Card Var")
    begin
        Host.Lines.New();
    end;

    [TryFunction]
    local procedure TryItemCardVar(var Host: TestPage "NPR Card Var")
    begin
        Host.Lines.ItemF.SetValue('NEW');
    end;

    [TryFunction]
    local procedure TryQtyCardVar(var Host: TestPage "NPR Card Var")
    begin
        Host.Lines.QtyF.SetValue(7);
    end;

    [TryFunction]
    local procedure TryShownCardVar(var Host: TestPage "NPR Card Var"; var Shown: Text)
    begin
        Shown := 'line=' + Host.Lines.LineNoF.Value() + ' item=' + Host.Lines.ItemF.Value() + ' qty=' + Host.Lines.QtyF.Value() + ' total=' + Host.TotalF.Value();
    end;

    local procedure StepsCardVar(var Host: TestPage "NPR Card Var")
    var
        Shown: Text;
    begin
        Log.Take();
        ObserveStep('new', TryNewCardVar(Host));
        ObserveStep('item', TryItemCardVar(Host));
        ObserveStep('item read', TryShownCardVar(Host, Shown));
        Observer.Observe('item shown', Shown);
        Shown := '';
        ObserveStep('qty', TryQtyCardVar(Host));
        ObserveStep('qty read', TryShownCardVar(Host, Shown));
        Observer.Observe('qty shown', Shown);
    end;

    local procedure RunCardVar()
    var
        Host: TestPage "NPR Card Var";
    begin
        Host.OpenEdit();
        Host.GoToKey('H1');
        StepsCardVar(Host);
        Host.Close();
        ObserveStep('close', true);
    end;

    [TryFunction]
    local procedure TryNewDocumentVar(var Host: TestPage "NPR Document Var")
    begin
        Host.Lines.New();
    end;

    [TryFunction]
    local procedure TryItemDocumentVar(var Host: TestPage "NPR Document Var")
    begin
        Host.Lines.ItemF.SetValue('NEW');
    end;

    [TryFunction]
    local procedure TryQtyDocumentVar(var Host: TestPage "NPR Document Var")
    begin
        Host.Lines.QtyF.SetValue(7);
    end;

    [TryFunction]
    local procedure TryShownDocumentVar(var Host: TestPage "NPR Document Var"; var Shown: Text)
    begin
        Shown := 'line=' + Host.Lines.LineNoF.Value() + ' item=' + Host.Lines.ItemF.Value() + ' qty=' + Host.Lines.QtyF.Value() + ' total=' + Host.TotalF.Value();
    end;

    local procedure StepsDocumentVar(var Host: TestPage "NPR Document Var")
    var
        Shown: Text;
    begin
        Log.Take();
        ObserveStep('new', TryNewDocumentVar(Host));
        ObserveStep('item', TryItemDocumentVar(Host));
        ObserveStep('item read', TryShownDocumentVar(Host, Shown));
        Observer.Observe('item shown', Shown);
        Shown := '';
        ObserveStep('qty', TryQtyDocumentVar(Host));
        ObserveStep('qty read', TryShownDocumentVar(Host, Shown));
        Observer.Observe('qty shown', Shown);
    end;

    local procedure RunDocumentVar()
    var
        Host: TestPage "NPR Document Var";
    begin
        Host.OpenEdit();
        Host.GoToKey('H1');
        StepsDocumentVar(Host);
        Host.Close();
        ObserveStep('close', true);
    end;

    [ModalPageHandler]
    procedure HandleCardVar(var Host: TestPage "NPR Card Var")
    begin
        StepsCardVar(Host);
    end;

    local procedure RunModalCardVar()
    var
        Head: Record "NPR Head";
        Answer: Action;
    begin
        Head.Get('H1');
        Answer := Page.RunModal(Page::"NPR Card Var", Head);
        Observer.Observe('answer', Format(Answer));
        ObserveStep('close', true);
    end;

    [ModalPageHandler]
    procedure HandleDocumentVar(var Host: TestPage "NPR Document Var")
    begin
        StepsDocumentVar(Host);
    end;

    local procedure RunModalDocumentVar()
    var
        Head: Record "NPR Head";
        Answer: Action;
    begin
        Head.Get('H1');
        Answer := Page.RunModal(Page::"NPR Document Var", Head);
        Observer.Observe('answer', Format(Answer));
        ObserveStep('close', true);
    end;

    [Test]
    procedure NewPartRow_Card_Plain_0Rows_UpdateTrue_HostChanged_StoredAtOnce()
    // CLAIM: Card host, a part without OnNewRecord, 0 stored rows, CurrPage.Update(true) on the new row after its code changed the stored host row: the typed row is stored by the SetValue.
    begin
        Initialize(0, true, true);
        RunCardPlain();
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'L.AGCR(0  q=0 x=0)');
        Observer.Expect('new stored', 't=1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW x=) L.INSR(20000 NEW q=0) T.INS(20000 NEW q=0) L.V.end(20000 NEW) L.AGR(20000 NEW q=0 x=0) L.AGR(20000 NEW q=0 x=20000) L.AGCR(20000 NEW q=0 x=20000) H.AGR(t=2 x.t=1) H.AGCR(t=2 x.t=1)');
        Observer.Expect('item stored', 't=2 20000:NEW:0');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 't=2 20000:NEW:0');
        Observer.Expect('item shown', 'line=20000 item=NEW qty=0 total=2');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', '');
        Observer.Expect('qty stored', 't=2 20000:NEW:0');
        Observer.Expect('qty read ok', 'true');
        Observer.Expect('qty read log', '');
        Observer.Expect('qty read stored', 't=2 20000:NEW:0');
        Observer.Expect('qty shown', 'line=20000 item=NEW qty=7 total=2');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.MODR(20000 NEW q=7) T.MOD(20000 NEW q=7)');
        Observer.Expect('close stored', 't=2 20000:NEW:7');
        Observer.Verify();
    end;

    [Test]
    procedure NewPartRow_Card_Plain_0Rows_UpdateTrue_HostSame_StoredAtOnce()
    // CLAIM: Card host, a part without OnNewRecord, 0 stored rows, CurrPage.Update(true) on the new row with the host row unchanged: the typed row is stored by the SetValue.
    begin
        Initialize(0, true, false);
        RunCardPlain();
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'L.AGCR(0  q=0 x=0)');
        Observer.Expect('new stored', 't=1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW x=) L.INSR(20000 NEW q=0) T.INS(20000 NEW q=0) L.V.end(20000 NEW) L.AGR(20000 NEW q=0 x=0) L.AGR(20000 NEW q=0 x=20000) L.AGCR(20000 NEW q=0 x=20000)');
        Observer.Expect('item stored', 't=1 20000:NEW:0');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 't=1 20000:NEW:0');
        Observer.Expect('item shown', 'line=20000 item=NEW qty=0 total=1');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', '');
        Observer.Expect('qty stored', 't=1 20000:NEW:0');
        Observer.Expect('qty read ok', 'true');
        Observer.Expect('qty read log', '');
        Observer.Expect('qty read stored', 't=1 20000:NEW:0');
        Observer.Expect('qty shown', 'line=20000 item=NEW qty=7 total=1');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.MODR(20000 NEW q=7) T.MOD(20000 NEW q=7)');
        Observer.Expect('close stored', 't=1 20000:NEW:7');
        Observer.Verify();
    end;

    [Test]
    procedure NewPartRow_Card_Plain_0Rows_UpdateFalse_HostChanged_Dropped()
    // CLAIM: Card host, a part without OnNewRecord, 0 stored rows, CurrPage.Update(false) on the new row after its code changed the stored host row: the typed row is dropped and never stored.
    begin
        Initialize(0, false, true);
        RunCardPlain();
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'L.AGCR(0  q=0 x=0)');
        Observer.Expect('new stored', 't=1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW x=) L.V.end(0 NEW) L.AGCR(0  q=0 x=0) L.AGCR(0  q=0 x=0) L.AGCR(0  q=0 x=0) H.AGR(t=2 x.t=1) H.AGCR(t=2 x.t=1)');
        Observer.Expect('item stored', 't=2');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 't=2');
        Observer.Expect('item shown', 'line=0 item= qty=0 total=2');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', '');
        Observer.Expect('qty stored', 't=2');
        Observer.Expect('qty read ok', 'true');
        Observer.Expect('qty read log', '');
        Observer.Expect('qty read stored', 't=2');
        Observer.Expect('qty shown', 'line=0 item= qty=7 total=2');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.INSR(10000  q=7) T.INS(10000  q=7)');
        Observer.Expect('close stored', 't=2 10000::7');
        Observer.Verify();
    end;

    [Test]
    procedure NewPartRow_Card_Plain_0Rows_UpdateFalse_HostSame_Dropped()
    // CLAIM: Card host, a part without OnNewRecord, 0 stored rows, CurrPage.Update(false) on the new row with the host row unchanged: the typed row is dropped and never stored.
    begin
        Initialize(0, false, false);
        RunCardPlain();
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'L.AGCR(0  q=0 x=0)');
        Observer.Expect('new stored', 't=1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW x=) L.V.end(0 NEW) L.AGCR(0  q=0 x=0) L.AGCR(0  q=0 x=0) L.AGCR(0  q=0 x=0)');
        Observer.Expect('item stored', 't=1');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 't=1');
        Observer.Expect('item shown', 'line=0 item= qty=0 total=1');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', '');
        Observer.Expect('qty stored', 't=1');
        Observer.Expect('qty read ok', 'true');
        Observer.Expect('qty read log', '');
        Observer.Expect('qty read stored', 't=1');
        Observer.Expect('qty shown', 'line=0 item= qty=7 total=1');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.INSR(10000  q=7) T.INS(10000  q=7)');
        Observer.Expect('close stored', 't=1 10000::7');
        Observer.Verify();
    end;

    [Test]
    procedure NewPartRow_Card_Plain_1Rows_UpdateTrue_HostChanged_StoredAtOnce()
    // CLAIM: Card host, a part without OnNewRecord, 1 stored rows, CurrPage.Update(true) on the new row after its code changed the stored host row: the typed row is stored by the SetValue.
    begin
        Initialize(1, true, true);
        RunCardPlain();
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'L.AGCR(0  q=0 x=0)');
        Observer.Expect('new stored', 't=1 10000:R1:1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW x=) L.INSR(20000 NEW q=0) T.INS(20000 NEW q=0) L.V.end(20000 NEW) L.AGR(20000 NEW q=0 x=0) L.AGR(10000 R1 q=1 x=20000) L.AGR(20000 NEW q=0 x=10000) L.AGR(20000 NEW q=0 x=20000) L.AGCR(20000 NEW q=0 x=20000) H.AGR(t=2 x.t=1) H.AGCR(t=2 x.t=1)');
        Observer.Expect('item stored', 't=2 10000:R1:1 20000:NEW:0');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 't=2 10000:R1:1 20000:NEW:0');
        Observer.Expect('item shown', 'line=20000 item=NEW qty=0 total=2');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', '');
        Observer.Expect('qty stored', 't=2 10000:R1:1 20000:NEW:0');
        Observer.Expect('qty read ok', 'true');
        Observer.Expect('qty read log', '');
        Observer.Expect('qty read stored', 't=2 10000:R1:1 20000:NEW:0');
        Observer.Expect('qty shown', 'line=20000 item=NEW qty=7 total=2');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.MODR(20000 NEW q=7) T.MOD(20000 NEW q=7)');
        Observer.Expect('close stored', 't=2 10000:R1:1 20000:NEW:7');
        Observer.Verify();
    end;

    [Test]
    procedure NewPartRow_Card_Plain_1Rows_UpdateTrue_HostSame_StoredAtOnce()
    // CLAIM: Card host, a part without OnNewRecord, 1 stored rows, CurrPage.Update(true) on the new row with the host row unchanged: the typed row is stored by the SetValue.
    begin
        Initialize(1, true, false);
        RunCardPlain();
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'L.AGCR(0  q=0 x=0)');
        Observer.Expect('new stored', 't=1 10000:R1:1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW x=) L.INSR(20000 NEW q=0) T.INS(20000 NEW q=0) L.V.end(20000 NEW) L.AGR(20000 NEW q=0 x=0) L.AGR(10000 R1 q=1 x=20000) L.AGR(20000 NEW q=0 x=10000) L.AGR(20000 NEW q=0 x=20000) L.AGCR(20000 NEW q=0 x=20000)');
        Observer.Expect('item stored', 't=1 10000:R1:1 20000:NEW:0');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 't=1 10000:R1:1 20000:NEW:0');
        Observer.Expect('item shown', 'line=20000 item=NEW qty=0 total=1');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', '');
        Observer.Expect('qty stored', 't=1 10000:R1:1 20000:NEW:0');
        Observer.Expect('qty read ok', 'true');
        Observer.Expect('qty read log', '');
        Observer.Expect('qty read stored', 't=1 10000:R1:1 20000:NEW:0');
        Observer.Expect('qty shown', 'line=20000 item=NEW qty=7 total=1');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.MODR(20000 NEW q=7) T.MOD(20000 NEW q=7)');
        Observer.Expect('close stored', 't=1 10000:R1:1 20000:NEW:7');
        Observer.Verify();
    end;

    [Test]
    procedure NewPartRow_Card_Plain_1Rows_UpdateFalse_HostChanged_Dropped()
    // CLAIM: Card host, a part without OnNewRecord, 1 stored rows, CurrPage.Update(false) on the new row after its code changed the stored host row: the typed row is dropped and never stored.
    begin
        Initialize(1, false, true);
        RunCardPlain();
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'L.AGCR(0  q=0 x=0)');
        Observer.Expect('new stored', 't=1 10000:R1:1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW x=) L.V.end(0 NEW) L.AGR(10000 R1 q=1 x=0) L.AGR(10000 R1 q=1 x=10000) L.AGR(10000 R1 q=1 x=10000) L.AGCR(10000 R1 q=1 x=10000) L.AGCR(0  q=0 x=0) H.AGR(t=2 x.t=1) H.AGCR(t=2 x.t=1)');
        Observer.Expect('item stored', 't=2 10000:R1:1');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 't=2 10000:R1:1');
        Observer.Expect('item shown', 'line=0 item= qty=0 total=2');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', '');
        Observer.Expect('qty stored', 't=2 10000:R1:1');
        Observer.Expect('qty read ok', 'true');
        Observer.Expect('qty read log', '');
        Observer.Expect('qty read stored', 't=2 10000:R1:1');
        Observer.Expect('qty shown', 'line=0 item= qty=7 total=2');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.INSR(20000  q=7) T.INS(20000  q=7)');
        Observer.Expect('close stored', 't=2 10000:R1:1 20000::7');
        Observer.Verify();
    end;

    [Test]
    procedure NewPartRow_Card_Plain_2Rows_UpdateTrue_HostChanged_StoredAtOnce()
    // CLAIM: Card host, a part without OnNewRecord, 2 stored rows, CurrPage.Update(true) on the new row after its code changed the stored host row: the typed row is stored by the SetValue.
    begin
        Initialize(2, true, true);
        RunCardPlain();
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'L.AGCR(0  q=0 x=0)');
        Observer.Expect('new stored', 't=1 10000:R1:1 20000:R2:2');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW x=) L.INSR(15000 NEW q=0) T.INS(15000 NEW q=0) L.V.end(15000 NEW) L.AGR(15000 NEW q=0 x=0) L.AGR(20000 R2 q=2 x=15000) L.AGR(15000 NEW q=0 x=20000) L.AGR(10000 R1 q=1 x=15000) L.AGR(15000 NEW q=0 x=10000) L.AGR(15000 NEW q=0 x=15000) L.AGCR(15000 NEW q=0 x=15000) H.AGR(t=2 x.t=1) H.AGCR(t=2 x.t=1)');
        Observer.Expect('item stored', 't=2 10000:R1:1 15000:NEW:0 20000:R2:2');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 't=2 10000:R1:1 15000:NEW:0 20000:R2:2');
        Observer.Expect('item shown', 'line=15000 item=NEW qty=0 total=2');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', '');
        Observer.Expect('qty stored', 't=2 10000:R1:1 15000:NEW:0 20000:R2:2');
        Observer.Expect('qty read ok', 'true');
        Observer.Expect('qty read log', '');
        Observer.Expect('qty read stored', 't=2 10000:R1:1 15000:NEW:0 20000:R2:2');
        Observer.Expect('qty shown', 'line=15000 item=NEW qty=7 total=2');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.MODR(15000 NEW q=7) T.MOD(15000 NEW q=7)');
        Observer.Expect('close stored', 't=2 10000:R1:1 15000:NEW:7 20000:R2:2');
        Observer.Verify();
    end;

    [Test]
    procedure NewPartRow_Card_Plain_2Rows_UpdateFalse_HostChanged_Dropped()
    // CLAIM: Card host, a part without OnNewRecord, 2 stored rows, CurrPage.Update(false) on the new row after its code changed the stored host row: the typed row is dropped and never stored.
    begin
        Initialize(2, false, true);
        RunCardPlain();
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'L.AGCR(0  q=0 x=0)');
        Observer.Expect('new stored', 't=1 10000:R1:1 20000:R2:2');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW x=) L.V.end(0 NEW) L.AGR(10000 R1 q=1 x=0) L.AGR(10000 R1 q=1 x=10000) L.AGR(20000 R2 q=2 x=10000) L.AGR(10000 R1 q=1 x=20000) L.AGR(10000 R1 q=1 x=10000) L.AGCR(10000 R1 q=1 x=10000) L.AGCR(0  q=0 x=0) H.AGR(t=2 x.t=1) H.AGCR(t=2 x.t=1)');
        Observer.Expect('item stored', 't=2 10000:R1:1 20000:R2:2');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 't=2 10000:R1:1 20000:R2:2');
        Observer.Expect('item shown', 'line=0 item= qty=0 total=2');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', '');
        Observer.Expect('qty stored', 't=2 10000:R1:1 20000:R2:2');
        Observer.Expect('qty read ok', 'true');
        Observer.Expect('qty read log', '');
        Observer.Expect('qty read stored', 't=2 10000:R1:1 20000:R2:2');
        Observer.Expect('qty shown', 'line=0 item= qty=7 total=2');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.INSR(30000  q=7) T.INS(30000  q=7)');
        Observer.Expect('close stored', 't=2 10000:R1:1 20000:R2:2 30000::7');
        Observer.Verify();
    end;

    [Test]
    procedure NewPartRow_Card_New_0Rows_UpdateTrue_HostChanged_StoredAtOnce()
    // CLAIM: Card host, a part with OnNewRecord, 0 stored rows, CurrPage.Update(true) on the new row after its code changed the stored host row: the typed row is stored by the SetValue.
    begin
        Initialize(0, true, true);
        RunCardNew();
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'L.NEW(below=true x=0) L.AGCR(0  q=0 x=0)');
        Observer.Expect('new stored', 't=1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW x=) L.INSR(20000 NEW q=0) T.INS(20000 NEW q=0) L.V.end(20000 NEW) L.AGR(20000 NEW q=0 x=0) L.AGR(20000 NEW q=0 x=20000) L.AGCR(20000 NEW q=0 x=20000) H.AGR(t=2 x.t=1) H.AGCR(t=2 x.t=1)');
        Observer.Expect('item stored', 't=2 20000:NEW:0');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 't=2 20000:NEW:0');
        Observer.Expect('item shown', 'line=20000 item=NEW qty=0 total=2');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', '');
        Observer.Expect('qty stored', 't=2 20000:NEW:0');
        Observer.Expect('qty read ok', 'true');
        Observer.Expect('qty read log', '');
        Observer.Expect('qty read stored', 't=2 20000:NEW:0');
        Observer.Expect('qty shown', 'line=20000 item=NEW qty=7 total=2');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.MODR(20000 NEW q=7) T.MOD(20000 NEW q=7)');
        Observer.Expect('close stored', 't=2 20000:NEW:7');
        Observer.Verify();
    end;

    [Test]
    procedure NewPartRow_Card_New_0Rows_UpdateTrue_HostSame_StoredAtOnce()
    // CLAIM: Card host, a part with OnNewRecord, 0 stored rows, CurrPage.Update(true) on the new row with the host row unchanged: the typed row is stored by the SetValue.
    begin
        Initialize(0, true, false);
        RunCardNew();
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'L.NEW(below=true x=0) L.AGCR(0  q=0 x=0)');
        Observer.Expect('new stored', 't=1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW x=) L.INSR(20000 NEW q=0) T.INS(20000 NEW q=0) L.V.end(20000 NEW) L.AGR(20000 NEW q=0 x=0) L.AGR(20000 NEW q=0 x=20000) L.AGCR(20000 NEW q=0 x=20000)');
        Observer.Expect('item stored', 't=1 20000:NEW:0');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 't=1 20000:NEW:0');
        Observer.Expect('item shown', 'line=20000 item=NEW qty=0 total=1');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', '');
        Observer.Expect('qty stored', 't=1 20000:NEW:0');
        Observer.Expect('qty read ok', 'true');
        Observer.Expect('qty read log', '');
        Observer.Expect('qty read stored', 't=1 20000:NEW:0');
        Observer.Expect('qty shown', 'line=20000 item=NEW qty=7 total=1');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.MODR(20000 NEW q=7) T.MOD(20000 NEW q=7)');
        Observer.Expect('close stored', 't=1 20000:NEW:7');
        Observer.Verify();
    end;

    [Test]
    procedure NewPartRow_Card_New_0Rows_UpdateFalse_HostChanged_Dropped()
    // CLAIM: Card host, a part with OnNewRecord, 0 stored rows, CurrPage.Update(false) on the new row after its code changed the stored host row: the typed row is dropped and never stored.
    begin
        Initialize(0, false, true);
        RunCardNew();
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'L.NEW(below=true x=0) L.AGCR(0  q=0 x=0)');
        Observer.Expect('new stored', 't=1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW x=) L.V.end(0 NEW) L.NEW(below=true x=0) L.AGCR(0  q=0 x=0) L.NEW(below=true x=0) L.AGCR(0  q=0 x=0) L.NEW(below=true x=0) L.AGCR(0  q=0 x=0) H.AGR(t=2 x.t=1) H.AGCR(t=2 x.t=1)');
        Observer.Expect('item stored', 't=2');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 't=2');
        Observer.Expect('item shown', 'line=0 item= qty=0 total=2');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', '');
        Observer.Expect('qty stored', 't=2');
        Observer.Expect('qty read ok', 'true');
        Observer.Expect('qty read log', '');
        Observer.Expect('qty read stored', 't=2');
        Observer.Expect('qty shown', 'line=0 item= qty=7 total=2');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.INSR(10000  q=7) T.INS(10000  q=7)');
        Observer.Expect('close stored', 't=2 10000::7');
        Observer.Verify();
    end;

    [Test]
    procedure NewPartRow_Card_New_0Rows_UpdateFalse_HostSame_Dropped()
    // CLAIM: Card host, a part with OnNewRecord, 0 stored rows, CurrPage.Update(false) on the new row with the host row unchanged: the typed row is dropped and never stored.
    begin
        Initialize(0, false, false);
        RunCardNew();
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'L.NEW(below=true x=0) L.AGCR(0  q=0 x=0)');
        Observer.Expect('new stored', 't=1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW x=) L.V.end(0 NEW) L.NEW(below=true x=0) L.AGCR(0  q=0 x=0) L.NEW(below=true x=0) L.AGCR(0  q=0 x=0) L.NEW(below=true x=0) L.AGCR(0  q=0 x=0)');
        Observer.Expect('item stored', 't=1');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 't=1');
        Observer.Expect('item shown', 'line=0 item= qty=0 total=1');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', '');
        Observer.Expect('qty stored', 't=1');
        Observer.Expect('qty read ok', 'true');
        Observer.Expect('qty read log', '');
        Observer.Expect('qty read stored', 't=1');
        Observer.Expect('qty shown', 'line=0 item= qty=7 total=1');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.INSR(10000  q=7) T.INS(10000  q=7)');
        Observer.Expect('close stored', 't=1 10000::7');
        Observer.Verify();
    end;

    [Test]
    procedure NewPartRow_Card_New_1Rows_UpdateTrue_HostChanged_StoredAtOnce()
    // CLAIM: Card host, a part with OnNewRecord, 1 stored rows, CurrPage.Update(true) on the new row after its code changed the stored host row: the typed row is stored by the SetValue.
    begin
        Initialize(1, true, true);
        RunCardNew();
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'L.NEW(below=true x=10000) L.AGCR(0  q=0 x=0)');
        Observer.Expect('new stored', 't=1 10000:R1:1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW x=) L.INSR(20000 NEW q=0) T.INS(20000 NEW q=0) L.V.end(20000 NEW) L.AGR(20000 NEW q=0 x=0) L.AGR(10000 R1 q=1 x=20000) L.AGR(20000 NEW q=0 x=10000) L.AGR(20000 NEW q=0 x=20000) L.AGCR(20000 NEW q=0 x=20000) H.AGR(t=2 x.t=1) H.AGCR(t=2 x.t=1)');
        Observer.Expect('item stored', 't=2 10000:R1:1 20000:NEW:0');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 't=2 10000:R1:1 20000:NEW:0');
        Observer.Expect('item shown', 'line=20000 item=NEW qty=0 total=2');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', '');
        Observer.Expect('qty stored', 't=2 10000:R1:1 20000:NEW:0');
        Observer.Expect('qty read ok', 'true');
        Observer.Expect('qty read log', '');
        Observer.Expect('qty read stored', 't=2 10000:R1:1 20000:NEW:0');
        Observer.Expect('qty shown', 'line=20000 item=NEW qty=7 total=2');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.MODR(20000 NEW q=7) T.MOD(20000 NEW q=7)');
        Observer.Expect('close stored', 't=2 10000:R1:1 20000:NEW:7');
        Observer.Verify();
    end;

    [Test]
    procedure NewPartRow_Card_New_1Rows_UpdateTrue_HostSame_StoredAtOnce()
    // CLAIM: Card host, a part with OnNewRecord, 1 stored rows, CurrPage.Update(true) on the new row with the host row unchanged: the typed row is stored by the SetValue.
    begin
        Initialize(1, true, false);
        RunCardNew();
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'L.NEW(below=true x=10000) L.AGCR(0  q=0 x=0)');
        Observer.Expect('new stored', 't=1 10000:R1:1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW x=) L.INSR(20000 NEW q=0) T.INS(20000 NEW q=0) L.V.end(20000 NEW) L.AGR(20000 NEW q=0 x=0) L.AGR(10000 R1 q=1 x=20000) L.AGR(20000 NEW q=0 x=10000) L.AGR(20000 NEW q=0 x=20000) L.AGCR(20000 NEW q=0 x=20000)');
        Observer.Expect('item stored', 't=1 10000:R1:1 20000:NEW:0');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 't=1 10000:R1:1 20000:NEW:0');
        Observer.Expect('item shown', 'line=20000 item=NEW qty=0 total=1');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', '');
        Observer.Expect('qty stored', 't=1 10000:R1:1 20000:NEW:0');
        Observer.Expect('qty read ok', 'true');
        Observer.Expect('qty read log', '');
        Observer.Expect('qty read stored', 't=1 10000:R1:1 20000:NEW:0');
        Observer.Expect('qty shown', 'line=20000 item=NEW qty=7 total=1');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.MODR(20000 NEW q=7) T.MOD(20000 NEW q=7)');
        Observer.Expect('close stored', 't=1 10000:R1:1 20000:NEW:7');
        Observer.Verify();
    end;

    [Test]
    procedure NewPartRow_Card_New_1Rows_UpdateFalse_HostChanged_Dropped()
    // CLAIM: Card host, a part with OnNewRecord, 1 stored rows, CurrPage.Update(false) on the new row after its code changed the stored host row: the typed row is dropped and never stored.
    begin
        Initialize(1, false, true);
        RunCardNew();
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'L.NEW(below=true x=10000) L.AGCR(0  q=0 x=0)');
        Observer.Expect('new stored', 't=1 10000:R1:1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW x=) L.V.end(0 NEW) L.AGR(10000 R1 q=1 x=0) L.AGR(10000 R1 q=1 x=10000) L.AGR(10000 R1 q=1 x=10000) L.AGCR(10000 R1 q=1 x=10000) L.NEW(below=true x=10000) L.AGCR(0  q=0 x=0) H.AGR(t=2 x.t=1) H.AGCR(t=2 x.t=1)');
        Observer.Expect('item stored', 't=2 10000:R1:1');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 't=2 10000:R1:1');
        Observer.Expect('item shown', 'line=0 item= qty=0 total=2');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', '');
        Observer.Expect('qty stored', 't=2 10000:R1:1');
        Observer.Expect('qty read ok', 'true');
        Observer.Expect('qty read log', '');
        Observer.Expect('qty read stored', 't=2 10000:R1:1');
        Observer.Expect('qty shown', 'line=0 item= qty=7 total=2');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.INSR(20000  q=7) T.INS(20000  q=7)');
        Observer.Expect('close stored', 't=2 10000:R1:1 20000::7');
        Observer.Verify();
    end;

    [Test]
    procedure NewPartRow_Card_New_1Rows_UpdateFalse_HostSame_Dropped()
    // CLAIM: Card host, a part with OnNewRecord, 1 stored rows, CurrPage.Update(false) on the new row with the host row unchanged: the typed row is dropped and never stored.
    begin
        Initialize(1, false, false);
        RunCardNew();
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'L.NEW(below=true x=10000) L.AGCR(0  q=0 x=0)');
        Observer.Expect('new stored', 't=1 10000:R1:1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW x=) L.V.end(0 NEW) L.AGR(10000 R1 q=1 x=0) L.AGR(10000 R1 q=1 x=10000) L.AGR(10000 R1 q=1 x=10000) L.AGCR(10000 R1 q=1 x=10000) L.NEW(below=true x=10000) L.AGCR(0  q=0 x=0)');
        Observer.Expect('item stored', 't=1 10000:R1:1');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 't=1 10000:R1:1');
        Observer.Expect('item shown', 'line=0 item= qty=0 total=1');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', '');
        Observer.Expect('qty stored', 't=1 10000:R1:1');
        Observer.Expect('qty read ok', 'true');
        Observer.Expect('qty read log', '');
        Observer.Expect('qty read stored', 't=1 10000:R1:1');
        Observer.Expect('qty shown', 'line=0 item= qty=7 total=1');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.INSR(20000  q=7) T.INS(20000  q=7)');
        Observer.Expect('close stored', 't=1 10000:R1:1 20000::7');
        Observer.Verify();
    end;

    [Test]
    procedure NewPartRow_Card_New_2Rows_UpdateTrue_HostChanged_StoredAtOnce()
    // CLAIM: Card host, a part with OnNewRecord, 2 stored rows, CurrPage.Update(true) on the new row after its code changed the stored host row: the typed row is stored by the SetValue.
    begin
        Initialize(2, true, true);
        RunCardNew();
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'L.NEW(below=true x=20000) L.AGCR(0  q=0 x=0)');
        Observer.Expect('new stored', 't=1 10000:R1:1 20000:R2:2');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW x=) L.INSR(15000 NEW q=0) T.INS(15000 NEW q=0) L.V.end(15000 NEW) L.AGR(15000 NEW q=0 x=0) L.AGR(20000 R2 q=2 x=15000) L.AGR(15000 NEW q=0 x=20000) L.AGR(10000 R1 q=1 x=15000) L.AGR(15000 NEW q=0 x=10000) L.AGR(15000 NEW q=0 x=15000) L.AGCR(15000 NEW q=0 x=15000) H.AGR(t=2 x.t=1) H.AGCR(t=2 x.t=1)');
        Observer.Expect('item stored', 't=2 10000:R1:1 15000:NEW:0 20000:R2:2');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 't=2 10000:R1:1 15000:NEW:0 20000:R2:2');
        Observer.Expect('item shown', 'line=15000 item=NEW qty=0 total=2');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', '');
        Observer.Expect('qty stored', 't=2 10000:R1:1 15000:NEW:0 20000:R2:2');
        Observer.Expect('qty read ok', 'true');
        Observer.Expect('qty read log', '');
        Observer.Expect('qty read stored', 't=2 10000:R1:1 15000:NEW:0 20000:R2:2');
        Observer.Expect('qty shown', 'line=15000 item=NEW qty=7 total=2');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.MODR(15000 NEW q=7) T.MOD(15000 NEW q=7)');
        Observer.Expect('close stored', 't=2 10000:R1:1 15000:NEW:7 20000:R2:2');
        Observer.Verify();
    end;

    [Test]
    procedure NewPartRow_Card_New_2Rows_UpdateFalse_HostChanged_Dropped()
    // CLAIM: Card host, a part with OnNewRecord, 2 stored rows, CurrPage.Update(false) on the new row after its code changed the stored host row: the typed row is dropped and never stored.
    begin
        Initialize(2, false, true);
        RunCardNew();
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'L.NEW(below=true x=20000) L.AGCR(0  q=0 x=0)');
        Observer.Expect('new stored', 't=1 10000:R1:1 20000:R2:2');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW x=) L.V.end(0 NEW) L.AGR(10000 R1 q=1 x=0) L.AGR(10000 R1 q=1 x=10000) L.AGR(20000 R2 q=2 x=10000) L.AGR(10000 R1 q=1 x=20000) L.AGR(10000 R1 q=1 x=10000) L.AGCR(10000 R1 q=1 x=10000) L.NEW(below=true x=20000) L.AGCR(0  q=0 x=0) H.AGR(t=2 x.t=1) H.AGCR(t=2 x.t=1)');
        Observer.Expect('item stored', 't=2 10000:R1:1 20000:R2:2');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 't=2 10000:R1:1 20000:R2:2');
        Observer.Expect('item shown', 'line=0 item= qty=0 total=2');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', '');
        Observer.Expect('qty stored', 't=2 10000:R1:1 20000:R2:2');
        Observer.Expect('qty read ok', 'true');
        Observer.Expect('qty read log', '');
        Observer.Expect('qty read stored', 't=2 10000:R1:1 20000:R2:2');
        Observer.Expect('qty shown', 'line=0 item= qty=7 total=2');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.INSR(30000  q=7) T.INS(30000  q=7)');
        Observer.Expect('close stored', 't=2 10000:R1:1 20000:R2:2 30000::7');
        Observer.Verify();
    end;

    [Test]
    procedure NewPartRow_CardBoth_Plain_0Rows_UpdateTrue_HostChanged_StoredAtOnce()
    // CLAIM: Card host with UpdatePropagation Both, a part without OnNewRecord, 0 stored rows, CurrPage.Update(true) on the new row after its code changed the stored host row: the typed row is stored by the SetValue.
    begin
        Initialize(0, true, true);
        RunCardBothPlain();
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'L.AGCR(0  q=0 x=0)');
        Observer.Expect('new stored', 't=1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW x=) L.INSR(20000 NEW q=0) T.INS(20000 NEW q=0) L.V.end(20000 NEW) H.AGR(t=2 x.t=1) H.AGCR(t=2 x.t=1) L.AGR(20000 NEW q=0 x=0) L.AGR(20000 NEW q=0 x=20000) L.AGCR(20000 NEW q=0 x=20000)');
        Observer.Expect('item stored', 't=2 20000:NEW:0');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 't=2 20000:NEW:0');
        Observer.Expect('item shown', 'line=20000 item=NEW qty=0 total=2');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', '');
        Observer.Expect('qty stored', 't=2 20000:NEW:0');
        Observer.Expect('qty read ok', 'true');
        Observer.Expect('qty read log', '');
        Observer.Expect('qty read stored', 't=2 20000:NEW:0');
        Observer.Expect('qty shown', 'line=20000 item=NEW qty=7 total=2');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.MODR(20000 NEW q=7) T.MOD(20000 NEW q=7)');
        Observer.Expect('close stored', 't=2 20000:NEW:7');
        Observer.Verify();
    end;

    [Test]
    procedure NewPartRow_CardBoth_Plain_0Rows_UpdateTrue_HostSame_StoredAtOnce()
    // CLAIM: Card host with UpdatePropagation Both, a part without OnNewRecord, 0 stored rows, CurrPage.Update(true) on the new row with the host row unchanged: the typed row is stored by the SetValue.
    begin
        Initialize(0, true, false);
        RunCardBothPlain();
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'L.AGCR(0  q=0 x=0)');
        Observer.Expect('new stored', 't=1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW x=) L.INSR(20000 NEW q=0) T.INS(20000 NEW q=0) L.V.end(20000 NEW) H.AGR(t=1 x.t=1) H.AGCR(t=1 x.t=1) L.AGR(20000 NEW q=0 x=0) L.AGR(20000 NEW q=0 x=20000) L.AGCR(20000 NEW q=0 x=20000)');
        Observer.Expect('item stored', 't=1 20000:NEW:0');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 't=1 20000:NEW:0');
        Observer.Expect('item shown', 'line=20000 item=NEW qty=0 total=1');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', '');
        Observer.Expect('qty stored', 't=1 20000:NEW:0');
        Observer.Expect('qty read ok', 'true');
        Observer.Expect('qty read log', '');
        Observer.Expect('qty read stored', 't=1 20000:NEW:0');
        Observer.Expect('qty shown', 'line=20000 item=NEW qty=7 total=1');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.MODR(20000 NEW q=7) T.MOD(20000 NEW q=7)');
        Observer.Expect('close stored', 't=1 20000:NEW:7');
        Observer.Verify();
    end;

    [Test]
    procedure NewPartRow_CardBoth_Plain_0Rows_UpdateFalse_HostChanged_StoredLater()
    // CLAIM: Card host with UpdatePropagation Both, a part without OnNewRecord, 0 stored rows, CurrPage.Update(false) on the new row after its code changed the stored host row: the typed row is kept and stored later.
    begin
        Initialize(0, false, true);
        RunCardBothPlain();
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'L.AGCR(0  q=0 x=0)');
        Observer.Expect('new stored', 't=1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW x=) L.V.end(0 NEW) H.AGR(t=2 x.t=1) H.AGCR(t=2 x.t=1)');
        Observer.Expect('item stored', 't=2');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 't=2');
        Observer.Expect('item shown', 'line=0 item=NEW qty=0 total=2');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', '');
        Observer.Expect('qty stored', 't=2');
        Observer.Expect('qty read ok', 'true');
        Observer.Expect('qty read log', '');
        Observer.Expect('qty read stored', 't=2');
        Observer.Expect('qty shown', 'line=0 item=NEW qty=7 total=2');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.INSR(20000 NEW q=7) T.INS(20000 NEW q=7)');
        Observer.Expect('close stored', 't=2 20000:NEW:7');
        Observer.Verify();
    end;

    [Test]
    procedure NewPartRow_CardBoth_Plain_0Rows_UpdateFalse_HostSame_StoredLater()
    // CLAIM: Card host with UpdatePropagation Both, a part without OnNewRecord, 0 stored rows, CurrPage.Update(false) on the new row with the host row unchanged: the typed row is kept and stored later.
    begin
        Initialize(0, false, false);
        RunCardBothPlain();
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'L.AGCR(0  q=0 x=0)');
        Observer.Expect('new stored', 't=1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW x=) L.V.end(0 NEW) H.AGR(t=1 x.t=1) H.AGCR(t=1 x.t=1)');
        Observer.Expect('item stored', 't=1');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 't=1');
        Observer.Expect('item shown', 'line=0 item=NEW qty=0 total=1');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', '');
        Observer.Expect('qty stored', 't=1');
        Observer.Expect('qty read ok', 'true');
        Observer.Expect('qty read log', '');
        Observer.Expect('qty read stored', 't=1');
        Observer.Expect('qty shown', 'line=0 item=NEW qty=7 total=1');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.INSR(20000 NEW q=7) T.INS(20000 NEW q=7)');
        Observer.Expect('close stored', 't=1 20000:NEW:7');
        Observer.Verify();
    end;

    [Test]
    procedure NewPartRow_CardBoth_Plain_1Rows_UpdateTrue_HostChanged_StoredAtOnce()
    // CLAIM: Card host with UpdatePropagation Both, a part without OnNewRecord, 1 stored rows, CurrPage.Update(true) on the new row after its code changed the stored host row: the typed row is stored by the SetValue.
    begin
        Initialize(1, true, true);
        RunCardBothPlain();
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'L.AGCR(0  q=0 x=0)');
        Observer.Expect('new stored', 't=1 10000:R1:1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW x=) L.INSR(20000 NEW q=0) T.INS(20000 NEW q=0) L.V.end(20000 NEW) H.AGR(t=2 x.t=1) H.AGCR(t=2 x.t=1) L.AGR(20000 NEW q=0 x=0) L.AGR(10000 R1 q=1 x=20000) L.AGR(20000 NEW q=0 x=10000) L.AGR(20000 NEW q=0 x=20000) L.AGCR(20000 NEW q=0 x=20000)');
        Observer.Expect('item stored', 't=2 10000:R1:1 20000:NEW:0');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 't=2 10000:R1:1 20000:NEW:0');
        Observer.Expect('item shown', 'line=20000 item=NEW qty=0 total=2');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', '');
        Observer.Expect('qty stored', 't=2 10000:R1:1 20000:NEW:0');
        Observer.Expect('qty read ok', 'true');
        Observer.Expect('qty read log', '');
        Observer.Expect('qty read stored', 't=2 10000:R1:1 20000:NEW:0');
        Observer.Expect('qty shown', 'line=20000 item=NEW qty=7 total=2');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.MODR(20000 NEW q=7) T.MOD(20000 NEW q=7)');
        Observer.Expect('close stored', 't=2 10000:R1:1 20000:NEW:7');
        Observer.Verify();
    end;

    [Test]
    procedure NewPartRow_CardBoth_Plain_1Rows_UpdateTrue_HostSame_StoredAtOnce()
    // CLAIM: Card host with UpdatePropagation Both, a part without OnNewRecord, 1 stored rows, CurrPage.Update(true) on the new row with the host row unchanged: the typed row is stored by the SetValue.
    begin
        Initialize(1, true, false);
        RunCardBothPlain();
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'L.AGCR(0  q=0 x=0)');
        Observer.Expect('new stored', 't=1 10000:R1:1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW x=) L.INSR(20000 NEW q=0) T.INS(20000 NEW q=0) L.V.end(20000 NEW) H.AGR(t=1 x.t=1) H.AGCR(t=1 x.t=1) L.AGR(20000 NEW q=0 x=0) L.AGR(10000 R1 q=1 x=20000) L.AGR(20000 NEW q=0 x=10000) L.AGR(20000 NEW q=0 x=20000) L.AGCR(20000 NEW q=0 x=20000)');
        Observer.Expect('item stored', 't=1 10000:R1:1 20000:NEW:0');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 't=1 10000:R1:1 20000:NEW:0');
        Observer.Expect('item shown', 'line=20000 item=NEW qty=0 total=1');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', '');
        Observer.Expect('qty stored', 't=1 10000:R1:1 20000:NEW:0');
        Observer.Expect('qty read ok', 'true');
        Observer.Expect('qty read log', '');
        Observer.Expect('qty read stored', 't=1 10000:R1:1 20000:NEW:0');
        Observer.Expect('qty shown', 'line=20000 item=NEW qty=7 total=1');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.MODR(20000 NEW q=7) T.MOD(20000 NEW q=7)');
        Observer.Expect('close stored', 't=1 10000:R1:1 20000:NEW:7');
        Observer.Verify();
    end;

    [Test]
    procedure NewPartRow_CardBoth_Plain_1Rows_UpdateFalse_HostChanged_StoredLater()
    // CLAIM: Card host with UpdatePropagation Both, a part without OnNewRecord, 1 stored rows, CurrPage.Update(false) on the new row after its code changed the stored host row: the typed row is kept and stored later.
    begin
        Initialize(1, false, true);
        RunCardBothPlain();
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'L.AGCR(0  q=0 x=0)');
        Observer.Expect('new stored', 't=1 10000:R1:1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW x=) L.V.end(0 NEW) H.AGR(t=2 x.t=1) H.AGCR(t=2 x.t=1)');
        Observer.Expect('item stored', 't=2 10000:R1:1');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 't=2 10000:R1:1');
        Observer.Expect('item shown', 'line=0 item=NEW qty=0 total=2');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', '');
        Observer.Expect('qty stored', 't=2 10000:R1:1');
        Observer.Expect('qty read ok', 'true');
        Observer.Expect('qty read log', '');
        Observer.Expect('qty read stored', 't=2 10000:R1:1');
        Observer.Expect('qty shown', 'line=0 item=NEW qty=7 total=2');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.INSR(20000 NEW q=7) T.INS(20000 NEW q=7)');
        Observer.Expect('close stored', 't=2 10000:R1:1 20000:NEW:7');
        Observer.Verify();
    end;

    [Test]
    procedure NewPartRow_CardBoth_Plain_1Rows_UpdateFalse_HostSame_StoredLater()
    // CLAIM: Card host with UpdatePropagation Both, a part without OnNewRecord, 1 stored rows, CurrPage.Update(false) on the new row with the host row unchanged: the typed row is kept and stored later.
    begin
        Initialize(1, false, false);
        RunCardBothPlain();
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'L.AGCR(0  q=0 x=0)');
        Observer.Expect('new stored', 't=1 10000:R1:1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW x=) L.V.end(0 NEW) H.AGR(t=1 x.t=1) H.AGCR(t=1 x.t=1)');
        Observer.Expect('item stored', 't=1 10000:R1:1');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 't=1 10000:R1:1');
        Observer.Expect('item shown', 'line=0 item=NEW qty=0 total=1');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', '');
        Observer.Expect('qty stored', 't=1 10000:R1:1');
        Observer.Expect('qty read ok', 'true');
        Observer.Expect('qty read log', '');
        Observer.Expect('qty read stored', 't=1 10000:R1:1');
        Observer.Expect('qty shown', 'line=0 item=NEW qty=7 total=1');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.INSR(20000 NEW q=7) T.INS(20000 NEW q=7)');
        Observer.Expect('close stored', 't=1 10000:R1:1 20000:NEW:7');
        Observer.Verify();
    end;

    [Test]
    procedure NewPartRow_CardBoth_New_0Rows_UpdateTrue_HostChanged_StoredAtOnce()
    // CLAIM: Card host with UpdatePropagation Both, a part with OnNewRecord, 0 stored rows, CurrPage.Update(true) on the new row after its code changed the stored host row: the typed row is stored by the SetValue.
    begin
        Initialize(0, true, true);
        RunCardBothNew();
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'L.NEW(below=true x=0) L.AGCR(0  q=0 x=0)');
        Observer.Expect('new stored', 't=1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW x=) L.INSR(20000 NEW q=0) T.INS(20000 NEW q=0) L.V.end(20000 NEW) H.AGR(t=2 x.t=1) H.AGCR(t=2 x.t=1) L.AGR(20000 NEW q=0 x=0) L.AGR(20000 NEW q=0 x=20000) L.AGCR(20000 NEW q=0 x=20000)');
        Observer.Expect('item stored', 't=2 20000:NEW:0');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 't=2 20000:NEW:0');
        Observer.Expect('item shown', 'line=20000 item=NEW qty=0 total=2');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', '');
        Observer.Expect('qty stored', 't=2 20000:NEW:0');
        Observer.Expect('qty read ok', 'true');
        Observer.Expect('qty read log', '');
        Observer.Expect('qty read stored', 't=2 20000:NEW:0');
        Observer.Expect('qty shown', 'line=20000 item=NEW qty=7 total=2');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.MODR(20000 NEW q=7) T.MOD(20000 NEW q=7)');
        Observer.Expect('close stored', 't=2 20000:NEW:7');
        Observer.Verify();
    end;

    [Test]
    procedure NewPartRow_CardBoth_New_0Rows_UpdateTrue_HostSame_StoredAtOnce()
    // CLAIM: Card host with UpdatePropagation Both, a part with OnNewRecord, 0 stored rows, CurrPage.Update(true) on the new row with the host row unchanged: the typed row is stored by the SetValue.
    begin
        Initialize(0, true, false);
        RunCardBothNew();
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'L.NEW(below=true x=0) L.AGCR(0  q=0 x=0)');
        Observer.Expect('new stored', 't=1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW x=) L.INSR(20000 NEW q=0) T.INS(20000 NEW q=0) L.V.end(20000 NEW) H.AGR(t=1 x.t=1) H.AGCR(t=1 x.t=1) L.AGR(20000 NEW q=0 x=0) L.AGR(20000 NEW q=0 x=20000) L.AGCR(20000 NEW q=0 x=20000)');
        Observer.Expect('item stored', 't=1 20000:NEW:0');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 't=1 20000:NEW:0');
        Observer.Expect('item shown', 'line=20000 item=NEW qty=0 total=1');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', '');
        Observer.Expect('qty stored', 't=1 20000:NEW:0');
        Observer.Expect('qty read ok', 'true');
        Observer.Expect('qty read log', '');
        Observer.Expect('qty read stored', 't=1 20000:NEW:0');
        Observer.Expect('qty shown', 'line=20000 item=NEW qty=7 total=1');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.MODR(20000 NEW q=7) T.MOD(20000 NEW q=7)');
        Observer.Expect('close stored', 't=1 20000:NEW:7');
        Observer.Verify();
    end;

    [Test]
    procedure NewPartRow_CardBoth_New_0Rows_UpdateFalse_HostChanged_StoredLater()
    // CLAIM: Card host with UpdatePropagation Both, a part with OnNewRecord, 0 stored rows, CurrPage.Update(false) on the new row after its code changed the stored host row: the typed row is kept and stored later.
    begin
        Initialize(0, false, true);
        RunCardBothNew();
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'L.NEW(below=true x=0) L.AGCR(0  q=0 x=0)');
        Observer.Expect('new stored', 't=1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW x=) L.V.end(0 NEW) H.AGR(t=2 x.t=1) H.AGCR(t=2 x.t=1)');
        Observer.Expect('item stored', 't=2');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 't=2');
        Observer.Expect('item shown', 'line=0 item=NEW qty=0 total=2');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', '');
        Observer.Expect('qty stored', 't=2');
        Observer.Expect('qty read ok', 'true');
        Observer.Expect('qty read log', '');
        Observer.Expect('qty read stored', 't=2');
        Observer.Expect('qty shown', 'line=0 item=NEW qty=7 total=2');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.INSR(20000 NEW q=7) T.INS(20000 NEW q=7)');
        Observer.Expect('close stored', 't=2 20000:NEW:7');
        Observer.Verify();
    end;

    [Test]
    procedure NewPartRow_CardBoth_New_0Rows_UpdateFalse_HostSame_StoredLater()
    // CLAIM: Card host with UpdatePropagation Both, a part with OnNewRecord, 0 stored rows, CurrPage.Update(false) on the new row with the host row unchanged: the typed row is kept and stored later.
    begin
        Initialize(0, false, false);
        RunCardBothNew();
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'L.NEW(below=true x=0) L.AGCR(0  q=0 x=0)');
        Observer.Expect('new stored', 't=1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW x=) L.V.end(0 NEW) H.AGR(t=1 x.t=1) H.AGCR(t=1 x.t=1)');
        Observer.Expect('item stored', 't=1');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 't=1');
        Observer.Expect('item shown', 'line=0 item=NEW qty=0 total=1');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', '');
        Observer.Expect('qty stored', 't=1');
        Observer.Expect('qty read ok', 'true');
        Observer.Expect('qty read log', '');
        Observer.Expect('qty read stored', 't=1');
        Observer.Expect('qty shown', 'line=0 item=NEW qty=7 total=1');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.INSR(20000 NEW q=7) T.INS(20000 NEW q=7)');
        Observer.Expect('close stored', 't=1 20000:NEW:7');
        Observer.Verify();
    end;

    [Test]
    procedure NewPartRow_CardBoth_New_1Rows_UpdateTrue_HostChanged_StoredAtOnce()
    // CLAIM: Card host with UpdatePropagation Both, a part with OnNewRecord, 1 stored rows, CurrPage.Update(true) on the new row after its code changed the stored host row: the typed row is stored by the SetValue.
    begin
        Initialize(1, true, true);
        RunCardBothNew();
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'L.NEW(below=true x=10000) L.AGCR(0  q=0 x=0)');
        Observer.Expect('new stored', 't=1 10000:R1:1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW x=) L.INSR(20000 NEW q=0) T.INS(20000 NEW q=0) L.V.end(20000 NEW) H.AGR(t=2 x.t=1) H.AGCR(t=2 x.t=1) L.AGR(20000 NEW q=0 x=0) L.AGR(10000 R1 q=1 x=20000) L.AGR(20000 NEW q=0 x=10000) L.AGR(20000 NEW q=0 x=20000) L.AGCR(20000 NEW q=0 x=20000)');
        Observer.Expect('item stored', 't=2 10000:R1:1 20000:NEW:0');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 't=2 10000:R1:1 20000:NEW:0');
        Observer.Expect('item shown', 'line=20000 item=NEW qty=0 total=2');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', '');
        Observer.Expect('qty stored', 't=2 10000:R1:1 20000:NEW:0');
        Observer.Expect('qty read ok', 'true');
        Observer.Expect('qty read log', '');
        Observer.Expect('qty read stored', 't=2 10000:R1:1 20000:NEW:0');
        Observer.Expect('qty shown', 'line=20000 item=NEW qty=7 total=2');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.MODR(20000 NEW q=7) T.MOD(20000 NEW q=7)');
        Observer.Expect('close stored', 't=2 10000:R1:1 20000:NEW:7');
        Observer.Verify();
    end;

    [Test]
    procedure NewPartRow_CardBoth_New_1Rows_UpdateTrue_HostSame_StoredAtOnce()
    // CLAIM: Card host with UpdatePropagation Both, a part with OnNewRecord, 1 stored rows, CurrPage.Update(true) on the new row with the host row unchanged: the typed row is stored by the SetValue.
    begin
        Initialize(1, true, false);
        RunCardBothNew();
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'L.NEW(below=true x=10000) L.AGCR(0  q=0 x=0)');
        Observer.Expect('new stored', 't=1 10000:R1:1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW x=) L.INSR(20000 NEW q=0) T.INS(20000 NEW q=0) L.V.end(20000 NEW) H.AGR(t=1 x.t=1) H.AGCR(t=1 x.t=1) L.AGR(20000 NEW q=0 x=0) L.AGR(10000 R1 q=1 x=20000) L.AGR(20000 NEW q=0 x=10000) L.AGR(20000 NEW q=0 x=20000) L.AGCR(20000 NEW q=0 x=20000)');
        Observer.Expect('item stored', 't=1 10000:R1:1 20000:NEW:0');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 't=1 10000:R1:1 20000:NEW:0');
        Observer.Expect('item shown', 'line=20000 item=NEW qty=0 total=1');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', '');
        Observer.Expect('qty stored', 't=1 10000:R1:1 20000:NEW:0');
        Observer.Expect('qty read ok', 'true');
        Observer.Expect('qty read log', '');
        Observer.Expect('qty read stored', 't=1 10000:R1:1 20000:NEW:0');
        Observer.Expect('qty shown', 'line=20000 item=NEW qty=7 total=1');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.MODR(20000 NEW q=7) T.MOD(20000 NEW q=7)');
        Observer.Expect('close stored', 't=1 10000:R1:1 20000:NEW:7');
        Observer.Verify();
    end;

    [Test]
    procedure NewPartRow_CardBoth_New_1Rows_UpdateFalse_HostChanged_StoredLater()
    // CLAIM: Card host with UpdatePropagation Both, a part with OnNewRecord, 1 stored rows, CurrPage.Update(false) on the new row after its code changed the stored host row: the typed row is kept and stored later.
    begin
        Initialize(1, false, true);
        RunCardBothNew();
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'L.NEW(below=true x=10000) L.AGCR(0  q=0 x=0)');
        Observer.Expect('new stored', 't=1 10000:R1:1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW x=) L.V.end(0 NEW) H.AGR(t=2 x.t=1) H.AGCR(t=2 x.t=1)');
        Observer.Expect('item stored', 't=2 10000:R1:1');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 't=2 10000:R1:1');
        Observer.Expect('item shown', 'line=0 item=NEW qty=0 total=2');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', '');
        Observer.Expect('qty stored', 't=2 10000:R1:1');
        Observer.Expect('qty read ok', 'true');
        Observer.Expect('qty read log', '');
        Observer.Expect('qty read stored', 't=2 10000:R1:1');
        Observer.Expect('qty shown', 'line=0 item=NEW qty=7 total=2');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.INSR(20000 NEW q=7) T.INS(20000 NEW q=7)');
        Observer.Expect('close stored', 't=2 10000:R1:1 20000:NEW:7');
        Observer.Verify();
    end;

    [Test]
    procedure NewPartRow_CardBoth_New_1Rows_UpdateFalse_HostSame_StoredLater()
    // CLAIM: Card host with UpdatePropagation Both, a part with OnNewRecord, 1 stored rows, CurrPage.Update(false) on the new row with the host row unchanged: the typed row is kept and stored later.
    begin
        Initialize(1, false, false);
        RunCardBothNew();
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'L.NEW(below=true x=10000) L.AGCR(0  q=0 x=0)');
        Observer.Expect('new stored', 't=1 10000:R1:1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW x=) L.V.end(0 NEW) H.AGR(t=1 x.t=1) H.AGCR(t=1 x.t=1)');
        Observer.Expect('item stored', 't=1 10000:R1:1');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 't=1 10000:R1:1');
        Observer.Expect('item shown', 'line=0 item=NEW qty=0 total=1');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', '');
        Observer.Expect('qty stored', 't=1 10000:R1:1');
        Observer.Expect('qty read ok', 'true');
        Observer.Expect('qty read log', '');
        Observer.Expect('qty read stored', 't=1 10000:R1:1');
        Observer.Expect('qty shown', 'line=0 item=NEW qty=7 total=1');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.INSR(20000 NEW q=7) T.INS(20000 NEW q=7)');
        Observer.Expect('close stored', 't=1 10000:R1:1 20000:NEW:7');
        Observer.Verify();
    end;

    [Test]
    procedure NewPartRow_Document_Plain_0Rows_UpdateTrue_HostChanged_StoredAtOnce()
    // CLAIM: Document host, a part without OnNewRecord, 0 stored rows, CurrPage.Update(true) on the new row after its code changed the stored host row: the typed row is stored by the SetValue.
    begin
        Initialize(0, true, true);
        RunDocumentPlain();
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'L.AGCR(0  q=0 x=0)');
        Observer.Expect('new stored', 't=1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW x=) L.INSR(20000 NEW q=0) T.INS(20000 NEW q=0) L.V.end(20000 NEW) L.AGR(20000 NEW q=0 x=0) L.AGR(20000 NEW q=0 x=20000) L.AGCR(20000 NEW q=0 x=20000) H.AGR(t=2 x.t=1) H.AGCR(t=2 x.t=1)');
        Observer.Expect('item stored', 't=2 20000:NEW:0');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 't=2 20000:NEW:0');
        Observer.Expect('item shown', 'line=20000 item=NEW qty=0 total=2');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', '');
        Observer.Expect('qty stored', 't=2 20000:NEW:0');
        Observer.Expect('qty read ok', 'true');
        Observer.Expect('qty read log', '');
        Observer.Expect('qty read stored', 't=2 20000:NEW:0');
        Observer.Expect('qty shown', 'line=20000 item=NEW qty=7 total=2');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.MODR(20000 NEW q=7) T.MOD(20000 NEW q=7)');
        Observer.Expect('close stored', 't=2 20000:NEW:7');
        Observer.Verify();
    end;

    [Test]
    procedure NewPartRow_Document_Plain_0Rows_UpdateTrue_HostSame_StoredAtOnce()
    // CLAIM: Document host, a part without OnNewRecord, 0 stored rows, CurrPage.Update(true) on the new row with the host row unchanged: the typed row is stored by the SetValue.
    begin
        Initialize(0, true, false);
        RunDocumentPlain();
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'L.AGCR(0  q=0 x=0)');
        Observer.Expect('new stored', 't=1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW x=) L.INSR(20000 NEW q=0) T.INS(20000 NEW q=0) L.V.end(20000 NEW) L.AGR(20000 NEW q=0 x=0) L.AGR(20000 NEW q=0 x=20000) L.AGCR(20000 NEW q=0 x=20000)');
        Observer.Expect('item stored', 't=1 20000:NEW:0');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 't=1 20000:NEW:0');
        Observer.Expect('item shown', 'line=20000 item=NEW qty=0 total=1');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', '');
        Observer.Expect('qty stored', 't=1 20000:NEW:0');
        Observer.Expect('qty read ok', 'true');
        Observer.Expect('qty read log', '');
        Observer.Expect('qty read stored', 't=1 20000:NEW:0');
        Observer.Expect('qty shown', 'line=20000 item=NEW qty=7 total=1');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.MODR(20000 NEW q=7) T.MOD(20000 NEW q=7)');
        Observer.Expect('close stored', 't=1 20000:NEW:7');
        Observer.Verify();
    end;

    [Test]
    procedure NewPartRow_Document_Plain_0Rows_UpdateFalse_HostChanged_Dropped()
    // CLAIM: Document host, a part without OnNewRecord, 0 stored rows, CurrPage.Update(false) on the new row after its code changed the stored host row: the typed row is dropped and never stored.
    begin
        Initialize(0, false, true);
        RunDocumentPlain();
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'L.AGCR(0  q=0 x=0)');
        Observer.Expect('new stored', 't=1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW x=) L.V.end(0 NEW) L.AGCR(0  q=0 x=0) L.AGCR(0  q=0 x=0) L.AGCR(0  q=0 x=0) H.AGR(t=2 x.t=1) H.AGCR(t=2 x.t=1)');
        Observer.Expect('item stored', 't=2');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 't=2');
        Observer.Expect('item shown', 'line=0 item= qty=0 total=2');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', '');
        Observer.Expect('qty stored', 't=2');
        Observer.Expect('qty read ok', 'true');
        Observer.Expect('qty read log', '');
        Observer.Expect('qty read stored', 't=2');
        Observer.Expect('qty shown', 'line=0 item= qty=7 total=2');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.INSR(10000  q=7) T.INS(10000  q=7)');
        Observer.Expect('close stored', 't=2 10000::7');
        Observer.Verify();
    end;

    [Test]
    procedure NewPartRow_Document_Plain_0Rows_UpdateFalse_HostSame_Dropped()
    // CLAIM: Document host, a part without OnNewRecord, 0 stored rows, CurrPage.Update(false) on the new row with the host row unchanged: the typed row is dropped and never stored.
    begin
        Initialize(0, false, false);
        RunDocumentPlain();
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'L.AGCR(0  q=0 x=0)');
        Observer.Expect('new stored', 't=1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW x=) L.V.end(0 NEW) L.AGCR(0  q=0 x=0) L.AGCR(0  q=0 x=0) L.AGCR(0  q=0 x=0)');
        Observer.Expect('item stored', 't=1');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 't=1');
        Observer.Expect('item shown', 'line=0 item= qty=0 total=1');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', '');
        Observer.Expect('qty stored', 't=1');
        Observer.Expect('qty read ok', 'true');
        Observer.Expect('qty read log', '');
        Observer.Expect('qty read stored', 't=1');
        Observer.Expect('qty shown', 'line=0 item= qty=7 total=1');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.INSR(10000  q=7) T.INS(10000  q=7)');
        Observer.Expect('close stored', 't=1 10000::7');
        Observer.Verify();
    end;

    [Test]
    procedure NewPartRow_Document_Plain_1Rows_UpdateTrue_HostChanged_StoredAtOnce()
    // CLAIM: Document host, a part without OnNewRecord, 1 stored rows, CurrPage.Update(true) on the new row after its code changed the stored host row: the typed row is stored by the SetValue.
    begin
        Initialize(1, true, true);
        RunDocumentPlain();
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'L.AGCR(0  q=0 x=0)');
        Observer.Expect('new stored', 't=1 10000:R1:1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW x=) L.INSR(20000 NEW q=0) T.INS(20000 NEW q=0) L.V.end(20000 NEW) L.AGR(20000 NEW q=0 x=0) L.AGR(10000 R1 q=1 x=20000) L.AGR(20000 NEW q=0 x=10000) L.AGR(20000 NEW q=0 x=20000) L.AGCR(20000 NEW q=0 x=20000) H.AGR(t=2 x.t=1) H.AGCR(t=2 x.t=1)');
        Observer.Expect('item stored', 't=2 10000:R1:1 20000:NEW:0');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 't=2 10000:R1:1 20000:NEW:0');
        Observer.Expect('item shown', 'line=20000 item=NEW qty=0 total=2');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', '');
        Observer.Expect('qty stored', 't=2 10000:R1:1 20000:NEW:0');
        Observer.Expect('qty read ok', 'true');
        Observer.Expect('qty read log', '');
        Observer.Expect('qty read stored', 't=2 10000:R1:1 20000:NEW:0');
        Observer.Expect('qty shown', 'line=20000 item=NEW qty=7 total=2');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.MODR(20000 NEW q=7) T.MOD(20000 NEW q=7)');
        Observer.Expect('close stored', 't=2 10000:R1:1 20000:NEW:7');
        Observer.Verify();
    end;

    [Test]
    procedure NewPartRow_Document_Plain_1Rows_UpdateTrue_HostSame_StoredAtOnce()
    // CLAIM: Document host, a part without OnNewRecord, 1 stored rows, CurrPage.Update(true) on the new row with the host row unchanged: the typed row is stored by the SetValue.
    begin
        Initialize(1, true, false);
        RunDocumentPlain();
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'L.AGCR(0  q=0 x=0)');
        Observer.Expect('new stored', 't=1 10000:R1:1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW x=) L.INSR(20000 NEW q=0) T.INS(20000 NEW q=0) L.V.end(20000 NEW) L.AGR(20000 NEW q=0 x=0) L.AGR(10000 R1 q=1 x=20000) L.AGR(20000 NEW q=0 x=10000) L.AGR(20000 NEW q=0 x=20000) L.AGCR(20000 NEW q=0 x=20000)');
        Observer.Expect('item stored', 't=1 10000:R1:1 20000:NEW:0');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 't=1 10000:R1:1 20000:NEW:0');
        Observer.Expect('item shown', 'line=20000 item=NEW qty=0 total=1');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', '');
        Observer.Expect('qty stored', 't=1 10000:R1:1 20000:NEW:0');
        Observer.Expect('qty read ok', 'true');
        Observer.Expect('qty read log', '');
        Observer.Expect('qty read stored', 't=1 10000:R1:1 20000:NEW:0');
        Observer.Expect('qty shown', 'line=20000 item=NEW qty=7 total=1');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.MODR(20000 NEW q=7) T.MOD(20000 NEW q=7)');
        Observer.Expect('close stored', 't=1 10000:R1:1 20000:NEW:7');
        Observer.Verify();
    end;

    [Test]
    procedure NewPartRow_Document_New_0Rows_UpdateTrue_HostChanged_StoredAtOnce()
    // CLAIM: Document host, a part with OnNewRecord, 0 stored rows, CurrPage.Update(true) on the new row after its code changed the stored host row: the typed row is stored by the SetValue.
    begin
        Initialize(0, true, true);
        RunDocumentNew();
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'L.NEW(below=true x=0) L.AGCR(0  q=0 x=0)');
        Observer.Expect('new stored', 't=1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW x=) L.INSR(20000 NEW q=0) T.INS(20000 NEW q=0) L.V.end(20000 NEW) L.AGR(20000 NEW q=0 x=0) L.AGR(20000 NEW q=0 x=20000) L.AGCR(20000 NEW q=0 x=20000) H.AGR(t=2 x.t=1) H.AGCR(t=2 x.t=1)');
        Observer.Expect('item stored', 't=2 20000:NEW:0');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 't=2 20000:NEW:0');
        Observer.Expect('item shown', 'line=20000 item=NEW qty=0 total=2');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', '');
        Observer.Expect('qty stored', 't=2 20000:NEW:0');
        Observer.Expect('qty read ok', 'true');
        Observer.Expect('qty read log', '');
        Observer.Expect('qty read stored', 't=2 20000:NEW:0');
        Observer.Expect('qty shown', 'line=20000 item=NEW qty=7 total=2');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.MODR(20000 NEW q=7) T.MOD(20000 NEW q=7)');
        Observer.Expect('close stored', 't=2 20000:NEW:7');
        Observer.Verify();
    end;

    [Test]
    procedure NewPartRow_Document_New_0Rows_UpdateTrue_HostSame_StoredAtOnce()
    // CLAIM: Document host, a part with OnNewRecord, 0 stored rows, CurrPage.Update(true) on the new row with the host row unchanged: the typed row is stored by the SetValue.
    begin
        Initialize(0, true, false);
        RunDocumentNew();
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'L.NEW(below=true x=0) L.AGCR(0  q=0 x=0)');
        Observer.Expect('new stored', 't=1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW x=) L.INSR(20000 NEW q=0) T.INS(20000 NEW q=0) L.V.end(20000 NEW) L.AGR(20000 NEW q=0 x=0) L.AGR(20000 NEW q=0 x=20000) L.AGCR(20000 NEW q=0 x=20000)');
        Observer.Expect('item stored', 't=1 20000:NEW:0');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 't=1 20000:NEW:0');
        Observer.Expect('item shown', 'line=20000 item=NEW qty=0 total=1');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', '');
        Observer.Expect('qty stored', 't=1 20000:NEW:0');
        Observer.Expect('qty read ok', 'true');
        Observer.Expect('qty read log', '');
        Observer.Expect('qty read stored', 't=1 20000:NEW:0');
        Observer.Expect('qty shown', 'line=20000 item=NEW qty=7 total=1');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.MODR(20000 NEW q=7) T.MOD(20000 NEW q=7)');
        Observer.Expect('close stored', 't=1 20000:NEW:7');
        Observer.Verify();
    end;

    [Test]
    procedure NewPartRow_Document_New_0Rows_UpdateFalse_HostChanged_Dropped()
    // CLAIM: Document host, a part with OnNewRecord, 0 stored rows, CurrPage.Update(false) on the new row after its code changed the stored host row: the typed row is dropped and never stored.
    begin
        Initialize(0, false, true);
        RunDocumentNew();
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'L.NEW(below=true x=0) L.AGCR(0  q=0 x=0)');
        Observer.Expect('new stored', 't=1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW x=) L.V.end(0 NEW) L.NEW(below=true x=0) L.AGCR(0  q=0 x=0) L.NEW(below=true x=0) L.AGCR(0  q=0 x=0) L.NEW(below=true x=0) L.AGCR(0  q=0 x=0) H.AGR(t=2 x.t=1) H.AGCR(t=2 x.t=1)');
        Observer.Expect('item stored', 't=2');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 't=2');
        Observer.Expect('item shown', 'line=0 item= qty=0 total=2');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', '');
        Observer.Expect('qty stored', 't=2');
        Observer.Expect('qty read ok', 'true');
        Observer.Expect('qty read log', '');
        Observer.Expect('qty read stored', 't=2');
        Observer.Expect('qty shown', 'line=0 item= qty=7 total=2');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.INSR(10000  q=7) T.INS(10000  q=7)');
        Observer.Expect('close stored', 't=2 10000::7');
        Observer.Verify();
    end;

    [Test]
    procedure NewPartRow_Document_New_0Rows_UpdateFalse_HostSame_Dropped()
    // CLAIM: Document host, a part with OnNewRecord, 0 stored rows, CurrPage.Update(false) on the new row with the host row unchanged: the typed row is dropped and never stored.
    begin
        Initialize(0, false, false);
        RunDocumentNew();
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'L.NEW(below=true x=0) L.AGCR(0  q=0 x=0)');
        Observer.Expect('new stored', 't=1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW x=) L.V.end(0 NEW) L.NEW(below=true x=0) L.AGCR(0  q=0 x=0) L.NEW(below=true x=0) L.AGCR(0  q=0 x=0) L.NEW(below=true x=0) L.AGCR(0  q=0 x=0)');
        Observer.Expect('item stored', 't=1');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 't=1');
        Observer.Expect('item shown', 'line=0 item= qty=0 total=1');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', '');
        Observer.Expect('qty stored', 't=1');
        Observer.Expect('qty read ok', 'true');
        Observer.Expect('qty read log', '');
        Observer.Expect('qty read stored', 't=1');
        Observer.Expect('qty shown', 'line=0 item= qty=7 total=1');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.INSR(10000  q=7) T.INS(10000  q=7)');
        Observer.Expect('close stored', 't=1 10000::7');
        Observer.Verify();
    end;

    [Test]
    procedure NewPartRow_Document_New_1Rows_UpdateTrue_HostChanged_StoredAtOnce()
    // CLAIM: Document host, a part with OnNewRecord, 1 stored rows, CurrPage.Update(true) on the new row after its code changed the stored host row: the typed row is stored by the SetValue.
    begin
        Initialize(1, true, true);
        RunDocumentNew();
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'L.NEW(below=true x=10000) L.AGCR(0  q=0 x=0)');
        Observer.Expect('new stored', 't=1 10000:R1:1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW x=) L.INSR(20000 NEW q=0) T.INS(20000 NEW q=0) L.V.end(20000 NEW) L.AGR(20000 NEW q=0 x=0) L.AGR(10000 R1 q=1 x=20000) L.AGR(20000 NEW q=0 x=10000) L.AGR(20000 NEW q=0 x=20000) L.AGCR(20000 NEW q=0 x=20000) H.AGR(t=2 x.t=1) H.AGCR(t=2 x.t=1)');
        Observer.Expect('item stored', 't=2 10000:R1:1 20000:NEW:0');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 't=2 10000:R1:1 20000:NEW:0');
        Observer.Expect('item shown', 'line=20000 item=NEW qty=0 total=2');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', '');
        Observer.Expect('qty stored', 't=2 10000:R1:1 20000:NEW:0');
        Observer.Expect('qty read ok', 'true');
        Observer.Expect('qty read log', '');
        Observer.Expect('qty read stored', 't=2 10000:R1:1 20000:NEW:0');
        Observer.Expect('qty shown', 'line=20000 item=NEW qty=7 total=2');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.MODR(20000 NEW q=7) T.MOD(20000 NEW q=7)');
        Observer.Expect('close stored', 't=2 10000:R1:1 20000:NEW:7');
        Observer.Verify();
    end;

    [Test]
    procedure NewPartRow_Document_New_1Rows_UpdateTrue_HostSame_StoredAtOnce()
    // CLAIM: Document host, a part with OnNewRecord, 1 stored rows, CurrPage.Update(true) on the new row with the host row unchanged: the typed row is stored by the SetValue.
    begin
        Initialize(1, true, false);
        RunDocumentNew();
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'L.NEW(below=true x=10000) L.AGCR(0  q=0 x=0)');
        Observer.Expect('new stored', 't=1 10000:R1:1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW x=) L.INSR(20000 NEW q=0) T.INS(20000 NEW q=0) L.V.end(20000 NEW) L.AGR(20000 NEW q=0 x=0) L.AGR(10000 R1 q=1 x=20000) L.AGR(20000 NEW q=0 x=10000) L.AGR(20000 NEW q=0 x=20000) L.AGCR(20000 NEW q=0 x=20000)');
        Observer.Expect('item stored', 't=1 10000:R1:1 20000:NEW:0');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 't=1 10000:R1:1 20000:NEW:0');
        Observer.Expect('item shown', 'line=20000 item=NEW qty=0 total=1');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', '');
        Observer.Expect('qty stored', 't=1 10000:R1:1 20000:NEW:0');
        Observer.Expect('qty read ok', 'true');
        Observer.Expect('qty read log', '');
        Observer.Expect('qty read stored', 't=1 10000:R1:1 20000:NEW:0');
        Observer.Expect('qty shown', 'line=20000 item=NEW qty=7 total=1');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.MODR(20000 NEW q=7) T.MOD(20000 NEW q=7)');
        Observer.Expect('close stored', 't=1 10000:R1:1 20000:NEW:7');
        Observer.Verify();
    end;

    [Test]
    procedure NewPartRow_Document_New_1Rows_UpdateFalse_HostChanged_Dropped()
    // CLAIM: Document host, a part with OnNewRecord, 1 stored rows, CurrPage.Update(false) on the new row after its code changed the stored host row: the typed row is dropped and never stored.
    begin
        Initialize(1, false, true);
        RunDocumentNew();
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'L.NEW(below=true x=10000) L.AGCR(0  q=0 x=0)');
        Observer.Expect('new stored', 't=1 10000:R1:1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW x=) L.V.end(0 NEW) L.AGR(10000 R1 q=1 x=0) L.AGR(10000 R1 q=1 x=10000) L.AGR(10000 R1 q=1 x=10000) L.AGCR(10000 R1 q=1 x=10000) L.NEW(below=true x=10000) L.AGCR(0  q=0 x=0) H.AGR(t=2 x.t=1) H.AGCR(t=2 x.t=1)');
        Observer.Expect('item stored', 't=2 10000:R1:1');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 't=2 10000:R1:1');
        Observer.Expect('item shown', 'line=0 item= qty=0 total=2');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', '');
        Observer.Expect('qty stored', 't=2 10000:R1:1');
        Observer.Expect('qty read ok', 'true');
        Observer.Expect('qty read log', '');
        Observer.Expect('qty read stored', 't=2 10000:R1:1');
        Observer.Expect('qty shown', 'line=0 item= qty=7 total=2');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.INSR(20000  q=7) T.INS(20000  q=7)');
        Observer.Expect('close stored', 't=2 10000:R1:1 20000::7');
        Observer.Verify();
    end;

    [Test]
    procedure NewPartRow_Document_New_1Rows_UpdateFalse_HostSame_Dropped()
    // CLAIM: Document host, a part with OnNewRecord, 1 stored rows, CurrPage.Update(false) on the new row with the host row unchanged: the typed row is dropped and never stored.
    begin
        Initialize(1, false, false);
        RunDocumentNew();
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'L.NEW(below=true x=10000) L.AGCR(0  q=0 x=0)');
        Observer.Expect('new stored', 't=1 10000:R1:1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW x=) L.V.end(0 NEW) L.AGR(10000 R1 q=1 x=0) L.AGR(10000 R1 q=1 x=10000) L.AGR(10000 R1 q=1 x=10000) L.AGCR(10000 R1 q=1 x=10000) L.NEW(below=true x=10000) L.AGCR(0  q=0 x=0)');
        Observer.Expect('item stored', 't=1 10000:R1:1');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 't=1 10000:R1:1');
        Observer.Expect('item shown', 'line=0 item= qty=0 total=1');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', '');
        Observer.Expect('qty stored', 't=1 10000:R1:1');
        Observer.Expect('qty read ok', 'true');
        Observer.Expect('qty read log', '');
        Observer.Expect('qty read stored', 't=1 10000:R1:1');
        Observer.Expect('qty shown', 'line=0 item= qty=7 total=1');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.INSR(20000  q=7) T.INS(20000  q=7)');
        Observer.Expect('close stored', 't=1 10000:R1:1 20000::7');
        Observer.Verify();
    end;

    [Test]
    procedure NewPartRow_ListPlus_Plain_0Rows_UpdateTrue_HostChanged_StoredAtOnce()
    // CLAIM: ListPlus host, a part without OnNewRecord, 0 stored rows, CurrPage.Update(true) on the new row after its code changed the stored host row: the typed row is stored by the SetValue.
    begin
        Initialize(0, true, true);
        RunListPlusPlain();
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'L.AGCR(0  q=0 x=0)');
        Observer.Expect('new stored', 't=1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW x=) L.INSR(20000 NEW q=0) T.INS(20000 NEW q=0) L.V.end(20000 NEW) L.AGR(20000 NEW q=0 x=0) L.AGR(20000 NEW q=0 x=20000) L.AGCR(20000 NEW q=0 x=20000) H.AGR(t=2 x.t=1) H.AGCR(t=2 x.t=1)');
        Observer.Expect('item stored', 't=2 20000:NEW:0');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 't=2 20000:NEW:0');
        Observer.Expect('item shown', 'line=20000 item=NEW qty=0 total=2');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', '');
        Observer.Expect('qty stored', 't=2 20000:NEW:0');
        Observer.Expect('qty read ok', 'true');
        Observer.Expect('qty read log', '');
        Observer.Expect('qty read stored', 't=2 20000:NEW:0');
        Observer.Expect('qty shown', 'line=20000 item=NEW qty=7 total=2');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.MODR(20000 NEW q=7) T.MOD(20000 NEW q=7)');
        Observer.Expect('close stored', 't=2 20000:NEW:7');
        Observer.Verify();
    end;

    [Test]
    procedure NewPartRow_ListPlus_Plain_0Rows_UpdateTrue_HostSame_StoredAtOnce()
    // CLAIM: ListPlus host, a part without OnNewRecord, 0 stored rows, CurrPage.Update(true) on the new row with the host row unchanged: the typed row is stored by the SetValue.
    begin
        Initialize(0, true, false);
        RunListPlusPlain();
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'L.AGCR(0  q=0 x=0)');
        Observer.Expect('new stored', 't=1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW x=) L.INSR(20000 NEW q=0) T.INS(20000 NEW q=0) L.V.end(20000 NEW) L.AGR(20000 NEW q=0 x=0) L.AGR(20000 NEW q=0 x=20000) L.AGCR(20000 NEW q=0 x=20000)');
        Observer.Expect('item stored', 't=1 20000:NEW:0');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 't=1 20000:NEW:0');
        Observer.Expect('item shown', 'line=20000 item=NEW qty=0 total=1');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', '');
        Observer.Expect('qty stored', 't=1 20000:NEW:0');
        Observer.Expect('qty read ok', 'true');
        Observer.Expect('qty read log', '');
        Observer.Expect('qty read stored', 't=1 20000:NEW:0');
        Observer.Expect('qty shown', 'line=20000 item=NEW qty=7 total=1');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.MODR(20000 NEW q=7) T.MOD(20000 NEW q=7)');
        Observer.Expect('close stored', 't=1 20000:NEW:7');
        Observer.Verify();
    end;

    [Test]
    procedure NewPartRow_ListPlus_Plain_0Rows_UpdateFalse_HostChanged_Dropped()
    // CLAIM: ListPlus host, a part without OnNewRecord, 0 stored rows, CurrPage.Update(false) on the new row after its code changed the stored host row: the typed row is dropped and never stored.
    begin
        Initialize(0, false, true);
        RunListPlusPlain();
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'L.AGCR(0  q=0 x=0)');
        Observer.Expect('new stored', 't=1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW x=) L.V.end(0 NEW) L.AGCR(0  q=0 x=0) L.AGCR(0  q=0 x=0) L.AGCR(0  q=0 x=0) H.AGR(t=2 x.t=1) H.AGCR(t=2 x.t=1)');
        Observer.Expect('item stored', 't=2');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 't=2');
        Observer.Expect('item shown', 'line=0 item= qty=0 total=2');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', '');
        Observer.Expect('qty stored', 't=2');
        Observer.Expect('qty read ok', 'true');
        Observer.Expect('qty read log', '');
        Observer.Expect('qty read stored', 't=2');
        Observer.Expect('qty shown', 'line=0 item= qty=7 total=2');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.INSR(10000  q=7) T.INS(10000  q=7)');
        Observer.Expect('close stored', 't=2 10000::7');
        Observer.Verify();
    end;

    [Test]
    procedure NewPartRow_ListPlus_Plain_0Rows_UpdateFalse_HostSame_Dropped()
    // CLAIM: ListPlus host, a part without OnNewRecord, 0 stored rows, CurrPage.Update(false) on the new row with the host row unchanged: the typed row is dropped and never stored.
    begin
        Initialize(0, false, false);
        RunListPlusPlain();
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'L.AGCR(0  q=0 x=0)');
        Observer.Expect('new stored', 't=1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW x=) L.V.end(0 NEW) L.AGCR(0  q=0 x=0) L.AGCR(0  q=0 x=0) L.AGCR(0  q=0 x=0)');
        Observer.Expect('item stored', 't=1');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 't=1');
        Observer.Expect('item shown', 'line=0 item= qty=0 total=1');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', '');
        Observer.Expect('qty stored', 't=1');
        Observer.Expect('qty read ok', 'true');
        Observer.Expect('qty read log', '');
        Observer.Expect('qty read stored', 't=1');
        Observer.Expect('qty shown', 'line=0 item= qty=7 total=1');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.INSR(10000  q=7) T.INS(10000  q=7)');
        Observer.Expect('close stored', 't=1 10000::7');
        Observer.Verify();
    end;

    [Test]
    procedure NewPartRow_ListPlus_Plain_1Rows_UpdateTrue_HostChanged_StoredAtOnce()
    // CLAIM: ListPlus host, a part without OnNewRecord, 1 stored rows, CurrPage.Update(true) on the new row after its code changed the stored host row: the typed row is stored by the SetValue.
    begin
        Initialize(1, true, true);
        RunListPlusPlain();
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'L.AGCR(0  q=0 x=0)');
        Observer.Expect('new stored', 't=1 10000:R1:1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW x=) L.INSR(20000 NEW q=0) T.INS(20000 NEW q=0) L.V.end(20000 NEW) L.AGR(20000 NEW q=0 x=0) L.AGR(10000 R1 q=1 x=20000) L.AGR(20000 NEW q=0 x=10000) L.AGR(20000 NEW q=0 x=20000) L.AGCR(20000 NEW q=0 x=20000) H.AGR(t=2 x.t=1) H.AGCR(t=2 x.t=1)');
        Observer.Expect('item stored', 't=2 10000:R1:1 20000:NEW:0');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 't=2 10000:R1:1 20000:NEW:0');
        Observer.Expect('item shown', 'line=20000 item=NEW qty=0 total=2');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', '');
        Observer.Expect('qty stored', 't=2 10000:R1:1 20000:NEW:0');
        Observer.Expect('qty read ok', 'true');
        Observer.Expect('qty read log', '');
        Observer.Expect('qty read stored', 't=2 10000:R1:1 20000:NEW:0');
        Observer.Expect('qty shown', 'line=20000 item=NEW qty=7 total=2');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.MODR(20000 NEW q=7) T.MOD(20000 NEW q=7)');
        Observer.Expect('close stored', 't=2 10000:R1:1 20000:NEW:7');
        Observer.Verify();
    end;

    [Test]
    procedure NewPartRow_ListPlus_Plain_1Rows_UpdateTrue_HostSame_StoredAtOnce()
    // CLAIM: ListPlus host, a part without OnNewRecord, 1 stored rows, CurrPage.Update(true) on the new row with the host row unchanged: the typed row is stored by the SetValue.
    begin
        Initialize(1, true, false);
        RunListPlusPlain();
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'L.AGCR(0  q=0 x=0)');
        Observer.Expect('new stored', 't=1 10000:R1:1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW x=) L.INSR(20000 NEW q=0) T.INS(20000 NEW q=0) L.V.end(20000 NEW) L.AGR(20000 NEW q=0 x=0) L.AGR(10000 R1 q=1 x=20000) L.AGR(20000 NEW q=0 x=10000) L.AGR(20000 NEW q=0 x=20000) L.AGCR(20000 NEW q=0 x=20000)');
        Observer.Expect('item stored', 't=1 10000:R1:1 20000:NEW:0');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 't=1 10000:R1:1 20000:NEW:0');
        Observer.Expect('item shown', 'line=20000 item=NEW qty=0 total=1');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', '');
        Observer.Expect('qty stored', 't=1 10000:R1:1 20000:NEW:0');
        Observer.Expect('qty read ok', 'true');
        Observer.Expect('qty read log', '');
        Observer.Expect('qty read stored', 't=1 10000:R1:1 20000:NEW:0');
        Observer.Expect('qty shown', 'line=20000 item=NEW qty=7 total=1');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.MODR(20000 NEW q=7) T.MOD(20000 NEW q=7)');
        Observer.Expect('close stored', 't=1 10000:R1:1 20000:NEW:7');
        Observer.Verify();
    end;

    [Test]
    procedure NewPartRow_ListPlus_Plain_1Rows_UpdateFalse_HostChanged_Dropped()
    // CLAIM: ListPlus host, a part without OnNewRecord, 1 stored rows, CurrPage.Update(false) on the new row after its code changed the stored host row: the typed row is dropped and never stored.
    begin
        Initialize(1, false, true);
        RunListPlusPlain();
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'L.AGCR(0  q=0 x=0)');
        Observer.Expect('new stored', 't=1 10000:R1:1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW x=) L.V.end(0 NEW) L.AGR(10000 R1 q=1 x=0) L.AGR(10000 R1 q=1 x=10000) L.AGR(10000 R1 q=1 x=10000) L.AGCR(10000 R1 q=1 x=10000) L.AGCR(0  q=0 x=0) H.AGR(t=2 x.t=1) H.AGCR(t=2 x.t=1)');
        Observer.Expect('item stored', 't=2 10000:R1:1');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 't=2 10000:R1:1');
        Observer.Expect('item shown', 'line=0 item= qty=0 total=2');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', '');
        Observer.Expect('qty stored', 't=2 10000:R1:1');
        Observer.Expect('qty read ok', 'true');
        Observer.Expect('qty read log', '');
        Observer.Expect('qty read stored', 't=2 10000:R1:1');
        Observer.Expect('qty shown', 'line=0 item= qty=7 total=2');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.INSR(20000  q=7) T.INS(20000  q=7)');
        Observer.Expect('close stored', 't=2 10000:R1:1 20000::7');
        Observer.Verify();
    end;

    [Test]
    procedure NewPartRow_ListPlus_Plain_1Rows_UpdateFalse_HostSame_Dropped()
    // CLAIM: ListPlus host, a part without OnNewRecord, 1 stored rows, CurrPage.Update(false) on the new row with the host row unchanged: the typed row is dropped and never stored.
    begin
        Initialize(1, false, false);
        RunListPlusPlain();
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'L.AGCR(0  q=0 x=0)');
        Observer.Expect('new stored', 't=1 10000:R1:1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW x=) L.V.end(0 NEW) L.AGR(10000 R1 q=1 x=0) L.AGR(10000 R1 q=1 x=10000) L.AGR(10000 R1 q=1 x=10000) L.AGCR(10000 R1 q=1 x=10000) L.AGCR(0  q=0 x=0)');
        Observer.Expect('item stored', 't=1 10000:R1:1');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 't=1 10000:R1:1');
        Observer.Expect('item shown', 'line=0 item= qty=0 total=1');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', '');
        Observer.Expect('qty stored', 't=1 10000:R1:1');
        Observer.Expect('qty read ok', 'true');
        Observer.Expect('qty read log', '');
        Observer.Expect('qty read stored', 't=1 10000:R1:1');
        Observer.Expect('qty shown', 'line=0 item= qty=7 total=1');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.INSR(20000  q=7) T.INS(20000  q=7)');
        Observer.Expect('close stored', 't=1 10000:R1:1 20000::7');
        Observer.Verify();
    end;

    [Test]
    procedure NewPartRow_ListPlus_New_0Rows_UpdateTrue_HostChanged_StoredAtOnce()
    // CLAIM: ListPlus host, a part with OnNewRecord, 0 stored rows, CurrPage.Update(true) on the new row after its code changed the stored host row: the typed row is stored by the SetValue.
    begin
        Initialize(0, true, true);
        RunListPlusNew();
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'L.NEW(below=true x=0) L.AGCR(0  q=0 x=0)');
        Observer.Expect('new stored', 't=1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW x=) L.INSR(20000 NEW q=0) T.INS(20000 NEW q=0) L.V.end(20000 NEW) L.AGR(20000 NEW q=0 x=0) L.AGR(20000 NEW q=0 x=20000) L.AGCR(20000 NEW q=0 x=20000) H.AGR(t=2 x.t=1) H.AGCR(t=2 x.t=1)');
        Observer.Expect('item stored', 't=2 20000:NEW:0');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 't=2 20000:NEW:0');
        Observer.Expect('item shown', 'line=20000 item=NEW qty=0 total=2');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', '');
        Observer.Expect('qty stored', 't=2 20000:NEW:0');
        Observer.Expect('qty read ok', 'true');
        Observer.Expect('qty read log', '');
        Observer.Expect('qty read stored', 't=2 20000:NEW:0');
        Observer.Expect('qty shown', 'line=20000 item=NEW qty=7 total=2');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.MODR(20000 NEW q=7) T.MOD(20000 NEW q=7)');
        Observer.Expect('close stored', 't=2 20000:NEW:7');
        Observer.Verify();
    end;

    [Test]
    procedure NewPartRow_ListPlus_New_0Rows_UpdateTrue_HostSame_StoredAtOnce()
    // CLAIM: ListPlus host, a part with OnNewRecord, 0 stored rows, CurrPage.Update(true) on the new row with the host row unchanged: the typed row is stored by the SetValue.
    begin
        Initialize(0, true, false);
        RunListPlusNew();
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'L.NEW(below=true x=0) L.AGCR(0  q=0 x=0)');
        Observer.Expect('new stored', 't=1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW x=) L.INSR(20000 NEW q=0) T.INS(20000 NEW q=0) L.V.end(20000 NEW) L.AGR(20000 NEW q=0 x=0) L.AGR(20000 NEW q=0 x=20000) L.AGCR(20000 NEW q=0 x=20000)');
        Observer.Expect('item stored', 't=1 20000:NEW:0');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 't=1 20000:NEW:0');
        Observer.Expect('item shown', 'line=20000 item=NEW qty=0 total=1');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', '');
        Observer.Expect('qty stored', 't=1 20000:NEW:0');
        Observer.Expect('qty read ok', 'true');
        Observer.Expect('qty read log', '');
        Observer.Expect('qty read stored', 't=1 20000:NEW:0');
        Observer.Expect('qty shown', 'line=20000 item=NEW qty=7 total=1');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.MODR(20000 NEW q=7) T.MOD(20000 NEW q=7)');
        Observer.Expect('close stored', 't=1 20000:NEW:7');
        Observer.Verify();
    end;

    [Test]
    procedure NewPartRow_ListPlus_New_0Rows_UpdateFalse_HostChanged_Dropped()
    // CLAIM: ListPlus host, a part with OnNewRecord, 0 stored rows, CurrPage.Update(false) on the new row after its code changed the stored host row: the typed row is dropped and never stored.
    begin
        Initialize(0, false, true);
        RunListPlusNew();
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'L.NEW(below=true x=0) L.AGCR(0  q=0 x=0)');
        Observer.Expect('new stored', 't=1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW x=) L.V.end(0 NEW) L.NEW(below=true x=0) L.AGCR(0  q=0 x=0) L.NEW(below=true x=0) L.AGCR(0  q=0 x=0) L.NEW(below=true x=0) L.AGCR(0  q=0 x=0) H.AGR(t=2 x.t=1) H.AGCR(t=2 x.t=1)');
        Observer.Expect('item stored', 't=2');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 't=2');
        Observer.Expect('item shown', 'line=0 item= qty=0 total=2');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', '');
        Observer.Expect('qty stored', 't=2');
        Observer.Expect('qty read ok', 'true');
        Observer.Expect('qty read log', '');
        Observer.Expect('qty read stored', 't=2');
        Observer.Expect('qty shown', 'line=0 item= qty=7 total=2');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.INSR(10000  q=7) T.INS(10000  q=7)');
        Observer.Expect('close stored', 't=2 10000::7');
        Observer.Verify();
    end;

    [Test]
    procedure NewPartRow_ListPlus_New_0Rows_UpdateFalse_HostSame_Dropped()
    // CLAIM: ListPlus host, a part with OnNewRecord, 0 stored rows, CurrPage.Update(false) on the new row with the host row unchanged: the typed row is dropped and never stored.
    begin
        Initialize(0, false, false);
        RunListPlusNew();
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'L.NEW(below=true x=0) L.AGCR(0  q=0 x=0)');
        Observer.Expect('new stored', 't=1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW x=) L.V.end(0 NEW) L.NEW(below=true x=0) L.AGCR(0  q=0 x=0) L.NEW(below=true x=0) L.AGCR(0  q=0 x=0) L.NEW(below=true x=0) L.AGCR(0  q=0 x=0)');
        Observer.Expect('item stored', 't=1');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 't=1');
        Observer.Expect('item shown', 'line=0 item= qty=0 total=1');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', '');
        Observer.Expect('qty stored', 't=1');
        Observer.Expect('qty read ok', 'true');
        Observer.Expect('qty read log', '');
        Observer.Expect('qty read stored', 't=1');
        Observer.Expect('qty shown', 'line=0 item= qty=7 total=1');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.INSR(10000  q=7) T.INS(10000  q=7)');
        Observer.Expect('close stored', 't=1 10000::7');
        Observer.Verify();
    end;

    [Test]
    procedure NewPartRow_ListPlus_New_1Rows_UpdateTrue_HostChanged_StoredAtOnce()
    // CLAIM: ListPlus host, a part with OnNewRecord, 1 stored rows, CurrPage.Update(true) on the new row after its code changed the stored host row: the typed row is stored by the SetValue.
    begin
        Initialize(1, true, true);
        RunListPlusNew();
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'L.NEW(below=true x=10000) L.AGCR(0  q=0 x=0)');
        Observer.Expect('new stored', 't=1 10000:R1:1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW x=) L.INSR(20000 NEW q=0) T.INS(20000 NEW q=0) L.V.end(20000 NEW) L.AGR(20000 NEW q=0 x=0) L.AGR(10000 R1 q=1 x=20000) L.AGR(20000 NEW q=0 x=10000) L.AGR(20000 NEW q=0 x=20000) L.AGCR(20000 NEW q=0 x=20000) H.AGR(t=2 x.t=1) H.AGCR(t=2 x.t=1)');
        Observer.Expect('item stored', 't=2 10000:R1:1 20000:NEW:0');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 't=2 10000:R1:1 20000:NEW:0');
        Observer.Expect('item shown', 'line=20000 item=NEW qty=0 total=2');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', '');
        Observer.Expect('qty stored', 't=2 10000:R1:1 20000:NEW:0');
        Observer.Expect('qty read ok', 'true');
        Observer.Expect('qty read log', '');
        Observer.Expect('qty read stored', 't=2 10000:R1:1 20000:NEW:0');
        Observer.Expect('qty shown', 'line=20000 item=NEW qty=7 total=2');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.MODR(20000 NEW q=7) T.MOD(20000 NEW q=7)');
        Observer.Expect('close stored', 't=2 10000:R1:1 20000:NEW:7');
        Observer.Verify();
    end;

    [Test]
    procedure NewPartRow_ListPlus_New_1Rows_UpdateTrue_HostSame_StoredAtOnce()
    // CLAIM: ListPlus host, a part with OnNewRecord, 1 stored rows, CurrPage.Update(true) on the new row with the host row unchanged: the typed row is stored by the SetValue.
    begin
        Initialize(1, true, false);
        RunListPlusNew();
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'L.NEW(below=true x=10000) L.AGCR(0  q=0 x=0)');
        Observer.Expect('new stored', 't=1 10000:R1:1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW x=) L.INSR(20000 NEW q=0) T.INS(20000 NEW q=0) L.V.end(20000 NEW) L.AGR(20000 NEW q=0 x=0) L.AGR(10000 R1 q=1 x=20000) L.AGR(20000 NEW q=0 x=10000) L.AGR(20000 NEW q=0 x=20000) L.AGCR(20000 NEW q=0 x=20000)');
        Observer.Expect('item stored', 't=1 10000:R1:1 20000:NEW:0');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 't=1 10000:R1:1 20000:NEW:0');
        Observer.Expect('item shown', 'line=20000 item=NEW qty=0 total=1');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', '');
        Observer.Expect('qty stored', 't=1 10000:R1:1 20000:NEW:0');
        Observer.Expect('qty read ok', 'true');
        Observer.Expect('qty read log', '');
        Observer.Expect('qty read stored', 't=1 10000:R1:1 20000:NEW:0');
        Observer.Expect('qty shown', 'line=20000 item=NEW qty=7 total=1');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.MODR(20000 NEW q=7) T.MOD(20000 NEW q=7)');
        Observer.Expect('close stored', 't=1 10000:R1:1 20000:NEW:7');
        Observer.Verify();
    end;

    [Test]
    procedure NewPartRow_ListPlus_New_1Rows_UpdateFalse_HostChanged_Dropped()
    // CLAIM: ListPlus host, a part with OnNewRecord, 1 stored rows, CurrPage.Update(false) on the new row after its code changed the stored host row: the typed row is dropped and never stored.
    begin
        Initialize(1, false, true);
        RunListPlusNew();
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'L.NEW(below=true x=10000) L.AGCR(0  q=0 x=0)');
        Observer.Expect('new stored', 't=1 10000:R1:1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW x=) L.V.end(0 NEW) L.AGR(10000 R1 q=1 x=0) L.AGR(10000 R1 q=1 x=10000) L.AGR(10000 R1 q=1 x=10000) L.AGCR(10000 R1 q=1 x=10000) L.NEW(below=true x=10000) L.AGCR(0  q=0 x=0) H.AGR(t=2 x.t=1) H.AGCR(t=2 x.t=1)');
        Observer.Expect('item stored', 't=2 10000:R1:1');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 't=2 10000:R1:1');
        Observer.Expect('item shown', 'line=0 item= qty=0 total=2');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', '');
        Observer.Expect('qty stored', 't=2 10000:R1:1');
        Observer.Expect('qty read ok', 'true');
        Observer.Expect('qty read log', '');
        Observer.Expect('qty read stored', 't=2 10000:R1:1');
        Observer.Expect('qty shown', 'line=0 item= qty=7 total=2');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.INSR(20000  q=7) T.INS(20000  q=7)');
        Observer.Expect('close stored', 't=2 10000:R1:1 20000::7');
        Observer.Verify();
    end;

    [Test]
    procedure NewPartRow_ListPlus_New_1Rows_UpdateFalse_HostSame_Dropped()
    // CLAIM: ListPlus host, a part with OnNewRecord, 1 stored rows, CurrPage.Update(false) on the new row with the host row unchanged: the typed row is dropped and never stored.
    begin
        Initialize(1, false, false);
        RunListPlusNew();
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'L.NEW(below=true x=10000) L.AGCR(0  q=0 x=0)');
        Observer.Expect('new stored', 't=1 10000:R1:1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW x=) L.V.end(0 NEW) L.AGR(10000 R1 q=1 x=0) L.AGR(10000 R1 q=1 x=10000) L.AGR(10000 R1 q=1 x=10000) L.AGCR(10000 R1 q=1 x=10000) L.NEW(below=true x=10000) L.AGCR(0  q=0 x=0)');
        Observer.Expect('item stored', 't=1 10000:R1:1');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 't=1 10000:R1:1');
        Observer.Expect('item shown', 'line=0 item= qty=0 total=1');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', '');
        Observer.Expect('qty stored', 't=1 10000:R1:1');
        Observer.Expect('qty read ok', 'true');
        Observer.Expect('qty read log', '');
        Observer.Expect('qty read stored', 't=1 10000:R1:1');
        Observer.Expect('qty shown', 'line=0 item= qty=7 total=1');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.INSR(20000  q=7) T.INS(20000  q=7)');
        Observer.Expect('close stored', 't=1 10000:R1:1 20000::7');
        Observer.Verify();
    end;

    [Test]
    procedure NewPartRow_Card_Var_0Rows_OpenEdit_HostChanged_StoredAtOnce()
    // CLAIM: Card host, a part whose controls are page variables, with OnNewRecord and OnInsertRecord, 0 stored rows, OpenEdit, CurrPage.Update(true) on the new row after its code changed the stored host row: the typed row is stored by the SetValue.
    begin
        Initialize(0, true, true);
        RunCardVar();
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'L.NEW(below=true x=0) L.AGCR(0  q=0 x=0)');
        Observer.Expect('new stored', 't=1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW) L.INSR(0 NEW q=0) T.INS(10000 NEW q=0) L.V.end(10000 NEW) L.AGR(10000 NEW q=0 x=0) L.AGR(10000 NEW q=0 x=10000) L.AGCR(10000 NEW q=0 x=10000) H.AGR(t=2 x.t=1) H.AGCR(t=2 x.t=1)');
        Observer.Expect('item stored', 't=2 10000:NEW:0');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 't=2 10000:NEW:0');
        Observer.Expect('item shown', 'line=10000 item=NEW qty=0 total=2');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', 'L.Q(10000 NEW 7) L.MODR(10000 NEW q=7) T.MOD(10000 NEW q=7) L.Q.end(10000 NEW) L.AGR(10000 NEW q=7 x=10000) L.AGR(10000 NEW q=7 x=10000) L.AGCR(10000 NEW q=7 x=10000)');
        Observer.Expect('qty stored', 't=2 10000:NEW:7');
        Observer.Expect('qty read ok', 'true');
        Observer.Expect('qty read log', '');
        Observer.Expect('qty read stored', 't=2 10000:NEW:7');
        Observer.Expect('qty shown', 'line=10000 item=NEW qty=7 total=2');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', '');
        Observer.Expect('close stored', 't=2 10000:NEW:7');
        Observer.Verify();
    end;

    [Test]
    procedure NewPartRow_Card_Var_0Rows_OpenEdit_HostSame_StoredAtOnce()
    // CLAIM: Card host, a part whose controls are page variables, with OnNewRecord and OnInsertRecord, 0 stored rows, OpenEdit, CurrPage.Update(true) on the new row with the host row unchanged: the typed row is stored by the SetValue.
    begin
        Initialize(0, true, false);
        RunCardVar();
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'L.NEW(below=true x=0) L.AGCR(0  q=0 x=0)');
        Observer.Expect('new stored', 't=1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW) L.INSR(0 NEW q=0) T.INS(10000 NEW q=0) L.V.end(10000 NEW) L.AGR(10000 NEW q=0 x=0) L.AGR(10000 NEW q=0 x=10000) L.AGCR(10000 NEW q=0 x=10000)');
        Observer.Expect('item stored', 't=1 10000:NEW:0');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 't=1 10000:NEW:0');
        Observer.Expect('item shown', 'line=10000 item=NEW qty=0 total=1');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', 'L.Q(10000 NEW 7) L.MODR(10000 NEW q=7) T.MOD(10000 NEW q=7) L.Q.end(10000 NEW) L.AGR(10000 NEW q=7 x=10000) L.AGR(10000 NEW q=7 x=10000) L.AGCR(10000 NEW q=7 x=10000)');
        Observer.Expect('qty stored', 't=1 10000:NEW:7');
        Observer.Expect('qty read ok', 'true');
        Observer.Expect('qty read log', '');
        Observer.Expect('qty read stored', 't=1 10000:NEW:7');
        Observer.Expect('qty shown', 'line=10000 item=NEW qty=7 total=1');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', '');
        Observer.Expect('close stored', 't=1 10000:NEW:7');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HandleCardVar')]
    procedure NewPartRow_Card_Var_0Rows_RunModal_HostChanged_StoredAtOnce()
    // CLAIM: Card host, a part whose controls are page variables, with OnNewRecord and OnInsertRecord, 0 stored rows, Page.RunModal, CurrPage.Update(true) on the new row after its code changed the stored host row: the typed row is stored by the SetValue.
    begin
        Initialize(0, true, true);
        RunModalCardVar();
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'L.NEW(below=true x=0) L.AGCR(0  q=0 x=0)');
        Observer.Expect('new stored', 't=1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW) L.INSR(0 NEW q=0) T.INS(10000 NEW q=0) L.V.end(10000 NEW) L.AGR(10000 NEW q=0 x=0) L.AGR(10000 NEW q=0 x=10000) L.AGCR(10000 NEW q=0 x=10000) H.AGR(t=2 x.t=1) H.AGCR(t=2 x.t=0)');
        Observer.Expect('item stored', 't=2 10000:NEW:0');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 't=2 10000:NEW:0');
        Observer.Expect('item shown', 'line=10000 item=NEW qty=0 total=2');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', 'L.Q(10000 NEW 7) L.MODR(10000 NEW q=7) T.MOD(10000 NEW q=7) L.Q.end(10000 NEW) L.AGR(10000 NEW q=7 x=10000) L.AGR(10000 NEW q=7 x=10000) L.AGCR(10000 NEW q=7 x=10000)');
        Observer.Expect('qty stored', 't=2 10000:NEW:7');
        Observer.Expect('qty read ok', 'true');
        Observer.Expect('qty read log', '');
        Observer.Expect('qty read stored', 't=2 10000:NEW:7');
        Observer.Expect('qty shown', 'line=10000 item=NEW qty=7 total=2');
        Observer.Expect('answer', 'LookupCancel');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', '');
        Observer.Expect('close stored', 't=2 10000:NEW:7');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HandleCardVar')]
    procedure NewPartRow_Card_Var_0Rows_RunModal_HostSame_StoredAtOnce()
    // CLAIM: Card host, a part whose controls are page variables, with OnNewRecord and OnInsertRecord, 0 stored rows, Page.RunModal, CurrPage.Update(true) on the new row with the host row unchanged: the typed row is stored by the SetValue.
    begin
        Initialize(0, true, false);
        RunModalCardVar();
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'L.NEW(below=true x=0) L.AGCR(0  q=0 x=0)');
        Observer.Expect('new stored', 't=1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW) L.INSR(0 NEW q=0) T.INS(10000 NEW q=0) L.V.end(10000 NEW) L.AGR(10000 NEW q=0 x=0) L.AGR(10000 NEW q=0 x=10000) L.AGCR(10000 NEW q=0 x=10000)');
        Observer.Expect('item stored', 't=1 10000:NEW:0');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 't=1 10000:NEW:0');
        Observer.Expect('item shown', 'line=10000 item=NEW qty=0 total=1');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', 'L.Q(10000 NEW 7) L.MODR(10000 NEW q=7) T.MOD(10000 NEW q=7) L.Q.end(10000 NEW) L.AGR(10000 NEW q=7 x=10000) L.AGR(10000 NEW q=7 x=10000) L.AGCR(10000 NEW q=7 x=10000)');
        Observer.Expect('qty stored', 't=1 10000:NEW:7');
        Observer.Expect('qty read ok', 'true');
        Observer.Expect('qty read log', '');
        Observer.Expect('qty read stored', 't=1 10000:NEW:7');
        Observer.Expect('qty shown', 'line=10000 item=NEW qty=7 total=1');
        Observer.Expect('answer', 'LookupCancel');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', '');
        Observer.Expect('close stored', 't=1 10000:NEW:7');
        Observer.Verify();
    end;

    [Test]
    procedure NewPartRow_Card_Var_1Rows_OpenEdit_HostChanged_StoredAtOnce()
    // CLAIM: Card host, a part whose controls are page variables, with OnNewRecord and OnInsertRecord, 1 stored rows, OpenEdit, CurrPage.Update(true) on the new row after its code changed the stored host row: the typed row is stored by the SetValue.
    begin
        Initialize(1, true, true);
        RunCardVar();
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'L.NEW(below=true x=10000) L.AGCR(0  q=0 x=0)');
        Observer.Expect('new stored', 't=1 10000:R1:1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW) L.INSR(0 NEW q=0) T.INS(20000 NEW q=0) L.V.end(20000 NEW) L.AGR(20000 NEW q=0 x=0) L.AGR(10000 R1 q=1 x=20000) L.AGR(20000 NEW q=0 x=10000) L.AGR(20000 NEW q=0 x=20000) L.AGCR(20000 NEW q=0 x=20000) H.AGR(t=2 x.t=1) H.AGCR(t=2 x.t=1)');
        Observer.Expect('item stored', 't=2 10000:R1:1 20000:NEW:0');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 't=2 10000:R1:1 20000:NEW:0');
        Observer.Expect('item shown', 'line=20000 item=NEW qty=0 total=2');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', 'L.Q(20000 NEW 7) L.MODR(20000 NEW q=7) T.MOD(20000 NEW q=7) L.Q.end(20000 NEW) L.AGR(20000 NEW q=7 x=20000) L.AGR(10000 R1 q=1 x=20000) L.AGR(20000 NEW q=7 x=10000) L.AGR(20000 NEW q=7 x=20000) L.AGCR(20000 NEW q=7 x=20000)');
        Observer.Expect('qty stored', 't=2 10000:R1:1 20000:NEW:7');
        Observer.Expect('qty read ok', 'true');
        Observer.Expect('qty read log', '');
        Observer.Expect('qty read stored', 't=2 10000:R1:1 20000:NEW:7');
        Observer.Expect('qty shown', 'line=20000 item=NEW qty=7 total=2');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', '');
        Observer.Expect('close stored', 't=2 10000:R1:1 20000:NEW:7');
        Observer.Verify();
    end;

    [Test]
    procedure NewPartRow_Card_Var_1Rows_OpenEdit_HostSame_StoredAtOnce()
    // CLAIM: Card host, a part whose controls are page variables, with OnNewRecord and OnInsertRecord, 1 stored rows, OpenEdit, CurrPage.Update(true) on the new row with the host row unchanged: the typed row is stored by the SetValue.
    begin
        Initialize(1, true, false);
        RunCardVar();
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'L.NEW(below=true x=10000) L.AGCR(0  q=0 x=0)');
        Observer.Expect('new stored', 't=1 10000:R1:1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW) L.INSR(0 NEW q=0) T.INS(20000 NEW q=0) L.V.end(20000 NEW) L.AGR(20000 NEW q=0 x=0) L.AGR(10000 R1 q=1 x=20000) L.AGR(20000 NEW q=0 x=10000) L.AGR(20000 NEW q=0 x=20000) L.AGCR(20000 NEW q=0 x=20000)');
        Observer.Expect('item stored', 't=1 10000:R1:1 20000:NEW:0');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 't=1 10000:R1:1 20000:NEW:0');
        Observer.Expect('item shown', 'line=20000 item=NEW qty=0 total=1');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', 'L.Q(20000 NEW 7) L.MODR(20000 NEW q=7) T.MOD(20000 NEW q=7) L.Q.end(20000 NEW) L.AGR(20000 NEW q=7 x=20000) L.AGR(10000 R1 q=1 x=20000) L.AGR(20000 NEW q=7 x=10000) L.AGR(20000 NEW q=7 x=20000) L.AGCR(20000 NEW q=7 x=20000)');
        Observer.Expect('qty stored', 't=1 10000:R1:1 20000:NEW:7');
        Observer.Expect('qty read ok', 'true');
        Observer.Expect('qty read log', '');
        Observer.Expect('qty read stored', 't=1 10000:R1:1 20000:NEW:7');
        Observer.Expect('qty shown', 'line=20000 item=NEW qty=7 total=1');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', '');
        Observer.Expect('close stored', 't=1 10000:R1:1 20000:NEW:7');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HandleCardVar')]
    procedure NewPartRow_Card_Var_1Rows_RunModal_HostChanged_StoredAtOnce()
    // CLAIM: Card host, a part whose controls are page variables, with OnNewRecord and OnInsertRecord, 1 stored rows, Page.RunModal, CurrPage.Update(true) on the new row after its code changed the stored host row: the typed row is stored by the SetValue.
    begin
        Initialize(1, true, true);
        RunModalCardVar();
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'L.NEW(below=true x=10000) L.AGCR(0  q=0 x=0)');
        Observer.Expect('new stored', 't=1 10000:R1:1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW) L.INSR(0 NEW q=0) T.INS(20000 NEW q=0) L.V.end(20000 NEW) L.AGR(20000 NEW q=0 x=0) L.AGR(10000 R1 q=1 x=20000) L.AGR(20000 NEW q=0 x=10000) L.AGR(20000 NEW q=0 x=20000) L.AGCR(20000 NEW q=0 x=20000) H.AGR(t=2 x.t=1) H.AGCR(t=2 x.t=0)');
        Observer.Expect('item stored', 't=2 10000:R1:1 20000:NEW:0');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 't=2 10000:R1:1 20000:NEW:0');
        Observer.Expect('item shown', 'line=20000 item=NEW qty=0 total=2');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', 'L.Q(20000 NEW 7) L.MODR(20000 NEW q=7) T.MOD(20000 NEW q=7) L.Q.end(20000 NEW) L.AGR(20000 NEW q=7 x=20000) L.AGR(10000 R1 q=1 x=20000) L.AGR(20000 NEW q=7 x=10000) L.AGR(20000 NEW q=7 x=20000) L.AGCR(20000 NEW q=7 x=20000)');
        Observer.Expect('qty stored', 't=2 10000:R1:1 20000:NEW:7');
        Observer.Expect('qty read ok', 'true');
        Observer.Expect('qty read log', '');
        Observer.Expect('qty read stored', 't=2 10000:R1:1 20000:NEW:7');
        Observer.Expect('qty shown', 'line=20000 item=NEW qty=7 total=2');
        Observer.Expect('answer', 'LookupCancel');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', '');
        Observer.Expect('close stored', 't=2 10000:R1:1 20000:NEW:7');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HandleCardVar')]
    procedure NewPartRow_Card_Var_1Rows_RunModal_HostSame_StoredAtOnce()
    // CLAIM: Card host, a part whose controls are page variables, with OnNewRecord and OnInsertRecord, 1 stored rows, Page.RunModal, CurrPage.Update(true) on the new row with the host row unchanged: the typed row is stored by the SetValue.
    begin
        Initialize(1, true, false);
        RunModalCardVar();
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'L.NEW(below=true x=10000) L.AGCR(0  q=0 x=0)');
        Observer.Expect('new stored', 't=1 10000:R1:1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW) L.INSR(0 NEW q=0) T.INS(20000 NEW q=0) L.V.end(20000 NEW) L.AGR(20000 NEW q=0 x=0) L.AGR(10000 R1 q=1 x=20000) L.AGR(20000 NEW q=0 x=10000) L.AGR(20000 NEW q=0 x=20000) L.AGCR(20000 NEW q=0 x=20000)');
        Observer.Expect('item stored', 't=1 10000:R1:1 20000:NEW:0');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 't=1 10000:R1:1 20000:NEW:0');
        Observer.Expect('item shown', 'line=20000 item=NEW qty=0 total=1');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', 'L.Q(20000 NEW 7) L.MODR(20000 NEW q=7) T.MOD(20000 NEW q=7) L.Q.end(20000 NEW) L.AGR(20000 NEW q=7 x=20000) L.AGR(10000 R1 q=1 x=20000) L.AGR(20000 NEW q=7 x=10000) L.AGR(20000 NEW q=7 x=20000) L.AGCR(20000 NEW q=7 x=20000)');
        Observer.Expect('qty stored', 't=1 10000:R1:1 20000:NEW:7');
        Observer.Expect('qty read ok', 'true');
        Observer.Expect('qty read log', '');
        Observer.Expect('qty read stored', 't=1 10000:R1:1 20000:NEW:7');
        Observer.Expect('qty shown', 'line=20000 item=NEW qty=7 total=1');
        Observer.Expect('answer', 'LookupCancel');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', '');
        Observer.Expect('close stored', 't=1 10000:R1:1 20000:NEW:7');
        Observer.Verify();
    end;

    [Test]
    procedure NewPartRow_Document_Var_0Rows_OpenEdit_HostChanged_StoredAtOnce()
    // CLAIM: Document host, a part whose controls are page variables, with OnNewRecord and OnInsertRecord, 0 stored rows, OpenEdit, CurrPage.Update(true) on the new row after its code changed the stored host row: the typed row is stored by the SetValue.
    begin
        Initialize(0, true, true);
        RunDocumentVar();
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'L.NEW(below=true x=0) L.AGCR(0  q=0 x=0)');
        Observer.Expect('new stored', 't=1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW) L.INSR(0 NEW q=0) T.INS(10000 NEW q=0) L.V.end(10000 NEW) L.AGR(10000 NEW q=0 x=0) L.AGR(10000 NEW q=0 x=10000) L.AGCR(10000 NEW q=0 x=10000) H.AGR(t=2 x.t=1) H.AGCR(t=2 x.t=1)');
        Observer.Expect('item stored', 't=2 10000:NEW:0');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 't=2 10000:NEW:0');
        Observer.Expect('item shown', 'line=10000 item=NEW qty=0 total=2');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', 'L.Q(10000 NEW 7) L.MODR(10000 NEW q=7) T.MOD(10000 NEW q=7) L.Q.end(10000 NEW) L.AGR(10000 NEW q=7 x=10000) L.AGR(10000 NEW q=7 x=10000) L.AGCR(10000 NEW q=7 x=10000)');
        Observer.Expect('qty stored', 't=2 10000:NEW:7');
        Observer.Expect('qty read ok', 'true');
        Observer.Expect('qty read log', '');
        Observer.Expect('qty read stored', 't=2 10000:NEW:7');
        Observer.Expect('qty shown', 'line=10000 item=NEW qty=7 total=2');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', '');
        Observer.Expect('close stored', 't=2 10000:NEW:7');
        Observer.Verify();
    end;

    [Test]
    procedure NewPartRow_Document_Var_0Rows_OpenEdit_HostSame_StoredAtOnce()
    // CLAIM: Document host, a part whose controls are page variables, with OnNewRecord and OnInsertRecord, 0 stored rows, OpenEdit, CurrPage.Update(true) on the new row with the host row unchanged: the typed row is stored by the SetValue.
    begin
        Initialize(0, true, false);
        RunDocumentVar();
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'L.NEW(below=true x=0) L.AGCR(0  q=0 x=0)');
        Observer.Expect('new stored', 't=1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW) L.INSR(0 NEW q=0) T.INS(10000 NEW q=0) L.V.end(10000 NEW) L.AGR(10000 NEW q=0 x=0) L.AGR(10000 NEW q=0 x=10000) L.AGCR(10000 NEW q=0 x=10000)');
        Observer.Expect('item stored', 't=1 10000:NEW:0');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 't=1 10000:NEW:0');
        Observer.Expect('item shown', 'line=10000 item=NEW qty=0 total=1');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', 'L.Q(10000 NEW 7) L.MODR(10000 NEW q=7) T.MOD(10000 NEW q=7) L.Q.end(10000 NEW) L.AGR(10000 NEW q=7 x=10000) L.AGR(10000 NEW q=7 x=10000) L.AGCR(10000 NEW q=7 x=10000)');
        Observer.Expect('qty stored', 't=1 10000:NEW:7');
        Observer.Expect('qty read ok', 'true');
        Observer.Expect('qty read log', '');
        Observer.Expect('qty read stored', 't=1 10000:NEW:7');
        Observer.Expect('qty shown', 'line=10000 item=NEW qty=7 total=1');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', '');
        Observer.Expect('close stored', 't=1 10000:NEW:7');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HandleDocumentVar')]
    procedure NewPartRow_Document_Var_0Rows_RunModal_HostChanged_StoredAtOnce()
    // CLAIM: Document host, a part whose controls are page variables, with OnNewRecord and OnInsertRecord, 0 stored rows, Page.RunModal, CurrPage.Update(true) on the new row after its code changed the stored host row: the typed row is stored by the SetValue.
    begin
        Initialize(0, true, true);
        RunModalDocumentVar();
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'L.NEW(below=true x=0) L.AGCR(0  q=0 x=0)');
        Observer.Expect('new stored', 't=1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW) L.INSR(0 NEW q=0) T.INS(10000 NEW q=0) L.V.end(10000 NEW) L.AGR(10000 NEW q=0 x=0) L.AGR(10000 NEW q=0 x=10000) L.AGCR(10000 NEW q=0 x=10000) H.AGR(t=2 x.t=1) H.AGCR(t=2 x.t=0)');
        Observer.Expect('item stored', 't=2 10000:NEW:0');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 't=2 10000:NEW:0');
        Observer.Expect('item shown', 'line=10000 item=NEW qty=0 total=2');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', 'L.Q(10000 NEW 7) L.MODR(10000 NEW q=7) T.MOD(10000 NEW q=7) L.Q.end(10000 NEW) L.AGR(10000 NEW q=7 x=10000) L.AGR(10000 NEW q=7 x=10000) L.AGCR(10000 NEW q=7 x=10000)');
        Observer.Expect('qty stored', 't=2 10000:NEW:7');
        Observer.Expect('qty read ok', 'true');
        Observer.Expect('qty read log', '');
        Observer.Expect('qty read stored', 't=2 10000:NEW:7');
        Observer.Expect('qty shown', 'line=10000 item=NEW qty=7 total=2');
        Observer.Expect('answer', 'LookupCancel');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', '');
        Observer.Expect('close stored', 't=2 10000:NEW:7');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HandleDocumentVar')]
    procedure NewPartRow_Document_Var_0Rows_RunModal_HostSame_StoredAtOnce()
    // CLAIM: Document host, a part whose controls are page variables, with OnNewRecord and OnInsertRecord, 0 stored rows, Page.RunModal, CurrPage.Update(true) on the new row with the host row unchanged: the typed row is stored by the SetValue.
    begin
        Initialize(0, true, false);
        RunModalDocumentVar();
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'L.NEW(below=true x=0) L.AGCR(0  q=0 x=0)');
        Observer.Expect('new stored', 't=1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW) L.INSR(0 NEW q=0) T.INS(10000 NEW q=0) L.V.end(10000 NEW) L.AGR(10000 NEW q=0 x=0) L.AGR(10000 NEW q=0 x=10000) L.AGCR(10000 NEW q=0 x=10000)');
        Observer.Expect('item stored', 't=1 10000:NEW:0');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 't=1 10000:NEW:0');
        Observer.Expect('item shown', 'line=10000 item=NEW qty=0 total=1');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', 'L.Q(10000 NEW 7) L.MODR(10000 NEW q=7) T.MOD(10000 NEW q=7) L.Q.end(10000 NEW) L.AGR(10000 NEW q=7 x=10000) L.AGR(10000 NEW q=7 x=10000) L.AGCR(10000 NEW q=7 x=10000)');
        Observer.Expect('qty stored', 't=1 10000:NEW:7');
        Observer.Expect('qty read ok', 'true');
        Observer.Expect('qty read log', '');
        Observer.Expect('qty read stored', 't=1 10000:NEW:7');
        Observer.Expect('qty shown', 'line=10000 item=NEW qty=7 total=1');
        Observer.Expect('answer', 'LookupCancel');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', '');
        Observer.Expect('close stored', 't=1 10000:NEW:7');
        Observer.Verify();
    end;

    [Test]
    procedure NewPartRow_Document_Var_1Rows_OpenEdit_HostChanged_StoredAtOnce()
    // CLAIM: Document host, a part whose controls are page variables, with OnNewRecord and OnInsertRecord, 1 stored rows, OpenEdit, CurrPage.Update(true) on the new row after its code changed the stored host row: the typed row is stored by the SetValue.
    begin
        Initialize(1, true, true);
        RunDocumentVar();
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'L.NEW(below=true x=10000) L.AGCR(0  q=0 x=0)');
        Observer.Expect('new stored', 't=1 10000:R1:1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW) L.INSR(0 NEW q=0) T.INS(20000 NEW q=0) L.V.end(20000 NEW) L.AGR(20000 NEW q=0 x=0) L.AGR(10000 R1 q=1 x=20000) L.AGR(20000 NEW q=0 x=10000) L.AGR(20000 NEW q=0 x=20000) L.AGCR(20000 NEW q=0 x=20000) H.AGR(t=2 x.t=1) H.AGCR(t=2 x.t=1)');
        Observer.Expect('item stored', 't=2 10000:R1:1 20000:NEW:0');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 't=2 10000:R1:1 20000:NEW:0');
        Observer.Expect('item shown', 'line=20000 item=NEW qty=0 total=2');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', 'L.Q(20000 NEW 7) L.MODR(20000 NEW q=7) T.MOD(20000 NEW q=7) L.Q.end(20000 NEW) L.AGR(20000 NEW q=7 x=20000) L.AGR(10000 R1 q=1 x=20000) L.AGR(20000 NEW q=7 x=10000) L.AGR(20000 NEW q=7 x=20000) L.AGCR(20000 NEW q=7 x=20000)');
        Observer.Expect('qty stored', 't=2 10000:R1:1 20000:NEW:7');
        Observer.Expect('qty read ok', 'true');
        Observer.Expect('qty read log', '');
        Observer.Expect('qty read stored', 't=2 10000:R1:1 20000:NEW:7');
        Observer.Expect('qty shown', 'line=20000 item=NEW qty=7 total=2');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', '');
        Observer.Expect('close stored', 't=2 10000:R1:1 20000:NEW:7');
        Observer.Verify();
    end;

    [Test]
    procedure NewPartRow_Document_Var_1Rows_OpenEdit_HostSame_StoredAtOnce()
    // CLAIM: Document host, a part whose controls are page variables, with OnNewRecord and OnInsertRecord, 1 stored rows, OpenEdit, CurrPage.Update(true) on the new row with the host row unchanged: the typed row is stored by the SetValue.
    begin
        Initialize(1, true, false);
        RunDocumentVar();
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'L.NEW(below=true x=10000) L.AGCR(0  q=0 x=0)');
        Observer.Expect('new stored', 't=1 10000:R1:1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW) L.INSR(0 NEW q=0) T.INS(20000 NEW q=0) L.V.end(20000 NEW) L.AGR(20000 NEW q=0 x=0) L.AGR(10000 R1 q=1 x=20000) L.AGR(20000 NEW q=0 x=10000) L.AGR(20000 NEW q=0 x=20000) L.AGCR(20000 NEW q=0 x=20000)');
        Observer.Expect('item stored', 't=1 10000:R1:1 20000:NEW:0');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 't=1 10000:R1:1 20000:NEW:0');
        Observer.Expect('item shown', 'line=20000 item=NEW qty=0 total=1');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', 'L.Q(20000 NEW 7) L.MODR(20000 NEW q=7) T.MOD(20000 NEW q=7) L.Q.end(20000 NEW) L.AGR(20000 NEW q=7 x=20000) L.AGR(10000 R1 q=1 x=20000) L.AGR(20000 NEW q=7 x=10000) L.AGR(20000 NEW q=7 x=20000) L.AGCR(20000 NEW q=7 x=20000)');
        Observer.Expect('qty stored', 't=1 10000:R1:1 20000:NEW:7');
        Observer.Expect('qty read ok', 'true');
        Observer.Expect('qty read log', '');
        Observer.Expect('qty read stored', 't=1 10000:R1:1 20000:NEW:7');
        Observer.Expect('qty shown', 'line=20000 item=NEW qty=7 total=1');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', '');
        Observer.Expect('close stored', 't=1 10000:R1:1 20000:NEW:7');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HandleDocumentVar')]
    procedure NewPartRow_Document_Var_1Rows_RunModal_HostChanged_StoredAtOnce()
    // CLAIM: Document host, a part whose controls are page variables, with OnNewRecord and OnInsertRecord, 1 stored rows, Page.RunModal, CurrPage.Update(true) on the new row after its code changed the stored host row: the typed row is stored by the SetValue.
    begin
        Initialize(1, true, true);
        RunModalDocumentVar();
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'L.NEW(below=true x=10000) L.AGCR(0  q=0 x=0)');
        Observer.Expect('new stored', 't=1 10000:R1:1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW) L.INSR(0 NEW q=0) T.INS(20000 NEW q=0) L.V.end(20000 NEW) L.AGR(20000 NEW q=0 x=0) L.AGR(10000 R1 q=1 x=20000) L.AGR(20000 NEW q=0 x=10000) L.AGR(20000 NEW q=0 x=20000) L.AGCR(20000 NEW q=0 x=20000) H.AGR(t=2 x.t=1) H.AGCR(t=2 x.t=0)');
        Observer.Expect('item stored', 't=2 10000:R1:1 20000:NEW:0');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 't=2 10000:R1:1 20000:NEW:0');
        Observer.Expect('item shown', 'line=20000 item=NEW qty=0 total=2');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', 'L.Q(20000 NEW 7) L.MODR(20000 NEW q=7) T.MOD(20000 NEW q=7) L.Q.end(20000 NEW) L.AGR(20000 NEW q=7 x=20000) L.AGR(10000 R1 q=1 x=20000) L.AGR(20000 NEW q=7 x=10000) L.AGR(20000 NEW q=7 x=20000) L.AGCR(20000 NEW q=7 x=20000)');
        Observer.Expect('qty stored', 't=2 10000:R1:1 20000:NEW:7');
        Observer.Expect('qty read ok', 'true');
        Observer.Expect('qty read log', '');
        Observer.Expect('qty read stored', 't=2 10000:R1:1 20000:NEW:7');
        Observer.Expect('qty shown', 'line=20000 item=NEW qty=7 total=2');
        Observer.Expect('answer', 'LookupCancel');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', '');
        Observer.Expect('close stored', 't=2 10000:R1:1 20000:NEW:7');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HandleDocumentVar')]
    procedure NewPartRow_Document_Var_1Rows_RunModal_HostSame_StoredAtOnce()
    // CLAIM: Document host, a part whose controls are page variables, with OnNewRecord and OnInsertRecord, 1 stored rows, Page.RunModal, CurrPage.Update(true) on the new row with the host row unchanged: the typed row is stored by the SetValue.
    begin
        Initialize(1, true, false);
        RunModalDocumentVar();
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'L.NEW(below=true x=10000) L.AGCR(0  q=0 x=0)');
        Observer.Expect('new stored', 't=1 10000:R1:1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW) L.INSR(0 NEW q=0) T.INS(20000 NEW q=0) L.V.end(20000 NEW) L.AGR(20000 NEW q=0 x=0) L.AGR(10000 R1 q=1 x=20000) L.AGR(20000 NEW q=0 x=10000) L.AGR(20000 NEW q=0 x=20000) L.AGCR(20000 NEW q=0 x=20000)');
        Observer.Expect('item stored', 't=1 10000:R1:1 20000:NEW:0');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 't=1 10000:R1:1 20000:NEW:0');
        Observer.Expect('item shown', 'line=20000 item=NEW qty=0 total=1');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', 'L.Q(20000 NEW 7) L.MODR(20000 NEW q=7) T.MOD(20000 NEW q=7) L.Q.end(20000 NEW) L.AGR(20000 NEW q=7 x=20000) L.AGR(10000 R1 q=1 x=20000) L.AGR(20000 NEW q=7 x=10000) L.AGR(20000 NEW q=7 x=20000) L.AGCR(20000 NEW q=7 x=20000)');
        Observer.Expect('qty stored', 't=1 10000:R1:1 20000:NEW:7');
        Observer.Expect('qty read ok', 'true');
        Observer.Expect('qty read log', '');
        Observer.Expect('qty read stored', 't=1 10000:R1:1 20000:NEW:7');
        Observer.Expect('qty shown', 'line=20000 item=NEW qty=7 total=1');
        Observer.Expect('answer', 'LookupCancel');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', '');
        Observer.Expect('close stored', 't=1 10000:R1:1 20000:NEW:7');
        Observer.Verify();
    end;
}
