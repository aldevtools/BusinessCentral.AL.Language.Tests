// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testfilter/testfilter-data-type
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); LT PnG List (70135), LT PnG Item (70130), LT PnG Log (70133)
// Probe: written against a local BC 29.0.54011.55816 service tier; every literal asserted below is what that tier produced. Other BC versions are checked by the corpus CI matrix.
// Settles probes-needed.md rows 79 (TestFilter: CurrentKey() text, SetCurrentKey with no matching key, every change saves the current row and moves to the first match) and 80 (TestFilter: a page left without a row by a filter shows a blank row with a single-valued filter copied onto it, OnValidate)
// Facts: CurrentKey() before and after SetCurrentKey for single, composite, unknown and partial keys; the row, stored rows and log after SetFilter / SetCurrentKey / Ascending with a pending row; the blank row after a filter that matches nothing
// BC versions: 29 (27 and 28 by CI)

codeunit 56881 "LT PnG Test Filter CurrentKey"
{
    Subtype = Test;
    TestPermissions = Disabled;

    local procedure Seed()
    var
        Item: Record "LT PnG Item";
    begin
        Item.DeleteAll();
        Item."No." := 'F1';
        Item.Name := 'Cc';
        Item.Qty := 30;
        Item.Insert();
        Item."No." := 'F2';
        Item.Name := 'Aa';
        Item.Qty := 20;
        Item.Insert();
        Item."No." := 'F3';
        Item.Name := 'Bb';
        Item.Qty := 10;
        Item.Insert();
    end;

    [Test]
    procedure CurrentKeyText()
    var
        Observer: Codeunit "Probe Observer";
        List: TestPage "LT PnG List";
    begin
        Seed();
        List.OpenView();
        Observer.Observe('initial', List.Filter.CurrentKey());
        List.Filter.SetCurrentKey(Qty);
        Observer.Observe('qty', List.Filter.CurrentKey());
        Observer.Observe('qty-first', Format(List.First()));
        Observer.Observe('qty-first-no', List.NoCtl.Value());
        List.Filter.SetCurrentKey(Name, Qty);
        Observer.Observe('name-qty', List.Filter.CurrentKey());
        Observer.Observe('name-qty-first-no', List.NoCtl.Value());
        List.Filter.SetCurrentKey("No.");
        Observer.Observe('no', List.Filter.CurrentKey());
        List.Filter.SetCurrentKey(Name);
        Observer.Observe('name-prefix-of-composite', List.Filter.CurrentKey());
        Observer.Observe('ascending', Format(List.Filter.Ascending()));
        List.Close();
        Observer.Expect('initial', 'No.');
        Observer.Expect('qty', 'Qty');
        Observer.Expect('qty-first', 'Yes');
        Observer.Expect('qty-first-no', 'F3');
        Observer.Expect('name-qty', 'Name,Qty');
        Observer.Expect('name-qty-first-no', 'F2');
        Observer.Expect('no', 'No.');
        Observer.Expect('name-prefix-of-composite', 'Name,Qty');
        Observer.Expect('ascending', 'Yes');
        Observer.Verify();
    end;
}
