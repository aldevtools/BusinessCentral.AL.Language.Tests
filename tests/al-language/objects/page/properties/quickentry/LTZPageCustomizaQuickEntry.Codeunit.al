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

codeunit 56448 "LT Z Page Customiza QuickEntry"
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

    [TryFunction]
    local procedure TrySet(var P: TestPage "LT Z CF Base"; Field: Integer)
    begin
        case Field of
            1:
                P.Name.SetValue('Changed');
            3:
                P.Mask.SetValue('masked');
            4:
                P.Wid.SetValue('wide');
            5:
                P.Qe.SetValue('quick');
            6:
                P.Amt.SetValue(5);
        end;
    end;

    [Test]
    procedure ZCustControls_EditableImportanceMaskQuickEntryWidth()
    var
        R: Record "LT Z Row";
        P: TestPage "LT Z CF Base";
        Field: Integer;
    begin
        Seed();
        P.OpenEdit();
        P.First();
        Observer.Observe('name editable', Format(P.Name.Editable()));
        Observer.Observe('dt editable', Format(P.Dt.Editable()));
        Observer.Observe('amt editable', Format(P.Amt.Editable()));
        Observer.Observe('mask value', P.Mask.Value());
        Observer.Observe('qe visible', Format(P.Qe.Visible()));
        Observer.Observe('wid visible', Format(P.Wid.Visible()));
        for Field := 1 to 6 do begin
            if Field = 2 then
                continue;
            ClearLastError();
            Observer.Observe('set ' + Format(Field) + ' ok', Format(TrySet(P, Field)));
            Observer.ObserveError('set ' + Format(Field));
        end;
        P.Close();
        R.Get(1);
        Observer.Observe('stored name', R.Name);
        Observer.Observe('stored amount', Format(R.Amount));
        Observer.Expect('name editable', 'Yes');
        Observer.Expect('dt editable', 'No');
        Observer.Expect('amt editable', 'Yes');
        Observer.Expect('mask value', 'One');
        Observer.Expect('qe visible', 'Yes');
        Observer.Expect('wid visible', 'Yes');
        Observer.Expect('set 1 ok', 'Yes');
        Observer.Expect('set 1|text', '');
        Observer.Expect('set 1|code', '');
        Observer.Expect('set 3 ok', 'Yes');
        Observer.Expect('set 3|text', '');
        Observer.Expect('set 3|code', '');
        Observer.Expect('set 4 ok', 'Yes');
        Observer.Expect('set 4|text', '');
        Observer.Expect('set 4|code', '');
        Observer.Expect('set 5 ok', 'Yes');
        Observer.Expect('set 5|text', '');
        Observer.Expect('set 5|code', '');
        Observer.Expect('set 6 ok', 'Yes');
        Observer.Expect('set 6|text', '');
        Observer.Expect('set 6|code', '');
        Observer.Expect('stored name', 'quick');
        Observer.Expect('stored amount', '5');
        Observer.Verify();
    end;
}
