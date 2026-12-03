// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-page-ext-object
// Scope: in-scope
// Fixtures used: Probe Observer (69160), objects in UPageObjects.al
// Probe (issue 600): states a TestPage reports for controls that a page extension adds or modifies (field, group, part, action, label),
// DecimalPlaces and AutoFormat output, DrillDown and Lookup on or off, part UpdatePropagation, an API page with a part and read only intent,
// and the Enabled property of a profile extension. Object id 69592.

codeunit 56419 "LT U Page Props Tests Lookup"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        LookupOpened: Integer;

    local procedure Seed()
    var
        Src: Record "LT U Page Src";
    begin
        Src.DeleteAll();
        Src.Init();
        Src.Id := 1;
        Src.Txt := 'first';
        Src.Dec := 1234.5;
        Src.Note := 'note';
        Src.Rel := 1;
        Src.AutoPlain := 1234.5;
        Src.AutoCustom := 1234.5;
        Src.AutoCurrency := 1234.5;
        Src.Insert();
    end;

    [Test]
    [HandlerFunctions('LookupHandler')]
    procedure PageExt_LookupOnAndOff()
    var
        Observer: Codeunit "Probe Observer";
        Card: TestPage "LT U Base Card";
    begin
        Seed();
        Card.OpenEdit();
        LookupOpened := 0;
        Card.LookupField.Lookup();
        Observer.Observe('base_lookup_pages_opened', Format(LookupOpened));
        LookupOpened := 0;
        Card.ExtLookupOn.Lookup();
        Observer.Observe('ext_on_pages_opened', Format(LookupOpened));
        LookupOpened := 0;
        Card.ExtLookupOff.Lookup();
        Observer.Observe('ext_off|no_error', 'true');
        Observer.Observe('ext_off_pages_opened', Format(LookupOpened));
        Card.Close();
        Observer.Expect('base_lookup_pages_opened', '1');
        Observer.Expect('ext_on_pages_opened', '1');
        Observer.Expect('ext_off|no_error', 'true');
        Observer.Expect('ext_off_pages_opened', '0');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure LookupHandler(var LookupList: TestPage "LT U Lookup List")
    begin
        LookupOpened += 1;
        LookupList.Cancel().Invoke();
    end;

    [Test]
    procedure ProfileExtension_EnabledFalse_ProfileLookup()
    var
        Observer: Codeunit "Probe Observer";
        Profile: Record "All Profile";
    begin
        Profile.SetRange("Profile ID", 'LT U PROFILE');
        Observer.Observe('count_by_id', Format(Profile.Count()));
        if Profile.FindFirst() then begin
            Observer.Observe('enabled', Format(Profile.Enabled));
            Observer.Observe('role_center_id', Format(Profile."Role Center ID"));
            Observer.Observe('caption', Profile.Description);
        end;
        Profile.Reset();
        Profile.SetRange("Role Center ID", 69590);
        Observer.Observe('count_by_role_center', Format(Profile.Count()));
        Profile.SetRange(Enabled, true);
        Observer.Observe('count_by_role_center_enabled', Format(Profile.Count()));
        Observer.Expect('count_by_id', '1');
        Observer.Expect('enabled', 'No');
        Observer.Expect('role_center_id', '69590');
        Observer.Expect('caption', '');
        Observer.Expect('count_by_role_center', '1');
        Observer.Expect('count_by_role_center_enabled', '0');
        Observer.Verify();
    end;
}
