// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-properties
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160)
// Probe: written against a local BC 29.0.54011.55816 service tier; every literal asserted below is what that tier produced. Other BC versions are checked by the corpus CI matrix.
// BC versions: 29 (27 and 28 by CI)
// Facts: what the table-field properties NotBlank, Numeric, MinValue/MaxValue, ExtendedDatatype, ClosingDates, BlankZero, BlankNumbers, DecimalPlaces and OptionCaption do to
// validation, Format and Evaluate of the field values on an own table.

codeunit 56460 "LT P119 Table Tes ClosingDates"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure P119_ClosingDates()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT P119 Row";
        Back: Record "LT P119 Row";
    begin
        Row.DeleteAll();
        Row.Id := 1;
        Row.Closing := ClosingDate(DMY2Date(31, 12, 2025));
        Observer.Observe('closing-format', Format(Row.Closing));
        Observer.Observe('closing-format-xml', Format(Row.Closing, 0, 9));
        Observer.Observe('normal-format', Format(NormalDate(Row.Closing)));
        Observer.Observe('is-closing', Format(Row.Closing <> NormalDate(Row.Closing)));
        Row.Insert();
        Back.Get(1);
        Observer.Observe('back-equal', Format(Back.Closing = Row.Closing));
        Observer.Observe('back-format', Format(Back.Closing));
        Observer.Observe('back-vs-normal', Format(Back.Closing = DMY2Date(31, 12, 2025)));
        Observer.Observe('validate-normal-ok', Format(TryClosing(Row, DMY2Date(1, 1, 2025))));
        Observer.Observe('validate-normal-format', Format(Row.Closing));
        Observer.Observe('validate-closing-ok', Format(TryClosing(Row, ClosingDate(DMY2Date(1, 1, 2025)))));
        Observer.Observe('validate-closing-format', Format(Row.Closing));
        Observer.Expect('closing-format', 'C12/31/25');
        Observer.Expect('closing-format-xml', '2025-12-31');
        Observer.Expect('normal-format', '12/31/25');
        Observer.Expect('is-closing', 'Yes');
        Observer.Expect('back-equal', 'Yes');
        Observer.Expect('back-format', 'C12/31/25');
        Observer.Expect('back-vs-normal', 'No');
        Observer.Expect('validate-normal-ok', 'Yes');
        Observer.Expect('validate-normal-format', '01/01/25');
        Observer.Expect('validate-closing-ok', 'Yes');
        Observer.Expect('validate-closing-format', 'C01/01/25');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure TryClosing(var Row: Record "LT P119 Row"; V: Date)
    begin
        Row.Validate(Closing, V);
    end;
}
