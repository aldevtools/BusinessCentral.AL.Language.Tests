// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-page-ext-object
// Scope: in-scope
// Fixtures used: Probe Observer (69160), objects in UPageObjects.al
// Probe (issue 600): states a TestPage reports for controls that a page extension adds or modifies (field, group, part, action, label),
// DecimalPlaces and AutoFormat output, DrillDown and Lookup on or off, part UpdatePropagation, an API page with a part and read only intent,
// and the Enabled property of a profile extension. Object id 69592.

codeunit 56420 "LT U Page Props DecimalPlaces"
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
    procedure PageExt_DecimalPlacesAndAutoFormat()
    var
        Observer: Codeunit "Probe Observer";
        Card: TestPage "LT U Base Card";
    begin
        Seed();
        Card.OpenEdit();
        Observer.Observe('base_decimal_places_2', Card.DecField.Value);
        Observer.Observe('ext_decimal_places_3', Card.ExtDec.Value);
        Observer.Observe('table_ext_auto_plain', Card.AutoPlainField.Value);
        Observer.Observe('table_ext_auto_custom', Card.AutoCustomField.Value);
        Observer.Observe('table_ext_auto_currency', Card.AutoCurrencyField.Value);
        Observer.Observe('table_ext_auto_custom_on_ext_control', Card.ExtAutoCustom.Value);
        Observer.Observe('page_auto_on_base_control', Card.AutoOnPage.Value);
        Observer.Observe('page_auto_on_ext_control', Card.ExtAutoPage.Value);
        Card.Close();
        Observer.Expect('base_decimal_places_2', '1,234.50');
        Observer.Expect('ext_decimal_places_3', '1,234.500');
        Observer.Expect('table_ext_auto_plain', '1,234.50');
        Observer.Expect('table_ext_auto_custom', '1,234.500');
        Observer.Expect('table_ext_auto_currency', '1,234.50');
        Observer.Expect('table_ext_auto_custom_on_ext_control', '1,234.500');
        Observer.Expect('page_auto_on_base_control', '1,234.5');
        Observer.Expect('page_auto_on_ext_control', '1,234.5');
        Observer.Verify();
    end;
}
