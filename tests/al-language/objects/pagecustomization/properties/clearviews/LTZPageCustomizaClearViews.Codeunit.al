// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-page-customization-object
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160), table 76000 (pages/lt-z-page-props/ZFixtures.al); pages 76200-76219, codeunits 76220-76221
// Probe: written against a local BC 29.0.54011.55816 service tier; every literal asserted below is what that tier produced. Other BC versions are checked by the corpus CI matrix.
// Settles corpus issue 618: page customization object properties ClearActions, ClearLayout, ClearViews, DeleteAllowed, InsertAllowed, ModifyAllowed,
//   PromotedActionCategories, and the control properties Editable, Importance, MaskType, QuickEntry and Width of modify() in a page customization.
// Facts: what a TestPage sees of a customized page (control and action state, the errors of New and of an edit, Page Metadata flags). A page customization changes
//   a page for every user; this file records whether the TestPage honors it. The values the compiler rejects (Editable = true on a field without
//   AllowInCustomizations, ClearViews on a card, out-of-range Width, invalid enum values) are must-not-compile cases.
// BC versions: 29 (27 and 28 by CI)

codeunit 56445 "LT Z Page Customiza ClearViews"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";

    local procedure Seed()
    var
        R: Record "LT Z Row";
    begin
        R.DeleteAll();
        R.Id := 1;
        R.Name := 'One';
        R.Insert();
        R.Id := 2;
        R.Name := 'Two';
        R.Insert();
    end;

    [Test]
    procedure ZClearViews_ListRunsUnchanged()
    var
        P: TestPage "LT Z CV Base";
    begin
        Seed();
        P.OpenView();
        P.First();
        Observer.Observe('first', P.Name.Value());
        Observer.Observe('next', Format(P.Next()));
        Observer.Observe('second', P.Name.Value());
        Observer.Observe('actc visible', Format(P.ActC.Visible()));
        P.Close();
        Observer.Expect('first', 'One');
        Observer.Expect('next', 'Yes');
        Observer.Expect('second', 'Two');
        Observer.Expect('actc visible', 'Yes');
        Observer.Verify();
    end;
}
