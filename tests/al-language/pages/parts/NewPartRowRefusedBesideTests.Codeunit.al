// Scope: in-scope. Fixtures used: Probe Observer (codeunit 69160); own fixtures in NewPartRowHostRowsObjects.al and
// NewPartRowReview2Objects.al.
// BC Documentation: https://learn.microsoft.com/dynamics365/business-central/dev-itpro/developer/methods-auto/page/page-update-method
// OnInsertRecord returns false beside a second part without UpdatePropagation = Both, one stored part row. Cells: D_<second part:
// LinkAgcr, LinkNoAgcr: SubPageLink, with or without OnAfterGetCurrRecord; FaOwn, FnOwn, FaOth, FnOth, FnFirst: a FactBox without
// SubPageLink (Fa with, Fn without OnAfterGetCurrRecord; Own, Oth: the extra row belongs to this or another host row);
// Box: a second part in the FactBox area>_<Card, Document>_<Same, Chg: host row>.
// Probe: measured on a local Business Central 28.5, two runs with equal values.
// BC versions: 27, 28, 29

codeunit 57105 "NPR Refused Beside Tests"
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
    local procedure TryNewLinkAgcrCard(var Host: TestPage "NPX R4 D LinkAgcrCard")
    begin
        Host.Lines.New();
    end;

    [TryFunction]
    local procedure TryItemLinkAgcrCard(var Host: TestPage "NPX R4 D LinkAgcrCard")
    begin
        Host.Lines.ItemF.SetValue('NEW');
    end;

    [TryFunction]
    local procedure TryQtyLinkAgcrCard(var Host: TestPage "NPX R4 D LinkAgcrCard")
    begin
        Host.Lines.QtyF.SetValue(7);
    end;

    [TryFunction]
    local procedure TryShownLinkAgcrCard(var Host: TestPage "NPX R4 D LinkAgcrCard"; var Shown: Text)
    begin
        Shown := 'line=' + Host.Lines.LineNoF.Value() + ' item=' + Host.Lines.ItemF.Value() + ' qty=' + Host.Lines.QtyF.Value();
    end;

    [TryFunction]
    local procedure TryCloseLinkAgcrCard(var Host: TestPage "NPX R4 D LinkAgcrCard")
    begin
        Host.Close();
    end;

    local procedure RunLinkAgcrCard(Stand: Integer; OtherRow: Integer; Typed: Integer; Arm: Boolean; NewHost: Boolean)
    var
        Host: TestPage "NPX R4 D LinkAgcrCard";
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
        ObserveStep('new', TryNewLinkAgcrCard(Host));
        if Typed > 0 then begin
            ObserveStep('item', TryItemLinkAgcrCard(Host));
            ObserveStep('item read', TryShownLinkAgcrCard(Host, Shown));
            Observer.Observe('item shown', Shown);
        end;
        if Typed > 1 then begin
            ObserveStep('qty', TryQtyLinkAgcrCard(Host));
            Shown := '';
            ObserveStep('last read', TryShownLinkAgcrCard(Host, Shown));
            Observer.Observe('last shown', Shown);
        end;
        ObserveStep('close', TryCloseLinkAgcrCard(Host));
    end;

    [TryFunction]
    local procedure TryNewLinkNoAgcrCard(var Host: TestPage "NPX R4 D LinkNoAgcrCard")
    begin
        Host.Lines.New();
    end;

    [TryFunction]
    local procedure TryItemLinkNoAgcrCard(var Host: TestPage "NPX R4 D LinkNoAgcrCard")
    begin
        Host.Lines.ItemF.SetValue('NEW');
    end;

    [TryFunction]
    local procedure TryQtyLinkNoAgcrCard(var Host: TestPage "NPX R4 D LinkNoAgcrCard")
    begin
        Host.Lines.QtyF.SetValue(7);
    end;

    [TryFunction]
    local procedure TryShownLinkNoAgcrCard(var Host: TestPage "NPX R4 D LinkNoAgcrCard"; var Shown: Text)
    begin
        Shown := 'line=' + Host.Lines.LineNoF.Value() + ' item=' + Host.Lines.ItemF.Value() + ' qty=' + Host.Lines.QtyF.Value();
    end;

    [TryFunction]
    local procedure TryCloseLinkNoAgcrCard(var Host: TestPage "NPX R4 D LinkNoAgcrCard")
    begin
        Host.Close();
    end;

    local procedure RunLinkNoAgcrCard(Stand: Integer; OtherRow: Integer; Typed: Integer; Arm: Boolean; NewHost: Boolean)
    var
        Host: TestPage "NPX R4 D LinkNoAgcrCard";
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
        ObserveStep('new', TryNewLinkNoAgcrCard(Host));
        if Typed > 0 then begin
            ObserveStep('item', TryItemLinkNoAgcrCard(Host));
            ObserveStep('item read', TryShownLinkNoAgcrCard(Host, Shown));
            Observer.Observe('item shown', Shown);
        end;
        if Typed > 1 then begin
            ObserveStep('qty', TryQtyLinkNoAgcrCard(Host));
            Shown := '';
            ObserveStep('last read', TryShownLinkNoAgcrCard(Host, Shown));
            Observer.Observe('last shown', Shown);
        end;
        ObserveStep('close', TryCloseLinkNoAgcrCard(Host));
    end;

    [TryFunction]
    local procedure TryNewFaOwnCard(var Host: TestPage "NPX R4 D FaOwnCard")
    begin
        Host.Lines.New();
    end;

    [TryFunction]
    local procedure TryItemFaOwnCard(var Host: TestPage "NPX R4 D FaOwnCard")
    begin
        Host.Lines.ItemF.SetValue('NEW');
    end;

    [TryFunction]
    local procedure TryQtyFaOwnCard(var Host: TestPage "NPX R4 D FaOwnCard")
    begin
        Host.Lines.QtyF.SetValue(7);
    end;

    [TryFunction]
    local procedure TryShownFaOwnCard(var Host: TestPage "NPX R4 D FaOwnCard"; var Shown: Text)
    begin
        Shown := 'line=' + Host.Lines.LineNoF.Value() + ' item=' + Host.Lines.ItemF.Value() + ' qty=' + Host.Lines.QtyF.Value();
    end;

    [TryFunction]
    local procedure TryCloseFaOwnCard(var Host: TestPage "NPX R4 D FaOwnCard")
    begin
        Host.Close();
    end;

    local procedure RunFaOwnCard(Stand: Integer; OtherRow: Integer; Typed: Integer; Arm: Boolean; NewHost: Boolean)
    var
        Host: TestPage "NPX R4 D FaOwnCard";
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
        ObserveStep('new', TryNewFaOwnCard(Host));
        if Typed > 0 then begin
            ObserveStep('item', TryItemFaOwnCard(Host));
            ObserveStep('item read', TryShownFaOwnCard(Host, Shown));
            Observer.Observe('item shown', Shown);
        end;
        if Typed > 1 then begin
            ObserveStep('qty', TryQtyFaOwnCard(Host));
            Shown := '';
            ObserveStep('last read', TryShownFaOwnCard(Host, Shown));
            Observer.Observe('last shown', Shown);
        end;
        ObserveStep('close', TryCloseFaOwnCard(Host));
    end;

    [TryFunction]
    local procedure TryNewFnOwnCard(var Host: TestPage "NPX R4 D FnOwnCard")
    begin
        Host.Lines.New();
    end;

    [TryFunction]
    local procedure TryItemFnOwnCard(var Host: TestPage "NPX R4 D FnOwnCard")
    begin
        Host.Lines.ItemF.SetValue('NEW');
    end;

    [TryFunction]
    local procedure TryQtyFnOwnCard(var Host: TestPage "NPX R4 D FnOwnCard")
    begin
        Host.Lines.QtyF.SetValue(7);
    end;

    [TryFunction]
    local procedure TryShownFnOwnCard(var Host: TestPage "NPX R4 D FnOwnCard"; var Shown: Text)
    begin
        Shown := 'line=' + Host.Lines.LineNoF.Value() + ' item=' + Host.Lines.ItemF.Value() + ' qty=' + Host.Lines.QtyF.Value();
    end;

    [TryFunction]
    local procedure TryCloseFnOwnCard(var Host: TestPage "NPX R4 D FnOwnCard")
    begin
        Host.Close();
    end;

    local procedure RunFnOwnCard(Stand: Integer; OtherRow: Integer; Typed: Integer; Arm: Boolean; NewHost: Boolean)
    var
        Host: TestPage "NPX R4 D FnOwnCard";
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
        ObserveStep('new', TryNewFnOwnCard(Host));
        if Typed > 0 then begin
            ObserveStep('item', TryItemFnOwnCard(Host));
            ObserveStep('item read', TryShownFnOwnCard(Host, Shown));
            Observer.Observe('item shown', Shown);
        end;
        if Typed > 1 then begin
            ObserveStep('qty', TryQtyFnOwnCard(Host));
            Shown := '';
            ObserveStep('last read', TryShownFnOwnCard(Host, Shown));
            Observer.Observe('last shown', Shown);
        end;
        ObserveStep('close', TryCloseFnOwnCard(Host));
    end;

    [TryFunction]
    local procedure TryNewFaOthCard(var Host: TestPage "NPX R4 D FaOthCard")
    begin
        Host.Lines.New();
    end;

    [TryFunction]
    local procedure TryItemFaOthCard(var Host: TestPage "NPX R4 D FaOthCard")
    begin
        Host.Lines.ItemF.SetValue('NEW');
    end;

    [TryFunction]
    local procedure TryQtyFaOthCard(var Host: TestPage "NPX R4 D FaOthCard")
    begin
        Host.Lines.QtyF.SetValue(7);
    end;

    [TryFunction]
    local procedure TryShownFaOthCard(var Host: TestPage "NPX R4 D FaOthCard"; var Shown: Text)
    begin
        Shown := 'line=' + Host.Lines.LineNoF.Value() + ' item=' + Host.Lines.ItemF.Value() + ' qty=' + Host.Lines.QtyF.Value();
    end;

    [TryFunction]
    local procedure TryCloseFaOthCard(var Host: TestPage "NPX R4 D FaOthCard")
    begin
        Host.Close();
    end;

    local procedure RunFaOthCard(Stand: Integer; OtherRow: Integer; Typed: Integer; Arm: Boolean; NewHost: Boolean)
    var
        Host: TestPage "NPX R4 D FaOthCard";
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
        ObserveStep('new', TryNewFaOthCard(Host));
        if Typed > 0 then begin
            ObserveStep('item', TryItemFaOthCard(Host));
            ObserveStep('item read', TryShownFaOthCard(Host, Shown));
            Observer.Observe('item shown', Shown);
        end;
        if Typed > 1 then begin
            ObserveStep('qty', TryQtyFaOthCard(Host));
            Shown := '';
            ObserveStep('last read', TryShownFaOthCard(Host, Shown));
            Observer.Observe('last shown', Shown);
        end;
        ObserveStep('close', TryCloseFaOthCard(Host));
    end;

    [TryFunction]
    local procedure TryNewFnOthCard(var Host: TestPage "NPX R4 D FnOthCard")
    begin
        Host.Lines.New();
    end;

    [TryFunction]
    local procedure TryItemFnOthCard(var Host: TestPage "NPX R4 D FnOthCard")
    begin
        Host.Lines.ItemF.SetValue('NEW');
    end;

    [TryFunction]
    local procedure TryQtyFnOthCard(var Host: TestPage "NPX R4 D FnOthCard")
    begin
        Host.Lines.QtyF.SetValue(7);
    end;

    [TryFunction]
    local procedure TryShownFnOthCard(var Host: TestPage "NPX R4 D FnOthCard"; var Shown: Text)
    begin
        Shown := 'line=' + Host.Lines.LineNoF.Value() + ' item=' + Host.Lines.ItemF.Value() + ' qty=' + Host.Lines.QtyF.Value();
    end;

    [TryFunction]
    local procedure TryCloseFnOthCard(var Host: TestPage "NPX R4 D FnOthCard")
    begin
        Host.Close();
    end;

    local procedure RunFnOthCard(Stand: Integer; OtherRow: Integer; Typed: Integer; Arm: Boolean; NewHost: Boolean)
    var
        Host: TestPage "NPX R4 D FnOthCard";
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
        ObserveStep('new', TryNewFnOthCard(Host));
        if Typed > 0 then begin
            ObserveStep('item', TryItemFnOthCard(Host));
            ObserveStep('item read', TryShownFnOthCard(Host, Shown));
            Observer.Observe('item shown', Shown);
        end;
        if Typed > 1 then begin
            ObserveStep('qty', TryQtyFnOthCard(Host));
            Shown := '';
            ObserveStep('last read', TryShownFnOthCard(Host, Shown));
            Observer.Observe('last shown', Shown);
        end;
        ObserveStep('close', TryCloseFnOthCard(Host));
    end;

    [TryFunction]
    local procedure TryNewFnFirstCard(var Host: TestPage "NPX R4 D FnFirstCard")
    begin
        Host.Lines.New();
    end;

    [TryFunction]
    local procedure TryItemFnFirstCard(var Host: TestPage "NPX R4 D FnFirstCard")
    begin
        Host.Lines.ItemF.SetValue('NEW');
    end;

    [TryFunction]
    local procedure TryQtyFnFirstCard(var Host: TestPage "NPX R4 D FnFirstCard")
    begin
        Host.Lines.QtyF.SetValue(7);
    end;

    [TryFunction]
    local procedure TryShownFnFirstCard(var Host: TestPage "NPX R4 D FnFirstCard"; var Shown: Text)
    begin
        Shown := 'line=' + Host.Lines.LineNoF.Value() + ' item=' + Host.Lines.ItemF.Value() + ' qty=' + Host.Lines.QtyF.Value();
    end;

    [TryFunction]
    local procedure TryCloseFnFirstCard(var Host: TestPage "NPX R4 D FnFirstCard")
    begin
        Host.Close();
    end;

    local procedure RunFnFirstCard(Stand: Integer; OtherRow: Integer; Typed: Integer; Arm: Boolean; NewHost: Boolean)
    var
        Host: TestPage "NPX R4 D FnFirstCard";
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
        ObserveStep('new', TryNewFnFirstCard(Host));
        if Typed > 0 then begin
            ObserveStep('item', TryItemFnFirstCard(Host));
            ObserveStep('item read', TryShownFnFirstCard(Host, Shown));
            Observer.Observe('item shown', Shown);
        end;
        if Typed > 1 then begin
            ObserveStep('qty', TryQtyFnFirstCard(Host));
            Shown := '';
            ObserveStep('last read', TryShownFnFirstCard(Host, Shown));
            Observer.Observe('last shown', Shown);
        end;
        ObserveStep('close', TryCloseFnFirstCard(Host));
    end;

    [TryFunction]
    local procedure TryNewBoxCard(var Host: TestPage "NPX R4 D BoxCard")
    begin
        Host.Lines.New();
    end;

    [TryFunction]
    local procedure TryItemBoxCard(var Host: TestPage "NPX R4 D BoxCard")
    begin
        Host.Lines.ItemF.SetValue('NEW');
    end;

    [TryFunction]
    local procedure TryQtyBoxCard(var Host: TestPage "NPX R4 D BoxCard")
    begin
        Host.Lines.QtyF.SetValue(7);
    end;

    [TryFunction]
    local procedure TryShownBoxCard(var Host: TestPage "NPX R4 D BoxCard"; var Shown: Text)
    begin
        Shown := 'line=' + Host.Lines.LineNoF.Value() + ' item=' + Host.Lines.ItemF.Value() + ' qty=' + Host.Lines.QtyF.Value();
    end;

    [TryFunction]
    local procedure TryCloseBoxCard(var Host: TestPage "NPX R4 D BoxCard")
    begin
        Host.Close();
    end;

    local procedure RunBoxCard(Stand: Integer; OtherRow: Integer; Typed: Integer; Arm: Boolean; NewHost: Boolean)
    var
        Host: TestPage "NPX R4 D BoxCard";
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
        ObserveStep('new', TryNewBoxCard(Host));
        if Typed > 0 then begin
            ObserveStep('item', TryItemBoxCard(Host));
            ObserveStep('item read', TryShownBoxCard(Host, Shown));
            Observer.Observe('item shown', Shown);
        end;
        if Typed > 1 then begin
            ObserveStep('qty', TryQtyBoxCard(Host));
            Shown := '';
            ObserveStep('last read', TryShownBoxCard(Host, Shown));
            Observer.Observe('last shown', Shown);
        end;
        ObserveStep('close', TryCloseBoxCard(Host));
    end;

    [TryFunction]
    local procedure TryNewLinkAgcrDocument(var Host: TestPage "NPX R4 D LinkAgcrDocument")
    begin
        Host.Lines.New();
    end;

    [TryFunction]
    local procedure TryItemLinkAgcrDocument(var Host: TestPage "NPX R4 D LinkAgcrDocument")
    begin
        Host.Lines.ItemF.SetValue('NEW');
    end;

    [TryFunction]
    local procedure TryQtyLinkAgcrDocument(var Host: TestPage "NPX R4 D LinkAgcrDocument")
    begin
        Host.Lines.QtyF.SetValue(7);
    end;

    [TryFunction]
    local procedure TryShownLinkAgcrDocument(var Host: TestPage "NPX R4 D LinkAgcrDocument"; var Shown: Text)
    begin
        Shown := 'line=' + Host.Lines.LineNoF.Value() + ' item=' + Host.Lines.ItemF.Value() + ' qty=' + Host.Lines.QtyF.Value();
    end;

    [TryFunction]
    local procedure TryCloseLinkAgcrDocument(var Host: TestPage "NPX R4 D LinkAgcrDocument")
    begin
        Host.Close();
    end;

    local procedure RunLinkAgcrDocument(Stand: Integer; OtherRow: Integer; Typed: Integer; Arm: Boolean; NewHost: Boolean)
    var
        Host: TestPage "NPX R4 D LinkAgcrDocument";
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
        ObserveStep('new', TryNewLinkAgcrDocument(Host));
        if Typed > 0 then begin
            ObserveStep('item', TryItemLinkAgcrDocument(Host));
            ObserveStep('item read', TryShownLinkAgcrDocument(Host, Shown));
            Observer.Observe('item shown', Shown);
        end;
        if Typed > 1 then begin
            ObserveStep('qty', TryQtyLinkAgcrDocument(Host));
            Shown := '';
            ObserveStep('last read', TryShownLinkAgcrDocument(Host, Shown));
            Observer.Observe('last shown', Shown);
        end;
        ObserveStep('close', TryCloseLinkAgcrDocument(Host));
    end;

    [TryFunction]
    local procedure TryNewLinkNoAgcrDocument(var Host: TestPage "NPX R4 D LinkNoAgcrDocument")
    begin
        Host.Lines.New();
    end;

    [TryFunction]
    local procedure TryItemLinkNoAgcrDocument(var Host: TestPage "NPX R4 D LinkNoAgcrDocument")
    begin
        Host.Lines.ItemF.SetValue('NEW');
    end;

    [TryFunction]
    local procedure TryQtyLinkNoAgcrDocument(var Host: TestPage "NPX R4 D LinkNoAgcrDocument")
    begin
        Host.Lines.QtyF.SetValue(7);
    end;

    [TryFunction]
    local procedure TryShownLinkNoAgcrDocument(var Host: TestPage "NPX R4 D LinkNoAgcrDocument"; var Shown: Text)
    begin
        Shown := 'line=' + Host.Lines.LineNoF.Value() + ' item=' + Host.Lines.ItemF.Value() + ' qty=' + Host.Lines.QtyF.Value();
    end;

    [TryFunction]
    local procedure TryCloseLinkNoAgcrDocument(var Host: TestPage "NPX R4 D LinkNoAgcrDocument")
    begin
        Host.Close();
    end;

    local procedure RunLinkNoAgcrDocument(Stand: Integer; OtherRow: Integer; Typed: Integer; Arm: Boolean; NewHost: Boolean)
    var
        Host: TestPage "NPX R4 D LinkNoAgcrDocument";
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
        ObserveStep('new', TryNewLinkNoAgcrDocument(Host));
        if Typed > 0 then begin
            ObserveStep('item', TryItemLinkNoAgcrDocument(Host));
            ObserveStep('item read', TryShownLinkNoAgcrDocument(Host, Shown));
            Observer.Observe('item shown', Shown);
        end;
        if Typed > 1 then begin
            ObserveStep('qty', TryQtyLinkNoAgcrDocument(Host));
            Shown := '';
            ObserveStep('last read', TryShownLinkNoAgcrDocument(Host, Shown));
            Observer.Observe('last shown', Shown);
        end;
        ObserveStep('close', TryCloseLinkNoAgcrDocument(Host));
    end;

    [TryFunction]
    local procedure TryNewFaOwnDocument(var Host: TestPage "NPX R4 D FaOwnDocument")
    begin
        Host.Lines.New();
    end;

    [TryFunction]
    local procedure TryItemFaOwnDocument(var Host: TestPage "NPX R4 D FaOwnDocument")
    begin
        Host.Lines.ItemF.SetValue('NEW');
    end;

    [TryFunction]
    local procedure TryQtyFaOwnDocument(var Host: TestPage "NPX R4 D FaOwnDocument")
    begin
        Host.Lines.QtyF.SetValue(7);
    end;

    [TryFunction]
    local procedure TryShownFaOwnDocument(var Host: TestPage "NPX R4 D FaOwnDocument"; var Shown: Text)
    begin
        Shown := 'line=' + Host.Lines.LineNoF.Value() + ' item=' + Host.Lines.ItemF.Value() + ' qty=' + Host.Lines.QtyF.Value();
    end;

    [TryFunction]
    local procedure TryCloseFaOwnDocument(var Host: TestPage "NPX R4 D FaOwnDocument")
    begin
        Host.Close();
    end;

    local procedure RunFaOwnDocument(Stand: Integer; OtherRow: Integer; Typed: Integer; Arm: Boolean; NewHost: Boolean)
    var
        Host: TestPage "NPX R4 D FaOwnDocument";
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
        ObserveStep('new', TryNewFaOwnDocument(Host));
        if Typed > 0 then begin
            ObserveStep('item', TryItemFaOwnDocument(Host));
            ObserveStep('item read', TryShownFaOwnDocument(Host, Shown));
            Observer.Observe('item shown', Shown);
        end;
        if Typed > 1 then begin
            ObserveStep('qty', TryQtyFaOwnDocument(Host));
            Shown := '';
            ObserveStep('last read', TryShownFaOwnDocument(Host, Shown));
            Observer.Observe('last shown', Shown);
        end;
        ObserveStep('close', TryCloseFaOwnDocument(Host));
    end;

    [TryFunction]
    local procedure TryNewFnOwnDocument(var Host: TestPage "NPX R4 D FnOwnDocument")
    begin
        Host.Lines.New();
    end;

    [TryFunction]
    local procedure TryItemFnOwnDocument(var Host: TestPage "NPX R4 D FnOwnDocument")
    begin
        Host.Lines.ItemF.SetValue('NEW');
    end;

    [TryFunction]
    local procedure TryQtyFnOwnDocument(var Host: TestPage "NPX R4 D FnOwnDocument")
    begin
        Host.Lines.QtyF.SetValue(7);
    end;

    [TryFunction]
    local procedure TryShownFnOwnDocument(var Host: TestPage "NPX R4 D FnOwnDocument"; var Shown: Text)
    begin
        Shown := 'line=' + Host.Lines.LineNoF.Value() + ' item=' + Host.Lines.ItemF.Value() + ' qty=' + Host.Lines.QtyF.Value();
    end;

    [TryFunction]
    local procedure TryCloseFnOwnDocument(var Host: TestPage "NPX R4 D FnOwnDocument")
    begin
        Host.Close();
    end;

    local procedure RunFnOwnDocument(Stand: Integer; OtherRow: Integer; Typed: Integer; Arm: Boolean; NewHost: Boolean)
    var
        Host: TestPage "NPX R4 D FnOwnDocument";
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
        ObserveStep('new', TryNewFnOwnDocument(Host));
        if Typed > 0 then begin
            ObserveStep('item', TryItemFnOwnDocument(Host));
            ObserveStep('item read', TryShownFnOwnDocument(Host, Shown));
            Observer.Observe('item shown', Shown);
        end;
        if Typed > 1 then begin
            ObserveStep('qty', TryQtyFnOwnDocument(Host));
            Shown := '';
            ObserveStep('last read', TryShownFnOwnDocument(Host, Shown));
            Observer.Observe('last shown', Shown);
        end;
        ObserveStep('close', TryCloseFnOwnDocument(Host));
    end;

    [TryFunction]
    local procedure TryNewFaOthDocument(var Host: TestPage "NPX R4 D FaOthDocument")
    begin
        Host.Lines.New();
    end;

    [TryFunction]
    local procedure TryItemFaOthDocument(var Host: TestPage "NPX R4 D FaOthDocument")
    begin
        Host.Lines.ItemF.SetValue('NEW');
    end;

    [TryFunction]
    local procedure TryQtyFaOthDocument(var Host: TestPage "NPX R4 D FaOthDocument")
    begin
        Host.Lines.QtyF.SetValue(7);
    end;

    [TryFunction]
    local procedure TryShownFaOthDocument(var Host: TestPage "NPX R4 D FaOthDocument"; var Shown: Text)
    begin
        Shown := 'line=' + Host.Lines.LineNoF.Value() + ' item=' + Host.Lines.ItemF.Value() + ' qty=' + Host.Lines.QtyF.Value();
    end;

    [TryFunction]
    local procedure TryCloseFaOthDocument(var Host: TestPage "NPX R4 D FaOthDocument")
    begin
        Host.Close();
    end;

    local procedure RunFaOthDocument(Stand: Integer; OtherRow: Integer; Typed: Integer; Arm: Boolean; NewHost: Boolean)
    var
        Host: TestPage "NPX R4 D FaOthDocument";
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
        ObserveStep('new', TryNewFaOthDocument(Host));
        if Typed > 0 then begin
            ObserveStep('item', TryItemFaOthDocument(Host));
            ObserveStep('item read', TryShownFaOthDocument(Host, Shown));
            Observer.Observe('item shown', Shown);
        end;
        if Typed > 1 then begin
            ObserveStep('qty', TryQtyFaOthDocument(Host));
            Shown := '';
            ObserveStep('last read', TryShownFaOthDocument(Host, Shown));
            Observer.Observe('last shown', Shown);
        end;
        ObserveStep('close', TryCloseFaOthDocument(Host));
    end;

    [TryFunction]
    local procedure TryNewFnOthDocument(var Host: TestPage "NPX R4 D FnOthDocument")
    begin
        Host.Lines.New();
    end;

    [TryFunction]
    local procedure TryItemFnOthDocument(var Host: TestPage "NPX R4 D FnOthDocument")
    begin
        Host.Lines.ItemF.SetValue('NEW');
    end;

    [TryFunction]
    local procedure TryQtyFnOthDocument(var Host: TestPage "NPX R4 D FnOthDocument")
    begin
        Host.Lines.QtyF.SetValue(7);
    end;

    [TryFunction]
    local procedure TryShownFnOthDocument(var Host: TestPage "NPX R4 D FnOthDocument"; var Shown: Text)
    begin
        Shown := 'line=' + Host.Lines.LineNoF.Value() + ' item=' + Host.Lines.ItemF.Value() + ' qty=' + Host.Lines.QtyF.Value();
    end;

    [TryFunction]
    local procedure TryCloseFnOthDocument(var Host: TestPage "NPX R4 D FnOthDocument")
    begin
        Host.Close();
    end;

    local procedure RunFnOthDocument(Stand: Integer; OtherRow: Integer; Typed: Integer; Arm: Boolean; NewHost: Boolean)
    var
        Host: TestPage "NPX R4 D FnOthDocument";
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
        ObserveStep('new', TryNewFnOthDocument(Host));
        if Typed > 0 then begin
            ObserveStep('item', TryItemFnOthDocument(Host));
            ObserveStep('item read', TryShownFnOthDocument(Host, Shown));
            Observer.Observe('item shown', Shown);
        end;
        if Typed > 1 then begin
            ObserveStep('qty', TryQtyFnOthDocument(Host));
            Shown := '';
            ObserveStep('last read', TryShownFnOthDocument(Host, Shown));
            Observer.Observe('last shown', Shown);
        end;
        ObserveStep('close', TryCloseFnOthDocument(Host));
    end;

    [TryFunction]
    local procedure TryNewFnFirstDocument(var Host: TestPage "NPX R4 D FnFirstDocument")
    begin
        Host.Lines.New();
    end;

    [TryFunction]
    local procedure TryItemFnFirstDocument(var Host: TestPage "NPX R4 D FnFirstDocument")
    begin
        Host.Lines.ItemF.SetValue('NEW');
    end;

    [TryFunction]
    local procedure TryQtyFnFirstDocument(var Host: TestPage "NPX R4 D FnFirstDocument")
    begin
        Host.Lines.QtyF.SetValue(7);
    end;

    [TryFunction]
    local procedure TryShownFnFirstDocument(var Host: TestPage "NPX R4 D FnFirstDocument"; var Shown: Text)
    begin
        Shown := 'line=' + Host.Lines.LineNoF.Value() + ' item=' + Host.Lines.ItemF.Value() + ' qty=' + Host.Lines.QtyF.Value();
    end;

    [TryFunction]
    local procedure TryCloseFnFirstDocument(var Host: TestPage "NPX R4 D FnFirstDocument")
    begin
        Host.Close();
    end;

    local procedure RunFnFirstDocument(Stand: Integer; OtherRow: Integer; Typed: Integer; Arm: Boolean; NewHost: Boolean)
    var
        Host: TestPage "NPX R4 D FnFirstDocument";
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
        ObserveStep('new', TryNewFnFirstDocument(Host));
        if Typed > 0 then begin
            ObserveStep('item', TryItemFnFirstDocument(Host));
            ObserveStep('item read', TryShownFnFirstDocument(Host, Shown));
            Observer.Observe('item shown', Shown);
        end;
        if Typed > 1 then begin
            ObserveStep('qty', TryQtyFnFirstDocument(Host));
            Shown := '';
            ObserveStep('last read', TryShownFnFirstDocument(Host, Shown));
            Observer.Observe('last shown', Shown);
        end;
        ObserveStep('close', TryCloseFnFirstDocument(Host));
    end;

    [TryFunction]
    local procedure TryNewBoxDocument(var Host: TestPage "NPX R4 D BoxDocument")
    begin
        Host.Lines.New();
    end;

    [TryFunction]
    local procedure TryItemBoxDocument(var Host: TestPage "NPX R4 D BoxDocument")
    begin
        Host.Lines.ItemF.SetValue('NEW');
    end;

    [TryFunction]
    local procedure TryQtyBoxDocument(var Host: TestPage "NPX R4 D BoxDocument")
    begin
        Host.Lines.QtyF.SetValue(7);
    end;

    [TryFunction]
    local procedure TryShownBoxDocument(var Host: TestPage "NPX R4 D BoxDocument"; var Shown: Text)
    begin
        Shown := 'line=' + Host.Lines.LineNoF.Value() + ' item=' + Host.Lines.ItemF.Value() + ' qty=' + Host.Lines.QtyF.Value();
    end;

    [TryFunction]
    local procedure TryCloseBoxDocument(var Host: TestPage "NPX R4 D BoxDocument")
    begin
        Host.Close();
    end;

    local procedure RunBoxDocument(Stand: Integer; OtherRow: Integer; Typed: Integer; Arm: Boolean; NewHost: Boolean)
    var
        Host: TestPage "NPX R4 D BoxDocument";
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
        ObserveStep('new', TryNewBoxDocument(Host));
        if Typed > 0 then begin
            ObserveStep('item', TryItemBoxDocument(Host));
            ObserveStep('item read', TryShownBoxDocument(Host, Shown));
            Observer.Observe('item shown', Shown);
        end;
        if Typed > 1 then begin
            ObserveStep('qty', TryQtyBoxDocument(Host));
            Shown := '';
            ObserveStep('last read', TryShownBoxDocument(Host, Shown));
            Observer.Observe('last shown', Shown);
        end;
        ObserveStep('close', TryCloseBoxDocument(Host));
    end;

    [Test]
    procedure D_LinkAgcr_Card_Same()
    begin
        Initialize(1, true, 'ITEM DENY');
        RunLinkAgcrCard(1, 1, 2, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'L.AGCR(0  q=0 x=0)');
        Observer.Expect('new stored', 'rows H1/10000:R1:1 H1:t=1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW x=) L.INSR(20000 NEW q=0) L.V.end(20000 NEW) L.AGR(10000 R1 q=1 x=0) L.AGR(10000 R1 q=1 x=10000) L.AGCR(10000 R1 q=1 x=20000)');
        Observer.Expect('item stored', 'rows H1/10000:R1:1 H1:t=1');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'rows H1/10000:R1:1 H1:t=1');
        Observer.Expect('item shown', 'line=10000 item=R1 qty=1');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', 'L.Q(10000 R1 q=7)');
        Observer.Expect('qty stored', 'rows H1/10000:R1:1 H1:t=1');
        Observer.Expect('last read ok', 'true');
        Observer.Expect('last read log', '');
        Observer.Expect('last read stored', 'rows H1/10000:R1:1 H1:t=1');
        Observer.Expect('last shown', 'line=10000 item=R1 qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.MODR(10000 R1 q=7) T.MOD(10000 R1 q=7)');
        Observer.Expect('close stored', 'rows H1/10000:R1:7 H1:t=1');
        Observer.Verify();
    end;

    [Test]
    procedure D_LinkAgcr_Card_Chg()
    begin
        Initialize(1, true, 'ITEM HOST DENY');
        RunLinkAgcrCard(1, 1, 2, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'L.AGCR(0  q=0 x=0)');
        Observer.Expect('new stored', 'rows H1/10000:R1:1 H1:t=1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW x=) L.INSR(20000 NEW q=0) L.V.end(20000 NEW) L.AGR(10000 R1 q=1 x=0) L.AGR(10000 R1 q=1 x=10000) L.AGCR(10000 R1 q=1 x=20000) H.AGR(t=2 x.t=1) H.AGCR(t=2 x.t=1)');
        Observer.Expect('item stored', 'rows H1/10000:R1:1 H1:t=2');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'rows H1/10000:R1:1 H1:t=2');
        Observer.Expect('item shown', 'line=10000 item=R1 qty=1');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', 'L.Q(10000 R1 q=7)');
        Observer.Expect('qty stored', 'rows H1/10000:R1:1 H1:t=2');
        Observer.Expect('last read ok', 'true');
        Observer.Expect('last read log', '');
        Observer.Expect('last read stored', 'rows H1/10000:R1:1 H1:t=2');
        Observer.Expect('last shown', 'line=10000 item=R1 qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.MODR(10000 R1 q=7) T.MOD(10000 R1 q=7)');
        Observer.Expect('close stored', 'rows H1/10000:R1:7 H1:t=2');
        Observer.Verify();
    end;

    [Test]
    procedure D_LinkNoAgcr_Card_Same()
    begin
        Initialize(1, true, 'ITEM DENY');
        RunLinkNoAgcrCard(1, 1, 2, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'L.AGCR(0  q=0 x=0)');
        Observer.Expect('new stored', 'rows H1/10000:R1:1 H1:t=1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW x=) L.INSR(20000 NEW q=0) L.V.end(20000 NEW) L.AGR(10000 R1 q=1 x=0) L.AGR(10000 R1 q=1 x=10000) L.AGCR(10000 R1 q=1 x=20000)');
        Observer.Expect('item stored', 'rows H1/10000:R1:1 H1:t=1');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'rows H1/10000:R1:1 H1:t=1');
        Observer.Expect('item shown', 'line=10000 item=R1 qty=1');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', 'L.Q(10000 R1 q=7)');
        Observer.Expect('qty stored', 'rows H1/10000:R1:1 H1:t=1');
        Observer.Expect('last read ok', 'true');
        Observer.Expect('last read log', '');
        Observer.Expect('last read stored', 'rows H1/10000:R1:1 H1:t=1');
        Observer.Expect('last shown', 'line=10000 item=R1 qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.MODR(10000 R1 q=7) T.MOD(10000 R1 q=7)');
        Observer.Expect('close stored', 'rows H1/10000:R1:7 H1:t=1');
        Observer.Verify();
    end;

    [Test]
    procedure D_LinkNoAgcr_Card_Chg()
    begin
        Initialize(1, true, 'ITEM HOST DENY');
        RunLinkNoAgcrCard(1, 1, 2, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'L.AGCR(0  q=0 x=0)');
        Observer.Expect('new stored', 'rows H1/10000:R1:1 H1:t=1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW x=) L.INSR(20000 NEW q=0) L.V.end(20000 NEW) L.AGR(10000 R1 q=1 x=0) L.AGR(10000 R1 q=1 x=10000) L.AGCR(10000 R1 q=1 x=20000) H.AGR(t=2 x.t=1) H.AGCR(t=2 x.t=1)');
        Observer.Expect('item stored', 'rows H1/10000:R1:1 H1:t=2');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'rows H1/10000:R1:1 H1:t=2');
        Observer.Expect('item shown', 'line=10000 item=R1 qty=1');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', 'L.Q(10000 R1 q=7)');
        Observer.Expect('qty stored', 'rows H1/10000:R1:1 H1:t=2');
        Observer.Expect('last read ok', 'true');
        Observer.Expect('last read log', '');
        Observer.Expect('last read stored', 'rows H1/10000:R1:1 H1:t=2');
        Observer.Expect('last shown', 'line=10000 item=R1 qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.MODR(10000 R1 q=7) T.MOD(10000 R1 q=7)');
        Observer.Expect('close stored', 'rows H1/10000:R1:7 H1:t=2');
        Observer.Verify();
    end;

    [Test]
    procedure D_FaOwn_Card_Same()
    begin
        Initialize(1, true, 'ITEM DENY');
        AddLine('H0');
        RunFaOwnCard(1, 2, 2, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'L.AGCR(0  q=0 x=0)');
        Observer.Expect('new stored', 'rows H0/5000:Z:5 H1/10000:R1:1 H1:t=1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW x=) L.INSR(20000 NEW q=0) L.V.end(20000 NEW) L.AGR(10000 R1 q=1 x=0) L.AGR(10000 R1 q=1 x=10000) L.AGCR(10000 R1 q=1 x=20000)');
        Observer.Expect('item stored', 'rows H0/5000:Z:5 H1/10000:R1:1 H1:t=1');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'rows H0/5000:Z:5 H1/10000:R1:1 H1:t=1');
        Observer.Expect('item shown', 'line=10000 item=R1 qty=1');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', 'L.Q(10000 R1 q=7)');
        Observer.Expect('qty stored', 'rows H0/5000:Z:5 H1/10000:R1:1 H1:t=1');
        Observer.Expect('last read ok', 'true');
        Observer.Expect('last read log', '');
        Observer.Expect('last read stored', 'rows H0/5000:Z:5 H1/10000:R1:1 H1:t=1');
        Observer.Expect('last shown', 'line=10000 item=R1 qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.MODR(10000 R1 q=7) T.MOD(10000 R1 q=7)');
        Observer.Expect('close stored', 'rows H0/5000:Z:5 H1/10000:R1:7 H1:t=1');
        Observer.Verify();
    end;

    [Test]
    procedure D_FaOwn_Card_Chg()
    begin
        Initialize(1, true, 'ITEM HOST DENY');
        AddLine('H0');
        RunFaOwnCard(1, 2, 2, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'L.AGCR(0  q=0 x=0)');
        Observer.Expect('new stored', 'rows H0/5000:Z:5 H1/10000:R1:1 H1:t=1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW x=) L.INSR(20000 NEW q=0) L.V.end(20000 NEW) L.AGR(10000 R1 q=1 x=0) L.AGR(10000 R1 q=1 x=10000) L.AGCR(10000 R1 q=1 x=20000) H.AGR(t=2 x.t=1) H.AGCR(t=2 x.t=1)');
        Observer.Expect('item stored', 'rows H0/5000:Z:5 H1/10000:R1:1 H1:t=2');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'rows H0/5000:Z:5 H1/10000:R1:1 H1:t=2');
        Observer.Expect('item shown', 'line=10000 item=R1 qty=1');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', 'L.Q(10000 R1 q=7)');
        Observer.Expect('qty stored', 'rows H0/5000:Z:5 H1/10000:R1:1 H1:t=2');
        Observer.Expect('last read ok', 'true');
        Observer.Expect('last read log', '');
        Observer.Expect('last read stored', 'rows H0/5000:Z:5 H1/10000:R1:1 H1:t=2');
        Observer.Expect('last shown', 'line=10000 item=R1 qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.MODR(10000 R1 q=7) T.MOD(10000 R1 q=7)');
        Observer.Expect('close stored', 'rows H0/5000:Z:5 H1/10000:R1:7 H1:t=2');
        Observer.Verify();
    end;

    [Test]
    procedure D_FnOwn_Card_Same()
    begin
        Initialize(1, true, 'ITEM DENY');
        AddLine('H0');
        RunFnOwnCard(1, 2, 2, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'L.AGCR(0  q=0 x=0)');
        Observer.Expect('new stored', 'rows H0/5000:Z:5 H1/10000:R1:1 H1:t=1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW x=) L.INSR(20000 NEW q=0) L.V.end(20000 NEW) L.AGR(10000 R1 q=1 x=0) L.AGR(10000 R1 q=1 x=10000) L.AGCR(10000 R1 q=1 x=20000)');
        Observer.Expect('item stored', 'rows H0/5000:Z:5 H1/10000:R1:1 H1:t=1');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'rows H0/5000:Z:5 H1/10000:R1:1 H1:t=1');
        Observer.Expect('item shown', 'line=10000 item=R1 qty=1');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', 'L.Q(10000 R1 q=7)');
        Observer.Expect('qty stored', 'rows H0/5000:Z:5 H1/10000:R1:1 H1:t=1');
        Observer.Expect('last read ok', 'true');
        Observer.Expect('last read log', '');
        Observer.Expect('last read stored', 'rows H0/5000:Z:5 H1/10000:R1:1 H1:t=1');
        Observer.Expect('last shown', 'line=10000 item=R1 qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.MODR(10000 R1 q=7) T.MOD(10000 R1 q=7) O.AGR(10000 R1 q=7 x=5000)');
        Observer.Expect('close stored', 'rows H0/5000:Z:5 H1/10000:R1:7 H1:t=1');
        Observer.Verify();
    end;

    [Test]
    procedure D_FnOwn_Card_Chg()
    begin
        Initialize(1, true, 'ITEM HOST DENY');
        AddLine('H0');
        RunFnOwnCard(1, 2, 2, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'L.AGCR(0  q=0 x=0)');
        Observer.Expect('new stored', 'rows H0/5000:Z:5 H1/10000:R1:1 H1:t=1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW x=) L.INSR(20000 NEW q=0) L.V.end(20000 NEW) L.AGR(10000 R1 q=1 x=0) L.AGR(10000 R1 q=1 x=10000) L.AGCR(10000 R1 q=1 x=20000) H.AGR(t=2 x.t=1) H.AGCR(t=2 x.t=1)');
        Observer.Expect('item stored', 'rows H0/5000:Z:5 H1/10000:R1:1 H1:t=2');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'rows H0/5000:Z:5 H1/10000:R1:1 H1:t=2');
        Observer.Expect('item shown', 'line=10000 item=R1 qty=1');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', 'L.Q(10000 R1 q=7)');
        Observer.Expect('qty stored', 'rows H0/5000:Z:5 H1/10000:R1:1 H1:t=2');
        Observer.Expect('last read ok', 'true');
        Observer.Expect('last read log', '');
        Observer.Expect('last read stored', 'rows H0/5000:Z:5 H1/10000:R1:1 H1:t=2');
        Observer.Expect('last shown', 'line=10000 item=R1 qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.MODR(10000 R1 q=7) T.MOD(10000 R1 q=7) O.AGR(10000 R1 q=7 x=5000)');
        Observer.Expect('close stored', 'rows H0/5000:Z:5 H1/10000:R1:7 H1:t=2');
        Observer.Verify();
    end;

    [Test]
    procedure D_FaOth_Card_Same()
    begin
        Initialize(1, true, 'ITEM DENY');
        AddLine('H2');
        RunFaOthCard(1, 2, 2, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'L.AGCR(0  q=0 x=0)');
        Observer.Expect('new stored', 'rows H1/10000:R1:1 H2/5000:Z:5 H1:t=1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW x=) L.INSR(20000 NEW q=0) L.V.end(20000 NEW) L.AGR(10000 R1 q=1 x=0) L.AGR(10000 R1 q=1 x=10000) L.AGCR(10000 R1 q=1 x=20000)');
        Observer.Expect('item stored', 'rows H1/10000:R1:1 H2/5000:Z:5 H1:t=1');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'rows H1/10000:R1:1 H2/5000:Z:5 H1:t=1');
        Observer.Expect('item shown', 'line=10000 item=R1 qty=1');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', 'L.Q(10000 R1 q=7)');
        Observer.Expect('qty stored', 'rows H1/10000:R1:1 H2/5000:Z:5 H1:t=1');
        Observer.Expect('last read ok', 'true');
        Observer.Expect('last read log', '');
        Observer.Expect('last read stored', 'rows H1/10000:R1:1 H2/5000:Z:5 H1:t=1');
        Observer.Expect('last shown', 'line=10000 item=R1 qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.MODR(10000 R1 q=7) T.MOD(10000 R1 q=7)');
        Observer.Expect('close stored', 'rows H1/10000:R1:7 H2/5000:Z:5 H1:t=1');
        Observer.Verify();
    end;

    [Test]
    procedure D_FaOth_Card_Chg()
    begin
        Initialize(1, true, 'ITEM HOST DENY');
        AddLine('H2');
        RunFaOthCard(1, 2, 2, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'L.AGCR(0  q=0 x=0)');
        Observer.Expect('new stored', 'rows H1/10000:R1:1 H2/5000:Z:5 H1:t=1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW x=) L.INSR(20000 NEW q=0) L.V.end(20000 NEW) L.AGR(10000 R1 q=1 x=0) L.AGR(10000 R1 q=1 x=10000) L.AGCR(10000 R1 q=1 x=20000) H.AGR(t=2 x.t=1) H.AGCR(t=2 x.t=1)');
        Observer.Expect('item stored', 'rows H1/10000:R1:1 H2/5000:Z:5 H1:t=2');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'rows H1/10000:R1:1 H2/5000:Z:5 H1:t=2');
        Observer.Expect('item shown', 'line=10000 item=R1 qty=1');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', 'L.Q(10000 R1 q=7)');
        Observer.Expect('qty stored', 'rows H1/10000:R1:1 H2/5000:Z:5 H1:t=2');
        Observer.Expect('last read ok', 'true');
        Observer.Expect('last read log', '');
        Observer.Expect('last read stored', 'rows H1/10000:R1:1 H2/5000:Z:5 H1:t=2');
        Observer.Expect('last shown', 'line=10000 item=R1 qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.MODR(10000 R1 q=7) T.MOD(10000 R1 q=7)');
        Observer.Expect('close stored', 'rows H1/10000:R1:7 H2/5000:Z:5 H1:t=2');
        Observer.Verify();
    end;

    [Test]
    procedure D_FnOth_Card_Same()
    begin
        Initialize(1, true, 'ITEM DENY');
        AddLine('H2');
        RunFnOthCard(1, 2, 2, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'L.AGCR(0  q=0 x=0)');
        Observer.Expect('new stored', 'rows H1/10000:R1:1 H2/5000:Z:5 H1:t=1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW x=) L.INSR(20000 NEW q=0) L.V.end(20000 NEW) L.AGR(10000 R1 q=1 x=0) L.AGR(10000 R1 q=1 x=10000) L.AGCR(10000 R1 q=1 x=20000)');
        Observer.Expect('item stored', 'rows H1/10000:R1:1 H2/5000:Z:5 H1:t=1');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'rows H1/10000:R1:1 H2/5000:Z:5 H1:t=1');
        Observer.Expect('item shown', 'line=10000 item=R1 qty=1');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', 'L.Q(10000 R1 q=7)');
        Observer.Expect('qty stored', 'rows H1/10000:R1:1 H2/5000:Z:5 H1:t=1');
        Observer.Expect('last read ok', 'true');
        Observer.Expect('last read log', '');
        Observer.Expect('last read stored', 'rows H1/10000:R1:1 H2/5000:Z:5 H1:t=1');
        Observer.Expect('last shown', 'line=10000 item=R1 qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.MODR(10000 R1 q=7) T.MOD(10000 R1 q=7) O.AGR(5000 Z q=5 x=10000)');
        Observer.Expect('close stored', 'rows H1/10000:R1:7 H2/5000:Z:5 H1:t=1');
        Observer.Verify();
    end;

    [Test]
    procedure D_FnOth_Card_Chg()
    begin
        Initialize(1, true, 'ITEM HOST DENY');
        AddLine('H2');
        RunFnOthCard(1, 2, 2, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'L.AGCR(0  q=0 x=0)');
        Observer.Expect('new stored', 'rows H1/10000:R1:1 H2/5000:Z:5 H1:t=1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW x=) L.INSR(20000 NEW q=0) L.V.end(20000 NEW) L.AGR(10000 R1 q=1 x=0) L.AGR(10000 R1 q=1 x=10000) L.AGCR(10000 R1 q=1 x=20000) H.AGR(t=2 x.t=1) H.AGCR(t=2 x.t=1)');
        Observer.Expect('item stored', 'rows H1/10000:R1:1 H2/5000:Z:5 H1:t=2');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'rows H1/10000:R1:1 H2/5000:Z:5 H1:t=2');
        Observer.Expect('item shown', 'line=10000 item=R1 qty=1');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', 'L.Q(10000 R1 q=7)');
        Observer.Expect('qty stored', 'rows H1/10000:R1:1 H2/5000:Z:5 H1:t=2');
        Observer.Expect('last read ok', 'true');
        Observer.Expect('last read log', '');
        Observer.Expect('last read stored', 'rows H1/10000:R1:1 H2/5000:Z:5 H1:t=2');
        Observer.Expect('last shown', 'line=10000 item=R1 qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.MODR(10000 R1 q=7) T.MOD(10000 R1 q=7) O.AGR(5000 Z q=5 x=10000)');
        Observer.Expect('close stored', 'rows H1/10000:R1:7 H2/5000:Z:5 H1:t=2');
        Observer.Verify();
    end;

    [Test]
    procedure D_FnFirst_Card_Same()
    begin
        Initialize(1, true, 'ITEM DENY');
        AddLine('H2');
        RunFnFirstCard(1, 1, 2, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'L.AGCR(0  q=0 x=0)');
        Observer.Expect('new stored', 'rows H1/10000:R1:1 H2/5000:Z:5 H1:t=1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW x=) L.INSR(20000 NEW q=0) L.V.end(20000 NEW) L.AGR(10000 R1 q=1 x=0) L.AGR(10000 R1 q=1 x=10000) L.AGCR(10000 R1 q=1 x=20000)');
        Observer.Expect('item stored', 'rows H1/10000:R1:1 H2/5000:Z:5 H1:t=1');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'rows H1/10000:R1:1 H2/5000:Z:5 H1:t=1');
        Observer.Expect('item shown', 'line=10000 item=R1 qty=1');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', 'L.Q(10000 R1 q=7)');
        Observer.Expect('qty stored', 'rows H1/10000:R1:1 H2/5000:Z:5 H1:t=1');
        Observer.Expect('last read ok', 'true');
        Observer.Expect('last read log', '');
        Observer.Expect('last read stored', 'rows H1/10000:R1:1 H2/5000:Z:5 H1:t=1');
        Observer.Expect('last shown', 'line=10000 item=R1 qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.MODR(10000 R1 q=7) T.MOD(10000 R1 q=7)');
        Observer.Expect('close stored', 'rows H1/10000:R1:7 H2/5000:Z:5 H1:t=1');
        Observer.Verify();
    end;

    [Test]
    procedure D_FnFirst_Card_Chg()
    begin
        Initialize(1, true, 'ITEM HOST DENY');
        AddLine('H2');
        RunFnFirstCard(1, 1, 2, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'L.AGCR(0  q=0 x=0)');
        Observer.Expect('new stored', 'rows H1/10000:R1:1 H2/5000:Z:5 H1:t=1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW x=) L.INSR(20000 NEW q=0) L.V.end(20000 NEW) L.AGR(10000 R1 q=1 x=0) L.AGR(10000 R1 q=1 x=10000) L.AGCR(10000 R1 q=1 x=20000) H.AGR(t=2 x.t=1) H.AGCR(t=2 x.t=1)');
        Observer.Expect('item stored', 'rows H1/10000:R1:1 H2/5000:Z:5 H1:t=2');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'rows H1/10000:R1:1 H2/5000:Z:5 H1:t=2');
        Observer.Expect('item shown', 'line=10000 item=R1 qty=1');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', 'L.Q(10000 R1 q=7)');
        Observer.Expect('qty stored', 'rows H1/10000:R1:1 H2/5000:Z:5 H1:t=2');
        Observer.Expect('last read ok', 'true');
        Observer.Expect('last read log', '');
        Observer.Expect('last read stored', 'rows H1/10000:R1:1 H2/5000:Z:5 H1:t=2');
        Observer.Expect('last shown', 'line=10000 item=R1 qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.MODR(10000 R1 q=7) T.MOD(10000 R1 q=7)');
        Observer.Expect('close stored', 'rows H1/10000:R1:7 H2/5000:Z:5 H1:t=2');
        Observer.Verify();
    end;

    [Test]
    procedure D_Box_Card_Same()
    begin
        Initialize(1, true, 'ITEM DENY');
        RunBoxCard(1, 1, 2, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'L.AGCR(0  q=0 x=0)');
        Observer.Expect('new stored', 'rows H1/10000:R1:1 H1:t=1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW x=) L.INSR(20000 NEW q=0) L.V.end(20000 NEW) L.AGR(10000 R1 q=1 x=0) L.AGR(10000 R1 q=1 x=10000) L.AGCR(10000 R1 q=1 x=20000)');
        Observer.Expect('item stored', 'rows H1/10000:R1:1 H1:t=1');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'rows H1/10000:R1:1 H1:t=1');
        Observer.Expect('item shown', 'line=10000 item=R1 qty=1');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', 'L.Q(10000 R1 q=7)');
        Observer.Expect('qty stored', 'rows H1/10000:R1:1 H1:t=1');
        Observer.Expect('last read ok', 'true');
        Observer.Expect('last read log', '');
        Observer.Expect('last read stored', 'rows H1/10000:R1:1 H1:t=1');
        Observer.Expect('last shown', 'line=10000 item=R1 qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.MODR(10000 R1 q=7) T.MOD(10000 R1 q=7)');
        Observer.Expect('close stored', 'rows H1/10000:R1:7 H1:t=1');
        Observer.Verify();
    end;

    [Test]
    procedure D_Box_Card_Chg()
    begin
        Initialize(1, true, 'ITEM HOST DENY');
        RunBoxCard(1, 1, 2, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'L.AGCR(0  q=0 x=0)');
        Observer.Expect('new stored', 'rows H1/10000:R1:1 H1:t=1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW x=) L.INSR(20000 NEW q=0) L.V.end(20000 NEW) L.AGR(10000 R1 q=1 x=0) L.AGR(10000 R1 q=1 x=10000) L.AGCR(10000 R1 q=1 x=20000) B.AGR(t=2 x.t=1) B.AGCR(t=2 x.t=0) H.AGR(t=2 x.t=1) H.AGCR(t=2 x.t=1)');
        Observer.Expect('item stored', 'rows H1/10000:R1:1 H1:t=2');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'rows H1/10000:R1:1 H1:t=2');
        Observer.Expect('item shown', 'line=10000 item=R1 qty=1');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', 'L.Q(10000 R1 q=7)');
        Observer.Expect('qty stored', 'rows H1/10000:R1:1 H1:t=2');
        Observer.Expect('last read ok', 'true');
        Observer.Expect('last read log', '');
        Observer.Expect('last read stored', 'rows H1/10000:R1:1 H1:t=2');
        Observer.Expect('last shown', 'line=10000 item=R1 qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.MODR(10000 R1 q=7) T.MOD(10000 R1 q=7)');
        Observer.Expect('close stored', 'rows H1/10000:R1:7 H1:t=2');
        Observer.Verify();
    end;

    [Test]
    procedure D_LinkAgcr_Document_Same()
    begin
        Initialize(1, true, 'ITEM DENY');
        RunLinkAgcrDocument(1, 1, 2, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'L.AGCR(0  q=0 x=0)');
        Observer.Expect('new stored', 'rows H1/10000:R1:1 H1:t=1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW x=) L.INSR(20000 NEW q=0) L.V.end(20000 NEW) L.AGR(10000 R1 q=1 x=0) L.AGR(10000 R1 q=1 x=10000) L.AGCR(10000 R1 q=1 x=20000)');
        Observer.Expect('item stored', 'rows H1/10000:R1:1 H1:t=1');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'rows H1/10000:R1:1 H1:t=1');
        Observer.Expect('item shown', 'line=10000 item=R1 qty=1');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', 'L.Q(10000 R1 q=7)');
        Observer.Expect('qty stored', 'rows H1/10000:R1:1 H1:t=1');
        Observer.Expect('last read ok', 'true');
        Observer.Expect('last read log', '');
        Observer.Expect('last read stored', 'rows H1/10000:R1:1 H1:t=1');
        Observer.Expect('last shown', 'line=10000 item=R1 qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.MODR(10000 R1 q=7) T.MOD(10000 R1 q=7)');
        Observer.Expect('close stored', 'rows H1/10000:R1:7 H1:t=1');
        Observer.Verify();
    end;

    [Test]
    procedure D_LinkAgcr_Document_Chg()
    begin
        Initialize(1, true, 'ITEM HOST DENY');
        RunLinkAgcrDocument(1, 1, 2, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'L.AGCR(0  q=0 x=0)');
        Observer.Expect('new stored', 'rows H1/10000:R1:1 H1:t=1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW x=) L.INSR(20000 NEW q=0) L.V.end(20000 NEW) L.AGR(10000 R1 q=1 x=0) L.AGR(10000 R1 q=1 x=10000) L.AGCR(10000 R1 q=1 x=20000) H.AGR(t=2 x.t=1) H.AGCR(t=2 x.t=1)');
        Observer.Expect('item stored', 'rows H1/10000:R1:1 H1:t=2');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'rows H1/10000:R1:1 H1:t=2');
        Observer.Expect('item shown', 'line=10000 item=R1 qty=1');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', 'L.Q(10000 R1 q=7)');
        Observer.Expect('qty stored', 'rows H1/10000:R1:1 H1:t=2');
        Observer.Expect('last read ok', 'true');
        Observer.Expect('last read log', '');
        Observer.Expect('last read stored', 'rows H1/10000:R1:1 H1:t=2');
        Observer.Expect('last shown', 'line=10000 item=R1 qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.MODR(10000 R1 q=7) T.MOD(10000 R1 q=7)');
        Observer.Expect('close stored', 'rows H1/10000:R1:7 H1:t=2');
        Observer.Verify();
    end;

    [Test]
    procedure D_LinkNoAgcr_Document_Same()
    begin
        Initialize(1, true, 'ITEM DENY');
        RunLinkNoAgcrDocument(1, 1, 2, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'L.AGCR(0  q=0 x=0)');
        Observer.Expect('new stored', 'rows H1/10000:R1:1 H1:t=1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW x=) L.INSR(20000 NEW q=0) L.V.end(20000 NEW) L.AGR(10000 R1 q=1 x=0) L.AGR(10000 R1 q=1 x=10000) L.AGCR(10000 R1 q=1 x=20000)');
        Observer.Expect('item stored', 'rows H1/10000:R1:1 H1:t=1');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'rows H1/10000:R1:1 H1:t=1');
        Observer.Expect('item shown', 'line=10000 item=R1 qty=1');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', 'L.Q(10000 R1 q=7)');
        Observer.Expect('qty stored', 'rows H1/10000:R1:1 H1:t=1');
        Observer.Expect('last read ok', 'true');
        Observer.Expect('last read log', '');
        Observer.Expect('last read stored', 'rows H1/10000:R1:1 H1:t=1');
        Observer.Expect('last shown', 'line=10000 item=R1 qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.MODR(10000 R1 q=7) T.MOD(10000 R1 q=7)');
        Observer.Expect('close stored', 'rows H1/10000:R1:7 H1:t=1');
        Observer.Verify();
    end;

    [Test]
    procedure D_LinkNoAgcr_Document_Chg()
    begin
        Initialize(1, true, 'ITEM HOST DENY');
        RunLinkNoAgcrDocument(1, 1, 2, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'L.AGCR(0  q=0 x=0)');
        Observer.Expect('new stored', 'rows H1/10000:R1:1 H1:t=1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW x=) L.INSR(20000 NEW q=0) L.V.end(20000 NEW) L.AGR(10000 R1 q=1 x=0) L.AGR(10000 R1 q=1 x=10000) L.AGCR(10000 R1 q=1 x=20000) H.AGR(t=2 x.t=1) H.AGCR(t=2 x.t=1)');
        Observer.Expect('item stored', 'rows H1/10000:R1:1 H1:t=2');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'rows H1/10000:R1:1 H1:t=2');
        Observer.Expect('item shown', 'line=10000 item=R1 qty=1');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', 'L.Q(10000 R1 q=7)');
        Observer.Expect('qty stored', 'rows H1/10000:R1:1 H1:t=2');
        Observer.Expect('last read ok', 'true');
        Observer.Expect('last read log', '');
        Observer.Expect('last read stored', 'rows H1/10000:R1:1 H1:t=2');
        Observer.Expect('last shown', 'line=10000 item=R1 qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.MODR(10000 R1 q=7) T.MOD(10000 R1 q=7)');
        Observer.Expect('close stored', 'rows H1/10000:R1:7 H1:t=2');
        Observer.Verify();
    end;

    [Test]
    procedure D_FaOwn_Document_Same()
    begin
        Initialize(1, true, 'ITEM DENY');
        AddLine('H0');
        RunFaOwnDocument(1, 2, 2, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'L.AGCR(0  q=0 x=0)');
        Observer.Expect('new stored', 'rows H0/5000:Z:5 H1/10000:R1:1 H1:t=1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW x=) L.INSR(20000 NEW q=0) L.V.end(20000 NEW) L.AGR(10000 R1 q=1 x=0) L.AGR(10000 R1 q=1 x=10000) L.AGCR(10000 R1 q=1 x=20000)');
        Observer.Expect('item stored', 'rows H0/5000:Z:5 H1/10000:R1:1 H1:t=1');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'rows H0/5000:Z:5 H1/10000:R1:1 H1:t=1');
        Observer.Expect('item shown', 'line=10000 item=R1 qty=1');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', 'L.Q(10000 R1 q=7)');
        Observer.Expect('qty stored', 'rows H0/5000:Z:5 H1/10000:R1:1 H1:t=1');
        Observer.Expect('last read ok', 'true');
        Observer.Expect('last read log', '');
        Observer.Expect('last read stored', 'rows H0/5000:Z:5 H1/10000:R1:1 H1:t=1');
        Observer.Expect('last shown', 'line=10000 item=R1 qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.MODR(10000 R1 q=7) T.MOD(10000 R1 q=7)');
        Observer.Expect('close stored', 'rows H0/5000:Z:5 H1/10000:R1:7 H1:t=1');
        Observer.Verify();
    end;

    [Test]
    procedure D_FaOwn_Document_Chg()
    begin
        Initialize(1, true, 'ITEM HOST DENY');
        AddLine('H0');
        RunFaOwnDocument(1, 2, 2, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'L.AGCR(0  q=0 x=0)');
        Observer.Expect('new stored', 'rows H0/5000:Z:5 H1/10000:R1:1 H1:t=1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW x=) L.INSR(20000 NEW q=0) L.V.end(20000 NEW) L.AGR(10000 R1 q=1 x=0) L.AGR(10000 R1 q=1 x=10000) L.AGCR(10000 R1 q=1 x=20000) H.AGR(t=2 x.t=1) H.AGCR(t=2 x.t=1)');
        Observer.Expect('item stored', 'rows H0/5000:Z:5 H1/10000:R1:1 H1:t=2');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'rows H0/5000:Z:5 H1/10000:R1:1 H1:t=2');
        Observer.Expect('item shown', 'line=10000 item=R1 qty=1');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', 'L.Q(10000 R1 q=7)');
        Observer.Expect('qty stored', 'rows H0/5000:Z:5 H1/10000:R1:1 H1:t=2');
        Observer.Expect('last read ok', 'true');
        Observer.Expect('last read log', '');
        Observer.Expect('last read stored', 'rows H0/5000:Z:5 H1/10000:R1:1 H1:t=2');
        Observer.Expect('last shown', 'line=10000 item=R1 qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.MODR(10000 R1 q=7) T.MOD(10000 R1 q=7)');
        Observer.Expect('close stored', 'rows H0/5000:Z:5 H1/10000:R1:7 H1:t=2');
        Observer.Verify();
    end;

    [Test]
    procedure D_FnOwn_Document_Same()
    begin
        Initialize(1, true, 'ITEM DENY');
        AddLine('H0');
        RunFnOwnDocument(1, 2, 2, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'L.AGCR(0  q=0 x=0)');
        Observer.Expect('new stored', 'rows H0/5000:Z:5 H1/10000:R1:1 H1:t=1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW x=) L.INSR(20000 NEW q=0) L.V.end(20000 NEW) L.AGR(10000 R1 q=1 x=0) L.AGR(10000 R1 q=1 x=10000) L.AGCR(10000 R1 q=1 x=20000)');
        Observer.Expect('item stored', 'rows H0/5000:Z:5 H1/10000:R1:1 H1:t=1');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'rows H0/5000:Z:5 H1/10000:R1:1 H1:t=1');
        Observer.Expect('item shown', 'line=10000 item=R1 qty=1');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', 'L.Q(10000 R1 q=7)');
        Observer.Expect('qty stored', 'rows H0/5000:Z:5 H1/10000:R1:1 H1:t=1');
        Observer.Expect('last read ok', 'true');
        Observer.Expect('last read log', '');
        Observer.Expect('last read stored', 'rows H0/5000:Z:5 H1/10000:R1:1 H1:t=1');
        Observer.Expect('last shown', 'line=10000 item=R1 qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.MODR(10000 R1 q=7) T.MOD(10000 R1 q=7) O.AGR(10000 R1 q=7 x=5000)');
        Observer.Expect('close stored', 'rows H0/5000:Z:5 H1/10000:R1:7 H1:t=1');
        Observer.Verify();
    end;

    [Test]
    procedure D_FnOwn_Document_Chg()
    begin
        Initialize(1, true, 'ITEM HOST DENY');
        AddLine('H0');
        RunFnOwnDocument(1, 2, 2, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'L.AGCR(0  q=0 x=0)');
        Observer.Expect('new stored', 'rows H0/5000:Z:5 H1/10000:R1:1 H1:t=1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW x=) L.INSR(20000 NEW q=0) L.V.end(20000 NEW) L.AGR(10000 R1 q=1 x=0) L.AGR(10000 R1 q=1 x=10000) L.AGCR(10000 R1 q=1 x=20000) H.AGR(t=2 x.t=1) H.AGCR(t=2 x.t=1)');
        Observer.Expect('item stored', 'rows H0/5000:Z:5 H1/10000:R1:1 H1:t=2');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'rows H0/5000:Z:5 H1/10000:R1:1 H1:t=2');
        Observer.Expect('item shown', 'line=10000 item=R1 qty=1');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', 'L.Q(10000 R1 q=7)');
        Observer.Expect('qty stored', 'rows H0/5000:Z:5 H1/10000:R1:1 H1:t=2');
        Observer.Expect('last read ok', 'true');
        Observer.Expect('last read log', '');
        Observer.Expect('last read stored', 'rows H0/5000:Z:5 H1/10000:R1:1 H1:t=2');
        Observer.Expect('last shown', 'line=10000 item=R1 qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.MODR(10000 R1 q=7) T.MOD(10000 R1 q=7) O.AGR(10000 R1 q=7 x=5000)');
        Observer.Expect('close stored', 'rows H0/5000:Z:5 H1/10000:R1:7 H1:t=2');
        Observer.Verify();
    end;

    [Test]
    procedure D_FaOth_Document_Same()
    begin
        Initialize(1, true, 'ITEM DENY');
        AddLine('H2');
        RunFaOthDocument(1, 2, 2, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'L.AGCR(0  q=0 x=0)');
        Observer.Expect('new stored', 'rows H1/10000:R1:1 H2/5000:Z:5 H1:t=1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW x=) L.INSR(20000 NEW q=0) L.V.end(20000 NEW) L.AGR(10000 R1 q=1 x=0) L.AGR(10000 R1 q=1 x=10000) L.AGCR(10000 R1 q=1 x=20000)');
        Observer.Expect('item stored', 'rows H1/10000:R1:1 H2/5000:Z:5 H1:t=1');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'rows H1/10000:R1:1 H2/5000:Z:5 H1:t=1');
        Observer.Expect('item shown', 'line=10000 item=R1 qty=1');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', 'L.Q(10000 R1 q=7)');
        Observer.Expect('qty stored', 'rows H1/10000:R1:1 H2/5000:Z:5 H1:t=1');
        Observer.Expect('last read ok', 'true');
        Observer.Expect('last read log', '');
        Observer.Expect('last read stored', 'rows H1/10000:R1:1 H2/5000:Z:5 H1:t=1');
        Observer.Expect('last shown', 'line=10000 item=R1 qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.MODR(10000 R1 q=7) T.MOD(10000 R1 q=7)');
        Observer.Expect('close stored', 'rows H1/10000:R1:7 H2/5000:Z:5 H1:t=1');
        Observer.Verify();
    end;

    [Test]
    procedure D_FaOth_Document_Chg()
    begin
        Initialize(1, true, 'ITEM HOST DENY');
        AddLine('H2');
        RunFaOthDocument(1, 2, 2, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'L.AGCR(0  q=0 x=0)');
        Observer.Expect('new stored', 'rows H1/10000:R1:1 H2/5000:Z:5 H1:t=1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW x=) L.INSR(20000 NEW q=0) L.V.end(20000 NEW) L.AGR(10000 R1 q=1 x=0) L.AGR(10000 R1 q=1 x=10000) L.AGCR(10000 R1 q=1 x=20000) H.AGR(t=2 x.t=1) H.AGCR(t=2 x.t=1)');
        Observer.Expect('item stored', 'rows H1/10000:R1:1 H2/5000:Z:5 H1:t=2');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'rows H1/10000:R1:1 H2/5000:Z:5 H1:t=2');
        Observer.Expect('item shown', 'line=10000 item=R1 qty=1');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', 'L.Q(10000 R1 q=7)');
        Observer.Expect('qty stored', 'rows H1/10000:R1:1 H2/5000:Z:5 H1:t=2');
        Observer.Expect('last read ok', 'true');
        Observer.Expect('last read log', '');
        Observer.Expect('last read stored', 'rows H1/10000:R1:1 H2/5000:Z:5 H1:t=2');
        Observer.Expect('last shown', 'line=10000 item=R1 qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.MODR(10000 R1 q=7) T.MOD(10000 R1 q=7)');
        Observer.Expect('close stored', 'rows H1/10000:R1:7 H2/5000:Z:5 H1:t=2');
        Observer.Verify();
    end;

    [Test]
    procedure D_FnOth_Document_Same()
    begin
        Initialize(1, true, 'ITEM DENY');
        AddLine('H2');
        RunFnOthDocument(1, 2, 2, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'L.AGCR(0  q=0 x=0)');
        Observer.Expect('new stored', 'rows H1/10000:R1:1 H2/5000:Z:5 H1:t=1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW x=) L.INSR(20000 NEW q=0) L.V.end(20000 NEW) L.AGR(10000 R1 q=1 x=0) L.AGR(10000 R1 q=1 x=10000) L.AGCR(10000 R1 q=1 x=20000)');
        Observer.Expect('item stored', 'rows H1/10000:R1:1 H2/5000:Z:5 H1:t=1');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'rows H1/10000:R1:1 H2/5000:Z:5 H1:t=1');
        Observer.Expect('item shown', 'line=10000 item=R1 qty=1');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', 'L.Q(10000 R1 q=7)');
        Observer.Expect('qty stored', 'rows H1/10000:R1:1 H2/5000:Z:5 H1:t=1');
        Observer.Expect('last read ok', 'true');
        Observer.Expect('last read log', '');
        Observer.Expect('last read stored', 'rows H1/10000:R1:1 H2/5000:Z:5 H1:t=1');
        Observer.Expect('last shown', 'line=10000 item=R1 qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.MODR(10000 R1 q=7) T.MOD(10000 R1 q=7) O.AGR(5000 Z q=5 x=10000)');
        Observer.Expect('close stored', 'rows H1/10000:R1:7 H2/5000:Z:5 H1:t=1');
        Observer.Verify();
    end;

    [Test]
    procedure D_FnOth_Document_Chg()
    begin
        Initialize(1, true, 'ITEM HOST DENY');
        AddLine('H2');
        RunFnOthDocument(1, 2, 2, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'L.AGCR(0  q=0 x=0)');
        Observer.Expect('new stored', 'rows H1/10000:R1:1 H2/5000:Z:5 H1:t=1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW x=) L.INSR(20000 NEW q=0) L.V.end(20000 NEW) L.AGR(10000 R1 q=1 x=0) L.AGR(10000 R1 q=1 x=10000) L.AGCR(10000 R1 q=1 x=20000) H.AGR(t=2 x.t=1) H.AGCR(t=2 x.t=1)');
        Observer.Expect('item stored', 'rows H1/10000:R1:1 H2/5000:Z:5 H1:t=2');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'rows H1/10000:R1:1 H2/5000:Z:5 H1:t=2');
        Observer.Expect('item shown', 'line=10000 item=R1 qty=1');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', 'L.Q(10000 R1 q=7)');
        Observer.Expect('qty stored', 'rows H1/10000:R1:1 H2/5000:Z:5 H1:t=2');
        Observer.Expect('last read ok', 'true');
        Observer.Expect('last read log', '');
        Observer.Expect('last read stored', 'rows H1/10000:R1:1 H2/5000:Z:5 H1:t=2');
        Observer.Expect('last shown', 'line=10000 item=R1 qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.MODR(10000 R1 q=7) T.MOD(10000 R1 q=7) O.AGR(5000 Z q=5 x=10000)');
        Observer.Expect('close stored', 'rows H1/10000:R1:7 H2/5000:Z:5 H1:t=2');
        Observer.Verify();
    end;

    [Test]
    procedure D_FnFirst_Document_Same()
    begin
        Initialize(1, true, 'ITEM DENY');
        AddLine('H2');
        RunFnFirstDocument(1, 1, 2, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'L.AGCR(0  q=0 x=0)');
        Observer.Expect('new stored', 'rows H1/10000:R1:1 H2/5000:Z:5 H1:t=1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW x=) L.INSR(20000 NEW q=0) L.V.end(20000 NEW) L.AGR(10000 R1 q=1 x=0) L.AGR(10000 R1 q=1 x=10000) L.AGCR(10000 R1 q=1 x=20000)');
        Observer.Expect('item stored', 'rows H1/10000:R1:1 H2/5000:Z:5 H1:t=1');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'rows H1/10000:R1:1 H2/5000:Z:5 H1:t=1');
        Observer.Expect('item shown', 'line=10000 item=R1 qty=1');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', 'L.Q(10000 R1 q=7)');
        Observer.Expect('qty stored', 'rows H1/10000:R1:1 H2/5000:Z:5 H1:t=1');
        Observer.Expect('last read ok', 'true');
        Observer.Expect('last read log', '');
        Observer.Expect('last read stored', 'rows H1/10000:R1:1 H2/5000:Z:5 H1:t=1');
        Observer.Expect('last shown', 'line=10000 item=R1 qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.MODR(10000 R1 q=7) T.MOD(10000 R1 q=7)');
        Observer.Expect('close stored', 'rows H1/10000:R1:7 H2/5000:Z:5 H1:t=1');
        Observer.Verify();
    end;

    [Test]
    procedure D_FnFirst_Document_Chg()
    begin
        Initialize(1, true, 'ITEM HOST DENY');
        AddLine('H2');
        RunFnFirstDocument(1, 1, 2, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'L.AGCR(0  q=0 x=0)');
        Observer.Expect('new stored', 'rows H1/10000:R1:1 H2/5000:Z:5 H1:t=1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW x=) L.INSR(20000 NEW q=0) L.V.end(20000 NEW) L.AGR(10000 R1 q=1 x=0) L.AGR(10000 R1 q=1 x=10000) L.AGCR(10000 R1 q=1 x=20000) H.AGR(t=2 x.t=1) H.AGCR(t=2 x.t=1)');
        Observer.Expect('item stored', 'rows H1/10000:R1:1 H2/5000:Z:5 H1:t=2');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'rows H1/10000:R1:1 H2/5000:Z:5 H1:t=2');
        Observer.Expect('item shown', 'line=10000 item=R1 qty=1');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', 'L.Q(10000 R1 q=7)');
        Observer.Expect('qty stored', 'rows H1/10000:R1:1 H2/5000:Z:5 H1:t=2');
        Observer.Expect('last read ok', 'true');
        Observer.Expect('last read log', '');
        Observer.Expect('last read stored', 'rows H1/10000:R1:1 H2/5000:Z:5 H1:t=2');
        Observer.Expect('last shown', 'line=10000 item=R1 qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.MODR(10000 R1 q=7) T.MOD(10000 R1 q=7)');
        Observer.Expect('close stored', 'rows H1/10000:R1:7 H2/5000:Z:5 H1:t=2');
        Observer.Verify();
    end;

    [Test]
    procedure D_Box_Document_Same()
    begin
        Initialize(1, true, 'ITEM DENY');
        RunBoxDocument(1, 1, 2, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'L.AGCR(0  q=0 x=0)');
        Observer.Expect('new stored', 'rows H1/10000:R1:1 H1:t=1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW x=) L.INSR(20000 NEW q=0) L.V.end(20000 NEW) L.AGR(10000 R1 q=1 x=0) L.AGR(10000 R1 q=1 x=10000) L.AGCR(10000 R1 q=1 x=20000)');
        Observer.Expect('item stored', 'rows H1/10000:R1:1 H1:t=1');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'rows H1/10000:R1:1 H1:t=1');
        Observer.Expect('item shown', 'line=10000 item=R1 qty=1');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', 'L.Q(10000 R1 q=7)');
        Observer.Expect('qty stored', 'rows H1/10000:R1:1 H1:t=1');
        Observer.Expect('last read ok', 'true');
        Observer.Expect('last read log', '');
        Observer.Expect('last read stored', 'rows H1/10000:R1:1 H1:t=1');
        Observer.Expect('last shown', 'line=10000 item=R1 qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.MODR(10000 R1 q=7) T.MOD(10000 R1 q=7)');
        Observer.Expect('close stored', 'rows H1/10000:R1:7 H1:t=1');
        Observer.Verify();
    end;

    [Test]
    procedure D_Box_Document_Chg()
    begin
        Initialize(1, true, 'ITEM HOST DENY');
        RunBoxDocument(1, 1, 2, false, false);
        Observer.Expect('new ok', 'true');
        Observer.Expect('new log', 'L.AGCR(0  q=0 x=0)');
        Observer.Expect('new stored', 'rows H1/10000:R1:1 H1:t=1');
        Observer.Expect('item ok', 'true');
        Observer.Expect('item log', 'L.V(0 NEW x=) L.INSR(20000 NEW q=0) L.V.end(20000 NEW) L.AGR(10000 R1 q=1 x=0) L.AGR(10000 R1 q=1 x=10000) L.AGCR(10000 R1 q=1 x=20000) B.AGR(t=2 x.t=1) B.AGCR(t=2 x.t=0) H.AGR(t=2 x.t=1) H.AGCR(t=2 x.t=1)');
        Observer.Expect('item stored', 'rows H1/10000:R1:1 H1:t=2');
        Observer.Expect('item read ok', 'true');
        Observer.Expect('item read log', '');
        Observer.Expect('item read stored', 'rows H1/10000:R1:1 H1:t=2');
        Observer.Expect('item shown', 'line=10000 item=R1 qty=1');
        Observer.Expect('qty ok', 'true');
        Observer.Expect('qty log', 'L.Q(10000 R1 q=7)');
        Observer.Expect('qty stored', 'rows H1/10000:R1:1 H1:t=2');
        Observer.Expect('last read ok', 'true');
        Observer.Expect('last read log', '');
        Observer.Expect('last read stored', 'rows H1/10000:R1:1 H1:t=2');
        Observer.Expect('last shown', 'line=10000 item=R1 qty=7');
        Observer.Expect('close ok', 'true');
        Observer.Expect('close log', 'L.MODR(10000 R1 q=7) T.MOD(10000 R1 q=7)');
        Observer.Expect('close stored', 'rows H1/10000:R1:7 H1:t=2');
        Observer.Verify();
    end;
}
