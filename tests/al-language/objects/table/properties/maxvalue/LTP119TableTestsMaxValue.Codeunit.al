// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-properties
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160)
// Probe: written against a local BC 29.0.54011.55816 service tier; every literal asserted below is what that tier produced. Other BC versions are checked by the corpus CI matrix.
// BC versions: 29 (27 and 28 by CI)
// Facts: what the table-field properties NotBlank, Numeric, MinValue/MaxValue, ExtendedDatatype, ClosingDates, BlankZero, BlankNumbers, DecimalPlaces and OptionCaption do to
// validation, Format and Evaluate of the field values on an own table.

codeunit 56458 "LT P119 Table Tests MaxValue"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure P119_MinMaxValue()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT P119 Row";
    begin
        Row.DeleteAll();
        Observer.Observe('zero-ok', Format(TryRanged(Row, 0)));
        Observer.ObserveError('zero');
        Observer.Observe('below-ok', Format(TryRanged(Row, 0.99)));
        Observer.ObserveError('below');
        Observer.Observe('min-ok', Format(TryRanged(Row, 1)));
        Observer.Observe('mid-ok', Format(TryRanged(Row, 5)));
        Observer.Observe('max-ok', Format(TryRanged(Row, 10)));
        Observer.Observe('above-ok', Format(TryRanged(Row, 10.01)));
        Observer.ObserveError('above');
        Observer.Observe('negative-ok', Format(TryRanged(Row, -1)));
        Observer.ObserveError('negative');
        Observer.Observe('value-kept', Format(Row.Ranged));
        Row.Ranged := 99;
        Observer.Observe('direct-assign', Format(Row.Ranged));
        Observer.Expect('zero-ok', 'Yes');
        Observer.Expect('zero|text', '');
        Observer.Expect('zero|code', '');
        Observer.Expect('below-ok', 'Yes');
        Observer.Expect('below|text', '');
        Observer.Expect('below|code', '');
        Observer.Expect('min-ok', 'Yes');
        Observer.Expect('mid-ok', 'Yes');
        Observer.Expect('max-ok', 'Yes');
        Observer.Expect('above-ok', 'Yes');
        Observer.Expect('above|text', '');
        Observer.Expect('above|code', '');
        Observer.Expect('negative-ok', 'Yes');
        Observer.Expect('negative|text', '');
        Observer.Expect('negative|code', '');
        Observer.Expect('value-kept', '-1');
        Observer.Expect('direct-assign', '99');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure TryRanged(var Row: Record "LT P119 Row"; V: Decimal)
    begin
        Row.Validate(Ranged, V);
    end;
}
