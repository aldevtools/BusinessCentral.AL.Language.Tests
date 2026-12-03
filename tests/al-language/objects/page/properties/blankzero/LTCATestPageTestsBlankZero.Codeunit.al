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
codeunit 56904 "LT CA TestPage Tests BlankZero"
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

    local procedure OpenCard(var P: TestPage "LT CA Card"; RowCode: Code[20])
    var
        Row: Record "LT CA Row";
    begin
        Row.Get(RowCode);
        P.OpenEdit();
        P.GoToRecord(Row);
    end;

    [TryFunction]
    local procedure TryAmtBlankDec(var P: TestPage "LT CA Card"; var D: Decimal)
    begin
        D := P.AmtBlankZero.AsDecimal();
    end;

    [TryFunction]
    local procedure TryAmtBlankInt(var P: TestPage "LT CA Card"; var I: Integer)
    begin
        I := P.AmtBlankZero.AsInteger();
    end;

    [TryFunction]
    local procedure TryTxtDec(var P: TestPage "LT CA Card"; var D: Decimal)
    begin
        D := P.TxtCtl.AsDecimal();
    end;

    // ---- item 1: AsDecimal() on a control of a row whose value reads empty ----

    [Test]
    procedure Ca01_AsDecimal_BlankZeroControlAndEmptyText()
    var
        Observer: Codeunit "Probe Observer";
        P: TestPage "LT CA Card";
        D: Decimal;
        I: Integer;
    begin
        Seed('A', 'n', 0, '');
        OpenCard(P, 'A');
        Observer.Observe('blankzero-value', P.AmtBlankZero.Value());
        Observer.Observe('plain-value', P.AmtPlain.Value());
        if TryAmtBlankDec(P, D) then
            Observer.Observe('blankzero-asdecimal', Format(D))
        else
            Observer.ObserveError('blankzero-asdecimal');
        if TryAmtBlankInt(P, I) then
            Observer.Observe('blankzero-asinteger', Format(I))
        else
            Observer.ObserveError('blankzero-asinteger');
        Observer.Observe('text-value', P.TxtCtl.Value());
        if TryTxtDec(P, D) then
            Observer.Observe('emptytext-asdecimal', Format(D))
        else
            Observer.ObserveError('emptytext-asdecimal');
        P.Close();
        Observer.Expect('blankzero-value', '');
        Observer.Expect('plain-value', '0.00');
        Observer.Expect('blankzero-asdecimal', '0');
        Observer.Expect('blankzero-asinteger', '0');
        Observer.Expect('text-value', '');
        Observer.Expect('emptytext-asdecimal|text', 'The input string '''' was not in a correct format.');
        Observer.Expect('emptytext-asdecimal|code', 'AL:Format');
        Observer.Verify();
    end;
}
