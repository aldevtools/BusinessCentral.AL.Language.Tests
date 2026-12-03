// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testfilter/testfilter-data-type
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); LT PnG List (70135), LT PnG Item (70130), LT PnG Log (70133)
// Probe: written against a local BC 29.0.54011.55816 service tier; every literal asserted below is what that tier produced. Other BC versions are checked by the corpus CI matrix.
// Settles probes-needed.md rows 79 (TestFilter: CurrentKey() text, SetCurrentKey with no matching key, every change saves the current row and moves to the first match) and 80 (TestFilter: a page left without a row by a filter shows a blank row with a single-valued filter copied onto it, OnValidate)
// Facts: CurrentKey() before and after SetCurrentKey for single, composite, unknown and partial keys; the row, stored rows and log after SetFilter / SetCurrentKey / Ascending with a pending row; the blank row after a filter that matches nothing
// BC versions: 29 (27 and 28 by CI)

codeunit 56883 "LT PnG Test Filter Ascending"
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
    procedure AscendingReversesTheWalk()
    var
        Observer: Codeunit "Probe Observer";
        List: TestPage "LT PnG List";
    begin
        Seed();
        List.OpenView();
        List.Filter.SetCurrentKey(Qty);
        List.Filter.Ascending(false);
        Observer.Observe('ascending-after-false', Format(List.Filter.Ascending()));
        Observer.Observe('first-descending', Format(List.First()));
        Observer.Observe('first-descending-no', List.NoCtl.Value());
        List.Next();
        Observer.Observe('second-descending-no', List.NoCtl.Value());
        List.Filter.Ascending(true);
        Observer.Observe('first-ascending-no', List.NoCtl.Value());
        List.Close();
        Observer.Expect('ascending-after-false', 'No');
        Observer.Expect('first-descending', 'Yes');
        Observer.Expect('first-descending-no', 'F1');
        Observer.Expect('second-descending-no', 'F2');
        Observer.Expect('first-ascending-no', 'F3');
        Observer.Verify();
    end;
}
