// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-properties
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160)
// Probe: written against a local BC 29.0.54011.55816 service tier; every literal asserted below is what that tier produced. Other BC versions are checked by the corpus CI matrix.
// BC versions: 29 (27 and 28 by CI)
// Facts: DecimalPlaces, OptionCaption, BlankNumbers, BlankZero and MaxValue on the fields of a table extension (Format, validation, Evaluate).

tableextension 71627 "LT P119 Row Ext" extends "LT P119 Row"
{
    fields
    {
        field(71650; ExtDec; Decimal) { DecimalPlaces = 1 : 4; }
        field(71651; ExtOpt; Option)
        {
            OptionMembers = Red,Green,Blue;
            OptionCaption = 'Rot,Gruen,Blau';
        }
        field(71652; ExtBlankNum; Decimal) { BlankNumbers = BlankZeroAndPos; }
        field(71653; ExtBlankZ; Decimal) { BlankZero = true; }
        field(71654; ExtMax; Decimal) { MaxValue = 100; }
    }
}

codeunit 71628 "LT P119 TableExt Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure P119_ExtDecimalPlaces()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT P119 Row";
    begin
        Row.DeleteAll();
        Row.ExtDec := 2.5;
        Observer.Observe('two-five', Format(Row.ExtDec));
        Row.ExtDec := 1.23456789;
        Observer.Observe('long', Format(Row.ExtDec));
        Observer.Observe('long-xml', Format(Row.ExtDec, 0, 9));
        Observer.Observe('validate-ok', Format(TryDec(Row, 3.987654321)));
        Observer.Observe('validate-value-times', Format(Row.ExtDec * 1000000000));
        Row.ExtDec := 0;
        Observer.Observe('zero', Format(Row.ExtDec));
        Observer.Expect('two-five', '2.5');
        Observer.Expect('long', '1.2346');
        Observer.Expect('long-xml', '1.2346');
        Observer.Expect('validate-ok', 'Yes');
        Observer.Expect('validate-value-times', '3,987,654,321');
        Observer.Expect('zero', '0.0');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure TryDec(var Row: Record "LT P119 Row"; V: Decimal)
    begin
        Row.Validate(ExtDec, V);
    end;
}
