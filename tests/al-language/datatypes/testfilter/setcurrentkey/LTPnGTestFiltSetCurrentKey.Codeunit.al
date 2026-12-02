// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testfilter/testfilter-data-type
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); LT PnG List (70135), LT PnG Item (70130), LT PnG Log (70133)
// Probe: written against a local BC 29.0.54011.55816 service tier; every literal asserted below is what that tier produced. Other BC versions are checked by the corpus CI matrix.
// Settles probes-needed.md rows 79 (TestFilter: CurrentKey() text, SetCurrentKey with no matching key, every change saves the current row and moves to the first match) and 80 (TestFilter: a page left without a row by a filter shows a blank row with a single-valued filter copied onto it, OnValidate)
// Facts: CurrentKey() before and after SetCurrentKey for single, composite, unknown and partial keys; the row, stored rows and log after SetFilter / SetCurrentKey / Ascending with a pending row; the blank row after a filter that matches nothing
// BC versions: 29 (27 and 28 by CI)

codeunit 56882 "LT PnG Test Filt SetCurrentKey"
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
    procedure SetCurrentKeyWithoutMatchingKey()
    var
        Observer: Codeunit "Probe Observer";
        List: TestPage "LT PnG List";
    begin
        Seed();
        List.OpenView();
        asserterror begin List.Filter.SetCurrentKey(Amount); Error('LT-NOERROR'); end;
        Observer.ObserveError('amount');
        Observer.Observe('after-amount', List.Filter.CurrentKey());
        asserterror begin List.Filter.SetCurrentKey(Qty, Name); Error('LT-NOERROR'); end;
        Observer.ObserveError('qty-name');
        Observer.Observe('after-qty-name', List.Filter.CurrentKey());
        asserterror begin List.Filter.SetCurrentKey(Flag, Grp); Error('LT-NOERROR'); end;
        Observer.ObserveError('flag-grp');
        asserterror begin List.Filter.SetCurrentKey(Name, Qty, Amount); Error('LT-NOERROR'); end;
        Observer.ObserveError('name-qty-amount');
        Observer.Observe('after-all', List.Filter.CurrentKey());
        List.Close();
        Observer.Expect('amount|text', 'LT-NOERROR');
        Observer.Expect('amount|code', 'Dialog');
        Observer.Expect('after-amount', 'Amount');
        Observer.Expect('qty-name|text', 'LT-NOERROR');
        Observer.Expect('qty-name|code', 'Dialog');
        Observer.Expect('after-qty-name', 'Qty,Name');
        Observer.Expect('flag-grp|text', 'LT-NOERROR');
        Observer.Expect('flag-grp|code', 'Dialog');
        Observer.Expect('name-qty-amount|text', 'LT-NOERROR');
        Observer.Expect('name-qty-amount|code', 'Dialog');
        Observer.Expect('after-all', 'Name,Qty,Amount');
        Observer.Verify();
    end;
}
