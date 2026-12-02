// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-testing-pages
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); table 84100, log codeunit 84101, pages 84100-84103 (CaObjects.al)
// Probe: every literal asserted below is what BC 29.0 produced (local Linux container); BC 27 and 28 are checked by the CI legs.
// Settles corpus issue 667 (odd AL behavior leads, part B), items 1, 3, 6, 7, 9, 15 and 16.
// Facts: AsDecimal()/AsInteger() of a Decimal control that reads blank through BlankZero answer 0; AsDecimal() of a Text control that holds
// '', ' ' or a word raises "The input string '...' was not in a correct format." (AL:Format). A Role Center TestPage opens with OpenView,
// reads its Caption and invokes an action. Value and Format(control) assign to a Code variable (upper-cased; too long: StringLengthExceeded).
// Control.Caption without parentheses reads the caption. New() on a list with CardPageId does not open the trapped card (TestPageNotOpened).
// OK()/Cancel() held in a Variant: the Variant formats as 'TestAction', IsAction() is false, the page stays open; Cancel() on a page that
// has no Cancel raises TestActionNotFound already when it is read. A Dialog opened in a page action (local or global variable, closed or
// left open) runs without error under a TestPage, and GuiAllowed() is true there.
// Not asserted (Linux suspect, queued for Windows): Trap() then Page.Run of a Role Center page (CLR NullReferenceException).
// Item 1 for a part or page that shows NO row is pinned in testpart/BnrBlankPart.al.
// BC versions: 27, 28, 29
codeunit 56903 "LT CA TestPage Tests New"
{
    Subtype = Test;
    TestPermissions = Disabled;

    local procedure Seed(RowCode: Code[20]; RowName: Text[50]; RowAmt: Decimal; RowTxt: Text[30])
    var
        Row: Record "LT CA Row";
        Log: Codeunit "LT CA Log";
    begin
        Row.DeleteAll();
        Row."Code" := RowCode;
        Row.Name := RowName;
        Row.Amt := RowAmt;
        Row.Txt := RowTxt;
        Row.Insert();
        Log.Take();
    end;

    // ---- item 9: New() on a list page whose CardPageId names a card, with the card trapped ----

    [TryFunction]
    local procedure TrySetCardCode(var Card: TestPage "LT CA Card"; V: Text)
    begin
        Card.CodeCtl.SetValue(V);
    end;

    [TryFunction]
    local procedure TryListNew(var L: TestPage "LT CA List")
    begin
        L.New();
    end;

    [TryFunction]
    local procedure TryEditableListNew(var L: TestPage "LT CA Editable List")
    begin
        L.New();
    end;

    [TryFunction]
    local procedure TryReadListCode(var L: TestPage "LT CA Editable List"; var V: Text)
    begin
        V := L.CodeCtl.Value();
    end;

    [Test]
    procedure Ca09_NotEditableList_New_TrappedCard()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT CA Row";
        L: TestPage "LT CA List";
        Card: TestPage "LT CA Card";
    begin
        Seed('A', 'n', 0, '');
        L.OpenView();
        Card.Trap();
        if TryListNew(L) then
            Observer.Observe('new', 'ok')
        else
            Observer.ObserveError('new');
        if TrySetCardCode(Card, 'NEWROW') then
            Observer.Observe('card-setvalue', 'ok')
        else
            Observer.ObserveError('card-setvalue');
        Observer.Observe('rows', Format(Row.Count()));
        Observer.Expect('new', 'ok');
        Observer.Expect('card-setvalue|text', 'The TestPage is not open.');
        Observer.Expect('card-setvalue|code', 'TestPageNotOpened');
        Observer.Expect('rows', '1');
        Observer.Verify();
    end;

    [Test]
    procedure Ca09_EditableList_New_TrappedCard()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT CA Row";
        L: TestPage "LT CA Editable List";
        Card: TestPage "LT CA Card";
        V: Text;
    begin
        Seed('A', 'n', 0, '');
        L.OpenEdit();
        Card.Trap();
        if TryEditableListNew(L) then
            Observer.Observe('new', 'ok')
        else
            Observer.ObserveError('new');
        if TrySetCardCode(Card, 'NEWROW') then
            Observer.Observe('card-setvalue', 'ok')
        else
            Observer.ObserveError('card-setvalue');
        if TryReadListCode(L, V) then
            Observer.Observe('list-code-after-new', '[' + V + ']')
        else
            Observer.ObserveError('list-code-after-new');
        Observer.Observe('rows', Format(Row.Count()));
        Observer.Expect('new', 'ok');
        Observer.Expect('card-setvalue|text', 'The TestPage is not open.');
        Observer.Expect('card-setvalue|code', 'TestPageNotOpened');
        Observer.Expect('list-code-after-new', '[]');
        Observer.Expect('rows', '1');
        Observer.Verify();
    end;
}
