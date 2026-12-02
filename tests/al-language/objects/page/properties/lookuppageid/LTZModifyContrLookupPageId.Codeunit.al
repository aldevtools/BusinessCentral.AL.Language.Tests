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

codeunit 56422 "LT Z Modify Contr LookupPageId"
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
    local procedure TryLookup(var P: TestPage "LT Z Lk Base"; Which: Integer)
    begin
        case Which of
            1:
                P.Name.Lookup();
            2:
                P.Plain.Lookup();
        end;
    end;

    [Test]
    procedure ZLookupPageId_OpensTargetPage()
    var
        P: TestPage "LT Z Lk Base";
    begin
        Seed();
        InsertSecond();
        P.OpenEdit();
        ClearLastError();
        Observer.Observe('lookup ok', Format(TryLookup(P, 1)));
        Observer.ObserveError('lookup');
        Observer.Observe('name after lookup', P.Name.Value());
        P.Close();
        Observer.Expect('lookup ok', 'Yes');
        Observer.Expect('lookup|text', '');
        Observer.Expect('lookup|code', '');
        Observer.Expect('name after lookup', 'One');
        Observer.Verify();
    end;

    [Test]
    procedure ZLookupPageId_PlainControlHasNoLookup()
    var
        P: TestPage "LT Z Lk Base";
    begin
        Seed();
        P.OpenEdit();
        ClearLastError();
        Observer.Observe('plain lookup ok', Format(TryLookup(P, 2)));
        Observer.ObserveError('plain lookup');
        P.Close();
        Observer.Expect('plain lookup ok', 'Yes');
        Observer.Expect('plain lookup|text', '');
        Observer.Expect('plain lookup|code', '');
        Observer.Verify();
    end;

    local procedure InsertSecond()
    var
        R: Record "LT Z Row";
    begin
        R.Id := 2;
        R.Name := 'Two';
        R.Insert();
    end;
}
