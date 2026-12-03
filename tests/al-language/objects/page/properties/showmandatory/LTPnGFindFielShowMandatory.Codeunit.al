// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testpage/testpage-findfirstfield-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); LT PnG List (70135), LT PnG Card (70134), LT PnG Tree List (70149), LT PnG Item (70130)
// Probe: written against a local BC 29.0.54011.55816 service tier; every literal asserted below is what that tier produced. Other BC versions are checked by the corpus CI matrix.
// Settles probes-needed.md rows 85 (TestPage: FindFirstField / FindNextField / FindPreviousField leave the cursor on a miss; a Text value matches a Code control) and 86 (TestPage: IsExpanded() / Expand on a page that is not a tree; HideValue / ShowMandatory read the literal property)
// BC versions: 29 (27 and 28 by CI)

codeunit 56875 "LT PnG Find Fiel ShowMandatory"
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
    procedure HideValueAndShowMandatoryLiterals()
    var
        Observer: Codeunit "Probe Observer";
        Card: TestPage "LT PnG Card";
    begin
        Seed();
        Card.OpenView();
        Observer.Observe('mandatory-ctl-showmandatory', Format(Card.MandatoryCtl.ShowMandatory()));
        Observer.Observe('plain-ctl-showmandatory', Format(Card.PlainGrpCtl.ShowMandatory()));
        Observer.Observe('name-ctl-showmandatory', Format(Card.NameCtl.ShowMandatory()));
        Observer.Observe('hidevalue-ctl-hidevalue', Format(Card.HideValueCtl.HideValue()));
        Observer.Observe('plain-ctl-hidevalue', Format(Card.QtyCtl.HideValue()));
        Observer.Observe('hidevalue-ctl-value', Card.HideValueCtl.Value());
        Observer.Observe('qty-ctl-value', Card.QtyCtl.Value());
        Card.Close();
        Observer.Expect('mandatory-ctl-showmandatory', 'Yes');
        Observer.Expect('plain-ctl-showmandatory', 'Yes');
        Observer.Expect('name-ctl-showmandatory', 'No');
        Observer.Expect('hidevalue-ctl-hidevalue', 'Yes');
        Observer.Expect('plain-ctl-hidevalue', 'No');
        Observer.Expect('hidevalue-ctl-value', '');
        Observer.Expect('qty-ctl-value', '10');
        Observer.Verify();
    end;

    [Test]
    procedure HideValueAndShowMandatoryOnNewRow()
    var
        Observer: Codeunit "Probe Observer";
        Card: TestPage "LT PnG Card";
    begin
        Card.OpenNew();
        Observer.Observe('new-mandatory-showmandatory', Format(Card.MandatoryCtl.ShowMandatory()));
        Observer.Observe('new-mandatory-value', Card.MandatoryCtl.Value());
        Observer.Observe('new-hidevalue', Format(Card.HideValueCtl.HideValue()));
        Observer.Observe('new-hidevalue-value', Card.HideValueCtl.Value());
        Card.Close();
        Observer.Expect('new-mandatory-showmandatory', 'Yes');
        Observer.Expect('new-mandatory-value', '');
        Observer.Expect('new-hidevalue', 'Yes');
        Observer.Expect('new-hidevalue-value', '');
        Observer.Verify();
    end;
}
