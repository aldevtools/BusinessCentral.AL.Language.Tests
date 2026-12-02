// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-handling-errors
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160), tables 70064 (ErTFixtures.al)
// Probe: written against a local BC 29.0.54011.55816 service tier; every literal asserted below is what that tier produced. Other BC versions are checked by the corpus CI matrix.
// Facts: TestField and FieldError messages
// BC versions: 29 (27 and 28 by CI)

codeunit 56262 "LT ErT Field Errors FieldError"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure FieldErrorForms()
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT ErT Rec";
    begin
        Rec.Name := 'abc';
        asserterror Rec.FieldError(Name);
        Observer.ObserveError('noText');
        asserterror Rec.FieldError(Name, 'custom text');
        Observer.ObserveError('withText');
        asserterror Rec.FieldError(Amount, 'with 100% and %1');
        Observer.ObserveError('withPercent');
        asserterror Rec.FieldError(Id, '');
        Observer.ObserveError('emptyText');
        Observer.Expect('noText|text', 'Name must not be abc in LT ErT Rec Id=''0''.');
        Observer.Expect('noText|code', 'NCLCSRTS:TableErrorStr');
        Observer.Expect('withText|text', 'Name custom text in LT ErT Rec Id=''0''.');
        Observer.Expect('withText|code', 'NCLCSRTS:TableErrorStr');
        Observer.Expect('withPercent|text', 'Amount with 100% and %1 in LT ErT Rec Id=''0''.');
        Observer.Expect('withPercent|code', 'NCLCSRTS:TableErrorStr');
        Observer.Expect('emptyText|text', 'Id must not be 0 in LT ErT Rec Id=''0''.');
        Observer.Expect('emptyText|code', 'NCLCSRTS:TableErrorStr');
        Observer.Verify();
    end;

    [Test]
    procedure FieldErrorFromOnValidate()
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT ErT Rec";
    begin
        asserterror Rec.Validate(Amount, -1);
        Observer.ObserveError('errorInValidate');
        asserterror Rec.Validate(Amount, -5);
        Observer.ObserveError('fieldErrorInValidate');
        Rec.Validate(Amount, 3);
        Observer.Observe('okAmount', Format(Rec.Amount));
        Rec.Amount := -1;
        Observer.Observe('assignNoTrigger', Format(Rec.Amount));
        Observer.Expect('errorInValidate|text', 'Amount -1 is not allowed');
        Observer.Expect('errorInValidate|code', 'Dialog');
        Observer.Expect('fieldErrorInValidate|text', 'Amount must not be below -1 in LT ErT Rec Id=''0''.');
        Observer.Expect('fieldErrorInValidate|code', 'NCLCSRTS:TableErrorStr');
        Observer.Expect('okAmount', '3');
        Observer.Expect('assignNoTrigger', '-1');
        Observer.Verify();
    end;
}
