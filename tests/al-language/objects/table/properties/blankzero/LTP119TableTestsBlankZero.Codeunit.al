// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-properties
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160)
// Probe: written against a local BC 29.0.54011.55816 service tier; every literal asserted below is what that tier produced. Other BC versions are checked by the corpus CI matrix.
// BC versions: 29 (27 and 28 by CI)
// Facts: what the table-field properties NotBlank, Numeric, MinValue/MaxValue, ExtendedDatatype, ClosingDates, BlankZero, BlankNumbers, DecimalPlaces and OptionCaption do to
// validation, Format and Evaluate of the field values on an own table.

codeunit 56461 "LT P119 Table Tests BlankZero"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure P119_BlankZeroNumbers()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT P119 Row";
        RecRef: RecordRef;
    begin
        Row.DeleteAll();
        Observer.Observe('zero-blankz', Format(Row.BlankZ));
        Observer.Observe('zero-blankneg', Format(Row.BlankNegN));
        Observer.Observe('zero-blankzp', Format(Row.BlankZP));
        Row.BlankZ := 5;
        Row.BlankNegN := 5;
        Row.BlankZP := 5;
        Observer.Observe('pos-blankz', Format(Row.BlankZ));
        Observer.Observe('pos-blankneg', Format(Row.BlankNegN));
        Observer.Observe('pos-blankzp', Format(Row.BlankZP));
        Row.BlankZ := -5;
        Row.BlankNegN := -5;
        Row.BlankZP := -5;
        Observer.Observe('neg-blankz', Format(Row.BlankZ));
        Observer.Observe('neg-blankneg', Format(Row.BlankNegN));
        Observer.Observe('neg-blankzp', Format(Row.BlankZP));
        Row.BlankZ := 0;
        RecRef.GetTable(Row);
        Observer.Observe('fieldref-zero-blankz', Format(RecRef.Field(12).Value));
        Observer.Observe('xml-zero-blankz', Format(Row.BlankZ, 0, 9));
        Observer.Observe('plain-zero', Format(0));
        Observer.Expect('zero-blankz', '0');
        Observer.Expect('zero-blankneg', '0');
        Observer.Expect('zero-blankzp', '0');
        Observer.Expect('pos-blankz', '5');
        Observer.Expect('pos-blankneg', '5');
        Observer.Expect('pos-blankzp', '5');
        Observer.Expect('neg-blankz', '-5');
        Observer.Expect('neg-blankneg', '-5');
        Observer.Expect('neg-blankzp', '-5');
        Observer.Expect('fieldref-zero-blankz', '0');
        Observer.Expect('xml-zero-blankz', '0');
        Observer.Expect('plain-zero', '0');
        Observer.Verify();
    end;
}
