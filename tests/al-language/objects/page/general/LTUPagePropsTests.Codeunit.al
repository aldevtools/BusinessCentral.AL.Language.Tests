// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-page-ext-object
// Scope: in-scope
// Fixtures used: Probe Observer (69160), objects in UPageObjects.al
// Probe (issue 600): states a TestPage reports for controls that a page extension adds or modifies (field, group, part, action, label),
// DecimalPlaces and AutoFormat output, DrillDown and Lookup on or off, part UpdatePropagation, an API page with a part and read only intent,
// and the Enabled property of a profile extension. Object id 69592.

codeunit 69592 "LT U Page Props Tests"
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
    procedure PageExt_FieldAndGroupStates()
    var
        Observer: Codeunit "Probe Observer";
        Card: TestPage "LT U Base Card";
    begin
        Seed();
        Card.OpenEdit();
        asserterror Observer.Observe('base_group_visible_field_visible', Format(Card.InVisibleGroup.Visible()));
        Observer.ObserveError('base_group_visible_field_visible');
        Observer.Observe('base_group_editable_field_editable', Format(Card.InEditableGroup.Editable()));
        Observer.Observe('base_group_editable_field_visible', Format(Card.InEditableGroup.Visible()));
        asserterror Observer.Observe('ext_group_hidden_field_visible', Format(Card.ExtInHidden.Visible()));
        Observer.ObserveError('ext_group_hidden_field_visible');
        Observer.Observe('ext_group_readonly_field_editable', Format(Card.ExtInReadOnly.Editable()));
        Observer.Observe('ext_group_readonly_field_visible', Format(Card.ExtInReadOnly.Visible()));
        Observer.Observe('modify_field_enabled_off', Format(Card.EnabledField.Enabled()));
        Observer.Observe('modify_field_enabled_off_editable', Format(Card.EnabledField.Editable()));
        Observer.Observe('ext_field_enabled_off', Format(Card.ExtEnabledOff.Enabled()));
        Observer.Observe('ext_field_enabled_off_editable', Format(Card.ExtEnabledOff.Editable()));
        Observer.Observe('ext_field_default_enabled', Format(Card.ExtDec.Enabled()));
        Observer.Observe('label_enabled_after_modify', Format(Card.Lbl.Enabled()));
        Observer.Observe('label_visible', Format(Card.Lbl.Visible()));
        Card.Close();
        Observer.Expect('base_group_visible_field_visible|text', 'The field with ID = n is not found on the page.');
        Observer.Expect('base_group_visible_field_visible|code', 'TestFieldNotFound');
        Observer.Expect('base_group_editable_field_editable', 'No');
        Observer.Expect('base_group_editable_field_visible', 'Yes');
        Observer.Expect('ext_group_hidden_field_visible|text', 'The field with ID = n is not found on the page.');
        Observer.Expect('ext_group_hidden_field_visible|code', 'TestFieldNotFound');
        Observer.Expect('ext_group_readonly_field_editable', 'No');
        Observer.Expect('ext_group_readonly_field_visible', 'Yes');
        Observer.Expect('modify_field_enabled_off', 'No');
        Observer.Expect('modify_field_enabled_off_editable', 'Yes');
        Observer.Expect('ext_field_enabled_off', 'No');
        Observer.Expect('ext_field_enabled_off_editable', 'Yes');
        Observer.Expect('ext_field_default_enabled', 'Yes');
        Observer.Expect('label_enabled_after_modify', 'Yes');
        Observer.Expect('label_visible', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure PageExt_ActionStates()
    var
        Observer: Codeunit "Probe Observer";
        Card: TestPage "LT U Base Card";
    begin
        Seed();
        Card.OpenEdit();
        Observer.Observe('base_enabled_modified_off', Format(Card.ActEnabled.Enabled()));
        Observer.Observe('base_enabled_modified_off_visible', Format(Card.ActEnabled.Visible()));
        Observer.Observe('base_visible_modified_off', Format(Card.ActVisible.Visible()));
        Observer.Observe('base_visible_modified_off_enabled', Format(Card.ActVisible.Enabled()));
        Observer.Observe('base_scope_page', Format(Card.ActScope.Visible()));
        Observer.Observe('base_footer_false', Format(Card.ActFooter.Visible()));
        Observer.Observe('actionref_hidden_modified_visible', Format(Card.ActRefTarget.Visible()));
        Observer.Observe('ext_enabled_off', Format(Card.ExtActEnabledOff.Enabled()));
        Observer.Observe('ext_enabled_off_visible', Format(Card.ExtActEnabledOff.Visible()));
        Observer.Observe('ext_visible_off', Format(Card.ExtActVisibleOff.Visible()));
        Observer.Observe('ext_visible_off_enabled', Format(Card.ExtActVisibleOff.Enabled()));
        Observer.Observe('ext_scope_repeater_visible', Format(Card.ExtActScope.Visible()));
        Observer.Observe('ext_scope_repeater_enabled', Format(Card.ExtActScope.Enabled()));
        Card.ExtActScope.Invoke();
        Observer.Observe('ext_scope_repeater_invoked', 'ok');
        Card.ExtActEnabledOff.Invoke();
        Observer.Observe('ext_enabled_off_invoke', 'ok');
        Card.Close();
        Observer.Expect('base_enabled_modified_off', 'No');
        Observer.Expect('base_enabled_modified_off_visible', 'Yes');
        Observer.Expect('base_visible_modified_off', 'No');
        Observer.Expect('base_visible_modified_off_enabled', 'Yes');
        Observer.Expect('base_scope_page', 'Yes');
        Observer.Expect('base_footer_false', 'Yes');
        Observer.Expect('actionref_hidden_modified_visible', 'Yes');
        Observer.Expect('ext_enabled_off', 'No');
        Observer.Expect('ext_enabled_off_visible', 'Yes');
        Observer.Expect('ext_visible_off', 'No');
        Observer.Expect('ext_visible_off_enabled', 'Yes');
        Observer.Expect('ext_scope_repeater_visible', 'Yes');
        Observer.Expect('ext_scope_repeater_enabled', 'Yes');
        Observer.Expect('ext_scope_repeater_invoked', 'ok');
        Observer.Expect('ext_enabled_off_invoke', 'ok');
        Observer.Verify();
    end;

    [Test]
    procedure PageExt_PartStates()
    var
        Observer: Codeunit "Probe Observer";
        Card: TestPage "LT U Base Card";
    begin
        Seed();
        Card.OpenEdit();
        Observer.Observe('part_host_visible', Format(Card.PartHost.Visible()));
        Observer.Observe('part_host_editable', Format(Card.PartHost.Editable()));
        Observer.Observe('part_sub_visible', Format(Card.PartSub.Visible()));
        Observer.Observe('part_sub_editable', Format(Card.PartSub.Editable()));
        Observer.Observe('ext_part_visible', Format(Card.ExtPart.Visible()));
        Observer.Observe('ext_part_editable', Format(Card.ExtPart.Editable()));
        Observer.Observe('ext_part_row_id', Card.ExtPart.Id.Value);
        Observer.Observe('ext_part_row_txt', Card.ExtPart.Txt.Value);
        Observer.Observe('ext_part_row_id_editable', Format(Card.ExtPart.Id.Editable()));
        Observer.Observe('ext_part_row_txt_editable', Format(Card.ExtPart.Txt.Editable()));
        Card.ExtPart.Filter.SetFilter(Txt, 'zzz');
        Observer.Observe('ext_part_filtered_first', Format(Card.ExtPart.First()));
        Observer.Observe('ext_part_filtered_first_txt', Card.ExtPart.Txt.Value);
        Card.Close();
        Observer.Expect('part_host_visible', 'Yes');
        Observer.Expect('part_host_editable', 'Yes');
        Observer.Expect('part_sub_visible', 'Yes');
        Observer.Expect('part_sub_editable', 'Yes');
        Observer.Expect('ext_part_visible', 'Yes');
        Observer.Expect('ext_part_editable', 'Yes');
        Observer.Expect('ext_part_row_id', '1');
        Observer.Expect('ext_part_row_txt', 'first');
        Observer.Expect('ext_part_row_id_editable', 'No');
        Observer.Expect('ext_part_row_txt_editable', 'No');
        Observer.Expect('ext_part_filtered_first', 'No');
        Observer.Expect('ext_part_filtered_first_txt', '');
        Observer.Verify();
    end;

    [Test]
    procedure ApiPage_PartAndReadOnlyIntent()
    var
        Observer: Codeunit "Probe Observer";
        Api: TestPage "LT U Api Page";
    begin
        Seed();
        Api.OpenView();
        Observer.Observe('first', Format(Api.First()));
        Observer.Observe('txt', Api.txt.Value);
        Observer.Observe('txt_editable', Format(Api.txt.Editable()));
        Observer.Observe('lines_visible', Format(Api.lines.Visible()));
        Observer.Observe('lines_row_txt', Api.lines.Txt.Value);
        Observer.Observe('page_caption', Api.Caption());
        Api.txt.SetValue('changed');
        Observer.Observe('set_on_read_only|no_error', 'true');
        Api.Close();
        Observer.Expect('first', 'Yes');
        Observer.Expect('txt', 'first');
        Observer.Expect('txt_editable', 'No');
        Observer.Expect('lines_visible', 'Yes');
        Observer.Expect('lines_row_txt', 'first');
        Observer.Expect('page_caption', 'LT U Api Page');
        Observer.Expect('set_on_read_only|no_error', 'true');
        Observer.Verify();
    end;
}
