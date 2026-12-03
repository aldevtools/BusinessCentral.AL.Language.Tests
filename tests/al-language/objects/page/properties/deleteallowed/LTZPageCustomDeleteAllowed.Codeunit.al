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

codeunit 56446 "LT Z Page Custom DeleteAllowed"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";

    local procedure Meta(PageId: Integer; Prefix: Text)
    var
        PageMeta: Record "Page Metadata";
    begin
        if not PageMeta.Get(PageId) then begin
            Observer.Observe(Prefix + ' meta', 'not found');
            exit;
        end;
        Observer.Observe(Prefix + ' insert allowed', Format(PageMeta.InsertAllowed));
        Observer.Observe(Prefix + ' modify allowed', Format(PageMeta.ModifyAllowed));
        Observer.Observe(Prefix + ' delete allowed', Format(PageMeta.DeleteAllowed));
    end;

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

    [TryFunction]
    local procedure TryDelete(var P: TestPage "LT Z CD1 Base")
    begin
        P.DeleteIt.Invoke();
    end;

    [Test]
    procedure ZCustDeleteAllowed()
    var
        R: Record "LT Z Row";
        P: TestPage "LT Z CD1 Base";
    begin
        Seed();
        Meta(Page::"LT Z CD1 Base", 'page');
        P.OpenEdit();
        P.First();
        ClearLastError();
        Observer.Observe('delete ok', Format(TryDelete(P)));
        Observer.ObserveError('delete');
        P.Close();
        Observer.Observe('rows', Format(R.Count()));
        Observer.Expect('page insert allowed', 'Yes');
        Observer.Expect('page modify allowed', 'Yes');
        Observer.Expect('page delete allowed', 'Yes');
        Observer.Expect('delete ok', 'Yes');
        Observer.Expect('delete|text', '');
        Observer.Expect('delete|code', '');
        Observer.Expect('rows', '1');
        Observer.Verify();
    end;
}
