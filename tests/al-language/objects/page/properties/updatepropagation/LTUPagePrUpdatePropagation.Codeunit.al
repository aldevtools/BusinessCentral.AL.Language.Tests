// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-page-ext-object
// Scope: in-scope
// Fixtures used: Probe Observer (69160), objects in UPageObjects.al
// Probe (issue 600): states a TestPage reports for controls that a page extension adds or modifies (field, group, part, action, label),
// DecimalPlaces and AutoFormat output, DrillDown and Lookup on or off, part UpdatePropagation, an API page with a part and read only intent,
// and the Enabled property of a profile extension. Object id 69592.

codeunit 56421 "LT U Page Pr UpdatePropagation"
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
    procedure Part_UpdatePropagation_BothAndSubPart()
    var
        Observer: Codeunit "Probe Observer";
        Card: TestPage "LT U Base Card";
        Src: Record "LT U Page Src";
    begin
        Seed();
        Card.OpenEdit();
        Observer.Observe('host_before', Card.DrillOn.Value);
        Card.PartHost.Txt.SetValue('from both');
        Observer.Observe('host_after_part_both_edit', Card.DrillOn.Value);
        Observer.Observe('sibling_sub_part_after_both_edit', Card.PartSub.Txt.Value);
        Card.PartSub.Txt.SetValue('from subpart');
        Observer.Observe('host_after_part_subpart_edit', Card.DrillOn.Value);
        Observer.Observe('sibling_both_part_after_subpart_edit', Card.PartHost.Txt.Value);
        Card.Close();
        Src.Get(1);
        Observer.Observe('record_after_close', Src.Txt);
        Observer.Expect('host_before', 'first');
        Observer.Expect('host_after_part_both_edit', 'first');
        Observer.Expect('sibling_sub_part_after_both_edit', 'from both');
        Observer.Expect('host_after_part_subpart_edit', 'from both');
        Observer.Expect('sibling_both_part_after_subpart_edit', 'from both');
        Observer.Expect('record_after_close', 'from subpart');
        Observer.Verify();
    end;
}
