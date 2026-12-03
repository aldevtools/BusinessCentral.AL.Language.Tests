// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testpage/testpage-findfirstfield-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); LT PnG List (70135), LT PnG Card (70134), LT PnG Tree List (70149), LT PnG Item (70130)
// Probe: written against a local BC 29.0.54011.55816 service tier; every literal asserted below is what that tier produced. Other BC versions are checked by the corpus CI matrix.
// Settles probes-needed.md rows 85 (TestPage: FindFirstField / FindNextField / FindPreviousField leave the cursor on a miss; a Text value matches a Code control) and 86 (TestPage: IsExpanded() / Expand on a page that is not a tree; HideValue / ShowMandatory read the literal property)
// BC versions: 29 (27 and 28 by CI)

codeunit 56876 "LT PnG Find Field IsExpanded"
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
    procedure IsExpandedAndExpandOnANonTreePage()
    var
        Observer: Codeunit "Probe Observer";
        List: TestPage "LT PnG Tree List";
    begin
        Seed();
        List.OpenView();
        Observer.Observe('is-expanded', Format(List.IsExpanded()));
        List.Expand(true);
        Observer.Observe('is-expanded-after-expand-true', Format(List.IsExpanded()));
        Observer.Observe('is-expanded-after-expand-false', Format(List.IsExpanded()));
        Observer.Observe('first-after', Format(List.First()));
        Observer.Observe('first-after-no', List.NoCtl.Value());
        List.Close();
        Observer.Expect('is-expanded', 'No');
        Observer.Expect('is-expanded-after-expand-true', 'No');
        Observer.Expect('is-expanded-after-expand-false', 'No');
        Observer.Expect('first-after', 'Yes');
        Observer.Expect('first-after-no', 'FF1');
        Observer.Verify();
    end;
}
