// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-page-ext-object
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160), table 76000, card 76001 (pages/lt-z-page-props/ZFixtures.al); pages 76300-76329, page extensions 76330-76359, codeunits 76360-76362
// Probe: written against a local BC 29.0.54011.55816 service tier; every literal asserted below is what that tier produced. Other BC versions are checked by the corpus CI matrix.
// Settles corpus issue 619: properties of a control that a page extension sets in modify(): AssistEdit, BlankZero, CaptionClass, ClosingDates, HideValue,
//   LookupPageId, OptionCaptionML, QuickEntry, ShowCaption, ShowMandatory, Style, Width.
// Facts: what a TestPage reads from the modified control, the trigger that AssistEdit and Lookup fire, the option captions per language.
//   MaskType in modify() compiles but BC refuses to publish the app ("Modifications to property MaskType are not supported"): not pinnable in this app.
//   Properties that a page extension cannot modify (DecimalPlaces, DrillDown, Lookup, ShowFilter, UpdatePropagation) and invalid values are must-not-compile cases.
// BC versions: 29 (27 and 28 by CI)

codeunit 56423 "LT Z Modify Control AssistEdit"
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
        R.Amount := 0;
        R.Opt := R.Opt::B;
        R.Insert();
    end;

    [TryFunction]
    local procedure TryAssist(var P: TestPage "LT Z Mod Base"; Which: Integer)
    begin
        case Which of
            1:
                P.Name.AssistEdit();
            2:
                P.Plain.AssistEdit();
        end;
    end;

    [Test]
    procedure ZAssistEdit_TriggerFires()
    var
        Log: Codeunit "LT Z Mod Log";
        P: TestPage "LT Z Mod Base";
    begin
        Seed();
        Log.Take();
        P.OpenEdit();
        ClearLastError();
        Observer.Observe('assist modified ok', Format(TryAssist(P, 1)));
        Observer.ObserveError('assist modified');
        Observer.Observe('log', Log.Take());
        Observer.Observe('assist plain ok', Format(TryAssist(P, 2)));
        Observer.ObserveError('assist plain');
        Observer.Observe('log after plain', Log.Take());
        P.Close();
        Observer.Expect('assist modified ok', 'Yes');
        Observer.Expect('assist modified|text', '');
        Observer.Expect('assist modified|code', '');
        Observer.Expect('log', 'assist;');
        Observer.Expect('assist plain ok', 'No');
        Observer.Expect('assist plain|text', 'The NavAssistEditAction method is not supported.');
        Observer.Expect('assist plain|code', 'MethodNotSupported');
        Observer.Expect('log after plain', '');
        Observer.Verify();
    end;
}
