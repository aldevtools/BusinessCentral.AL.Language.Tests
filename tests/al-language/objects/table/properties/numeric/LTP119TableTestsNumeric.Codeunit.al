// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-properties
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160)
// Probe: written against a local BC 29.0.54011.55816 service tier; every literal asserted below is what that tier produced. Other BC versions are checked by the corpus CI matrix.
// BC versions: 29 (27 and 28 by CI)
// Facts: what the table-field properties NotBlank, Numeric, MinValue/MaxValue, ExtendedDatatype, ClosingDates, BlankZero, BlankNumbers, DecimalPlaces and OptionCaption do to
// validation, Format and Evaluate of the field values on an own table.

codeunit 56457 "LT P119 Table Tests Numeric"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure P119_Numeric()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT P119 Row";
    begin
        Row.DeleteAll();
        Observer.Observe('digits-ok', Format(TryNumeric(Row, '123')));
        Observer.Observe('digits-value', Row.NumCode);
        Observer.Observe('letters-ok', Format(TryNumeric(Row, 'A1')));
        Observer.ObserveError('letters');
        Observer.Observe('empty-ok', Format(TryNumeric(Row, '')));
        Observer.Observe('space-ok', Format(TryNumeric(Row, '12 3')));
        Observer.ObserveError('space');
        Observer.Observe('dot-ok', Format(TryNumeric(Row, '1.5')));
        Observer.ObserveError('dot');
        Observer.Observe('minus-ok', Format(TryNumeric(Row, '-1')));
        Observer.ObserveError('minus');
        Observer.Observe('leading-zero-ok', Format(TryNumeric(Row, '007')));
        Observer.Observe('leading-zero-value', Row.NumCode);
        Observer.Observe('direct-assign-letters', Format(TryAssignNum(Row, 'ABC')));
        Observer.Observe('direct-assign-value', Row.NumCode);
        Observer.Expect('digits-ok', 'Yes');
        Observer.Expect('digits-value', '123');
        Observer.Expect('letters-ok', 'Yes');
        Observer.Expect('letters|text', '');
        Observer.Expect('letters|code', '');
        Observer.Expect('empty-ok', 'Yes');
        Observer.Expect('space-ok', 'Yes');
        Observer.Expect('space|text', '');
        Observer.Expect('space|code', '');
        Observer.Expect('dot-ok', 'Yes');
        Observer.Expect('dot|text', '');
        Observer.Expect('dot|code', '');
        Observer.Expect('minus-ok', 'Yes');
        Observer.Expect('minus|text', '');
        Observer.Expect('minus|code', '');
        Observer.Expect('leading-zero-ok', 'Yes');
        Observer.Expect('leading-zero-value', '007');
        Observer.Expect('direct-assign-letters', 'Yes');
        Observer.Expect('direct-assign-value', 'ABC');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure TryNumeric(var Row: Record "LT P119 Row"; V: Code[20])
    begin
        Row.Validate(NumCode, V);
    end;

    [TryFunction]
    local procedure TryAssignNum(var Row: Record "LT P119 Row"; V: Code[20])
    begin
        Row.NumCode := V;
    end;
}
