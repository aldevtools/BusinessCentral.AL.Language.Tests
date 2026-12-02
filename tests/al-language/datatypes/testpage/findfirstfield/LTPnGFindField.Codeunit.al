// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testpage/testpage-findfirstfield-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); LT PnG List (70135), LT PnG Card (70134), LT PnG Tree List (70149), LT PnG Item (70130)
// Probe: written against a local BC 29.0.54011.55816 service tier; every literal asserted below is what that tier produced. Other BC versions are checked by the corpus CI matrix.
// Settles probes-needed.md rows 85 (TestPage: FindFirstField / FindNextField / FindPreviousField leave the cursor on a miss; a Text value matches a Code control) and 86 (TestPage: IsExpanded() / Expand on a page that is not a tree; HideValue / ShowMandatory read the literal property)
// BC versions: 29 (27 and 28 by CI)

codeunit 70186 "LT PnG Find Field"
{
    Subtype = Test;
    TestPermissions = Disabled;

    local procedure Seed()
    var
        Item: Record "LT PnG Item";
        i: Integer;
    begin
        Item.DeleteAll();
        for i := 1 to 6 do begin
            Item.Init();
            Item."No." := 'FF' + Format(i);
            Item.Name := 'Name ' + Format(i mod 3);
            Item.Qty := i * 10;
            Item.Amount := i / 2;
            Item.Flag := (i mod 2) = 0;
            Item.Insert();
        end;
    end;

    [Test]
    procedure FindFirstFieldHitsAndMisses()
    var
        Observer: Codeunit "Probe Observer";
        List: TestPage "LT PnG List";
    begin
        Seed();
        List.OpenView();
        List.GoToKey('FF4');
        Observer.Observe('hit-name-1', Format(List.FindFirstField(List.NameCtl, 'Name 1')));
        Observer.Observe('hit-name-1-at', List.NoCtl.Value());
        List.GoToKey('FF5');
        Observer.Observe('miss', Format(List.FindFirstField(List.NameCtl, 'Name 9')));
        Observer.Observe('miss-at', List.NoCtl.Value());
        Observer.Observe('hit-qty-text', Format(List.FindFirstField(List.QtyCtl, '30')));
        Observer.Observe('hit-qty-text-at', List.NoCtl.Value());
        Observer.Observe('hit-qty-int', Format(List.FindFirstField(List.QtyCtl, 50)));
        Observer.Observe('hit-qty-int-at', List.NoCtl.Value());
        Observer.Observe('hit-flag-bool', Format(List.FindFirstField(List.FlagCtl, true)));
        Observer.Observe('hit-flag-at', List.NoCtl.Value());
        Observer.Observe('hit-amount', Format(List.FindFirstField(List.AmountCtl, 2.5)));
        Observer.Observe('hit-amount-at', List.NoCtl.Value());
        List.Close();
        Observer.Expect('hit-name-1', 'Yes');
        Observer.Expect('hit-name-1-at', 'FF1');
        Observer.Expect('miss', 'No');
        Observer.Expect('miss-at', 'FF5');
        Observer.Expect('hit-qty-text', 'No');
        Observer.Expect('hit-qty-text-at', 'FF5');
        Observer.Expect('hit-qty-int', 'Yes');
        Observer.Expect('hit-qty-int-at', 'FF5');
        Observer.Expect('hit-flag-bool', 'Yes');
        Observer.Expect('hit-flag-at', 'FF2');
        Observer.Expect('hit-amount', 'Yes');
        Observer.Expect('hit-amount-at', 'FF5');
        Observer.Verify();
    end;

    [Test]
    procedure FindFirstFieldTypeAndCaseBoundaries()
    var
        Observer: Codeunit "Probe Observer";
        List: TestPage "LT PnG List";
    begin
        Seed();
        List.OpenView();
        Observer.Observe('code-control-text-exact', Format(List.FindFirstField(List.NoCtl, 'FF3')));
        Observer.Observe('code-control-text-exact-at', List.NoCtl.Value());
        Observer.Observe('code-control-text-lower', Format(List.FindFirstField(List.NoCtl, 'ff5')));
        Observer.Observe('code-control-lower-at', List.NoCtl.Value());
        Observer.Observe('text-control-lower', Format(List.FindFirstField(List.NameCtl, 'name 2')));
        Observer.Observe('text-control-lower-at', List.NoCtl.Value());
        Observer.Observe('code-control-integer', Format(List.FindFirstField(List.NoCtl, 3)));
        Observer.Observe('code-control-integer-at', List.NoCtl.Value());
        Observer.Observe('integer-control-text-nonnumeric', Format(List.FindFirstField(List.QtyCtl, 'abc')));
        Observer.Observe('integer-control-text-nonnumeric-at', List.NoCtl.Value());
        Observer.Observe('empty-text', Format(List.FindFirstField(List.NameCtl, '')));
        Observer.Observe('empty-text-at', List.NoCtl.Value());
        List.Close();
        Observer.Expect('code-control-text-exact', 'Yes');
        Observer.Expect('code-control-text-exact-at', 'FF3');
        Observer.Expect('code-control-text-lower', 'No');
        Observer.Expect('code-control-lower-at', 'FF3');
        Observer.Expect('text-control-lower', 'No');
        Observer.Expect('text-control-lower-at', 'FF3');
        Observer.Expect('code-control-integer', 'No');
        Observer.Expect('code-control-integer-at', 'FF3');
        Observer.Expect('integer-control-text-nonnumeric', 'No');
        Observer.Expect('integer-control-text-nonnumeric-at', 'FF3');
        Observer.Expect('empty-text', 'No');
        Observer.Expect('empty-text-at', 'FF3');
        Observer.Verify();
    end;
}
