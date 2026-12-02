// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-properties
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160)
// Probe: written against a local BC 29.0.54011.55816 service tier; every literal asserted below is what that tier produced. Other BC versions are checked by the corpus CI matrix.
// BC versions: 29 (27 and 28 by CI)
// Facts: what the table-field properties NotBlank, Numeric, MinValue/MaxValue, ExtendedDatatype, ClosingDates, BlankZero, BlankNumbers, DecimalPlaces and OptionCaption do to
// validation, Format and Evaluate of the field values on an own table.

table 71625 "LT P119 Row"
{
    DataClassification = CustomerContent;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Name; Text[50]) { }
        field(3; NotBlankCode; Code[20]) { NotBlank = true; }
        field(4; NumCode; Code[20]) { Numeric = true; }
        field(5; Phone; Text[30]) { ExtendedDatatype = PhoneNo; }
        field(6; Mail; Text[80]) { ExtendedDatatype = EMail; }
        field(7; Link; Text[100]) { ExtendedDatatype = URL; }
        field(8; RatioVal; Decimal) { ExtendedDatatype = Ratio; }
        field(9; Secret; Text[30]) { ExtendedDatatype = Masked; }
        field(11; Closing; Date) { ClosingDates = true; }
        field(12; BlankZ; Decimal) { BlankZero = true; }
        field(13; BlankNegN; Decimal) { BlankNumbers = BlankNeg; }
        field(14; BlankZP; Decimal) { BlankNumbers = BlankZeroAndPos; }
        field(15; Dec; Decimal) { DecimalPlaces = 3 : 3; }
        field(16; Ranged; Decimal) { MinValue = 1; MaxValue = 10; }
        field(17; Opt; Option)
        {
            OptionMembers = First,Second,Third;
            OptionCaption = 'Alpha,Beta,Gamma';
        }
        field(18; Level; Integer) { }
        field(19; Note; Text[50]) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

codeunit 71626 "LT P119 Table Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure P119_NotBlank()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT P119 Row";
    begin
        Row.DeleteAll();
        Observer.Observe('blank-validate-ok', Format(TryNotBlank(Row, '')));
        Observer.ObserveError('blank-validate');
        Observer.Observe('filled-validate-ok', Format(TryNotBlank(Row, 'A')));
        Observer.Observe('value', Row.NotBlankCode);
        Observer.Observe('reblank-validate-ok', Format(TryNotBlank(Row, '')));
        Observer.ObserveError('reblank-validate');
        Observer.Observe('value-after', Row.NotBlankCode);
        Row.Id := 1;
        Row.Insert();
        Observer.Observe('insert-blank-notblank-count', Format(Row.Count()));
        Observer.Expect('blank-validate-ok', 'Yes');
        Observer.Expect('blank-validate|text', '');
        Observer.Expect('blank-validate|code', '');
        Observer.Expect('filled-validate-ok', 'Yes');
        Observer.Expect('value', 'A');
        Observer.Expect('reblank-validate-ok', 'Yes');
        Observer.Expect('reblank-validate|text', '');
        Observer.Expect('reblank-validate|code', '');
        Observer.Expect('value-after', '');
        Observer.Expect('insert-blank-notblank-count', '1');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure TryNotBlank(var Row: Record "LT P119 Row"; V: Code[20])
    begin
        Row.Validate(NotBlankCode, V);
    end;
}
