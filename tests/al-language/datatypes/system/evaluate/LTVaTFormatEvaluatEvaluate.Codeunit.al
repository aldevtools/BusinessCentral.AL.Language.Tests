// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/variant/variant-data-type
// Scope: in-scope
// Fixtures used: Probe Observer (69160), LT VaT Helper (71026), table LT VaT Rec (71027)
// Probe: written against a local BC 29.0.54011.55816 service tier; every literal asserted below is what that tier produced. Other BC versions are checked by the corpus CI matrix.
// BC versions: 29 (27 and 28 by CI)

codeunit 57052 "LT VaT Format Evaluat Evaluate"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure Evaluate_Into_Variant_Is_Rejected_Or_Typed()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "LT VaT Helper";
        I: Integer;
        D: Date;
        Dec: Decimal;
        Bo: Boolean;
        T: Time;
        V: Variant;
    begin
        V := '12';
        Observer.Observe('eval_int_from_variant_text', Format(Evaluate(I, V)));
        Observer.Observe('eval_int_value', Format(I));
        V := 'abc';
        Observer.Observe('eval_int_bad_from_variant', Format(Evaluate(I, V)));
        V := '2020-01-02';
        Observer.Observe('eval_date_from_variant', Format(Evaluate(D, V)));
        V := '1.5';
        Observer.Observe('eval_dec_from_variant', Format(Evaluate(Dec, V)));
        Observer.Observe('eval_dec_value', Format(Dec));
        V := 'true';
        Observer.Observe('eval_bool_from_variant', Format(Evaluate(Bo, V)));
        V := '12:34:56';
        Observer.Observe('eval_time_from_variant', Format(Evaluate(T, V)));
        V := 5;
        asserterror Observer.Observe('eval_int_from_variant_int', Format(Evaluate(I, V)));
        Observer.ObserveError('af92');
        Observer.Observe('eval_int_from_variant_int_value', Format(I));
        Observer.Expect('eval_int_from_variant_text', 'Yes');
        Observer.Expect('eval_int_value', '12');
        Observer.Expect('eval_int_bad_from_variant', 'No');
        Observer.Expect('eval_date_from_variant', 'Yes');
        Observer.Expect('eval_dec_from_variant', 'Yes');
        Observer.Expect('eval_dec_value', '1.5');
        Observer.Expect('eval_bool_from_variant', 'Yes');
        Observer.Expect('eval_time_from_variant', 'Yes');
        Observer.Expect('af92|text', 'The expression Microsoft.Dynamics.Nav.Runtime.NavIndirectValue cannot be type-converted to a Microsoft.Dynamics.Nav.Runtime.NavText value.');
        Observer.Expect('af92|code', 'TypeConversion');
        Observer.Expect('eval_int_from_variant_int_value', '12');
        Observer.Verify();
    end;

    [Test]
    procedure Evaluate_Error_Texts_Through_Typed_Targets()
    var
        Observer: Codeunit "Probe Observer";
        I: Integer;
        D: Date;
        Dec: Decimal;
        Bo: Boolean;
        T: Text;
    begin
        T := 'abc';
        asserterror Evaluate(I, T, 0);
        Observer.ObserveError('eval_int_abc_throwing');
        Observer.Expect('eval_int_abc_throwing|text', 'The value "abc" can''t be evaluated into type Integer.');
        Observer.Expect('eval_int_abc_throwing|code', 'Evaluate');
        Observer.Verify();
    end;
}
