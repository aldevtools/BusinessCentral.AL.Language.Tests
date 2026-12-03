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

codeunit 56426 "LT Z Modify Co OptionCaptionML"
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

    [Test]
    procedure ZOptionCaptionML_PerLanguage()
    var
        P: TestPage "LT Z Mod Base";
        Language: Integer;
        Old: Integer;
        i: Integer;
    begin
        Seed();
        Old := GlobalLanguage();
        foreach Language in LanguageList() do begin
            GlobalLanguage(Language);
            P.OpenEdit();
            Observer.Observe(Format(Language) + ' value', P.Opt.Value());
            Observer.Observe(Format(Language) + ' count', Format(P.Opt.OptionCount()));
            for i := 1 to P.Opt.OptionCount() do
                Observer.Observe(Format(Language) + ' option ' + Format(i), P.Opt.GetOption(i));
            Observer.Observe(Format(Language) + ' plain value', P.OptPlain.Value());
            P.Close();
        end;
        GlobalLanguage(Old);
        Observer.Expect('1033 value', 'Two');
        Observer.Expect('1033 count', '3');
        Observer.Expect('1033 option 1', 'One');
        Observer.Expect('1033 option 2', 'Two');
        Observer.Expect('1033 option 3', 'Three');
        Observer.Expect('1033 plain value', 'Beta');
        Observer.Expect('1031 value', 'Zwei');
        Observer.Expect('1031 count', '3');
        Observer.Expect('1031 option 1', 'Eins');
        Observer.Expect('1031 option 2', 'Zwei');
        Observer.Expect('1031 option 3', 'Drei');
        Observer.Expect('1031 plain value', 'Beta');
        Observer.Expect('1036 value', 'Two');
        Observer.Expect('1036 count', '3');
        Observer.Expect('1036 option 1', 'One');
        Observer.Expect('1036 option 2', 'Two');
        Observer.Expect('1036 option 3', 'Three');
        Observer.Expect('1036 plain value', 'Beta');
        Observer.Verify();
    end;

    local procedure LanguageList() Result: List of [Integer]
    begin
        Result.Add(1033);
        Result.Add(1031);
        Result.Add(1036);
    end;
}
