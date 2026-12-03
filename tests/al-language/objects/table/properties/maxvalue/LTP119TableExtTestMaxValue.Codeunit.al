// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-properties
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160)
// Probe: written against a local BC 29.0.54011.55816 service tier; every literal asserted below is what that tier produced. Other BC versions are checked by the corpus CI matrix.
// BC versions: 29 (27 and 28 by CI)
// Facts: DecimalPlaces, OptionCaption, BlankNumbers, BlankZero and MaxValue on the fields of a table extension (Format, validation, Evaluate).

codeunit 56462 "LT P119 TableExt Test MaxValue"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure P119_ExtMaxValue()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT P119 Row";
    begin
        Row.DeleteAll();
        Observer.Observe('hundred-ok', Format(TryMax(Row, 100)));
        Observer.Observe('over-ok', Format(TryMax(Row, 100.01)));
        Observer.ObserveError('over');
        Observer.Observe('negative-ok', Format(TryMax(Row, -500)));
        Observer.Observe('value', Format(Row.ExtMax));
        Observer.Expect('hundred-ok', 'Yes');
        Observer.Expect('over-ok', 'Yes');
        Observer.Expect('over|text', '');
        Observer.Expect('over|code', '');
        Observer.Expect('negative-ok', 'Yes');
        Observer.Expect('value', '-500');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure TryMax(var Row: Record "LT P119 Row"; V: Decimal)
    begin
        Row.Validate(ExtMax, V);
    end;
}
