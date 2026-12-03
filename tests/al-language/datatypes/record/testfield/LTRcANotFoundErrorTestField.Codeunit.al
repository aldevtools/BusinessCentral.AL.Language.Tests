// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-data-type
// Scope: in-scope
// Fixtures used: LT RcA tables and seed codeunit in RcAObjects.al, Probe Observer (69160)
// Probe: written against a local BC 29.0.54011.55816 service tier; every literal asserted below is what that tier produced. Other BC versions are checked by the corpus CI matrix.
// BC versions: 29 (27 and 28 by CI)

codeunit 56579 "LT RcA NotFoundError TestField"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Seed: Codeunit "LT RcA Seed";
        Observer: Codeunit "Probe Observer";

    [Test]
    procedure TestField_Read_Related()
    var
        R: Record "LT RcA Main";
    begin
        Seed.Main();
        R.Get(20);
        R.TestField(Name);
        R.TestField(Name, 'N9');
        asserterror R.TestField(Name, 'wrong');
        Observer.ObserveError('wrongValue');
        asserterror R.TestField(Amt, 0);
        Observer.ObserveError('amtNotZero');
        R.Amt := 0;
        asserterror R.TestField(Amt);
        Observer.ObserveError('amtZero');
        R.Tx := '';
        asserterror R.TestField(Tx);
        Observer.ObserveError('txBlank');
        R.Dt := 0D;
        asserterror R.TestField(Dt);
        Observer.ObserveError('dtBlank');
        R.Flag := false;
        asserterror R.TestField(Flag);
        Observer.ObserveError('flagFalse');
        R.Flag := true;
        R.TestField(Flag, true);
        asserterror R.TestField(Flag, false);
        Observer.ObserveError('flagWrongValue');
        R.Opt := R.Opt::Alpha;
        asserterror R.TestField(Opt);
        Observer.ObserveError('optFirst');
        asserterror R.TestField(Opt, R.Opt::Gamma);
        Observer.ObserveError('optWrong');
        R.En := R.En::Zero;
        asserterror R.TestField(En);
        Observer.ObserveError('enumZero');
        asserterror R.TestField(En, R.En::Nine);
        Observer.ObserveError('enumWrong');
        R.Cd := '';
        asserterror R.TestField(Cd);
        Observer.ObserveError('codeBlank');
        asserterror R.TestField(Cd, 'X');
        Observer.ObserveError('codeWrong');
        Observer.Expect('wrongValue|text', 'Name must be equal to ''wrong''  in LT RcA Main: No=20. Current value is ''N9''.');
        Observer.Expect('wrongValue|code', 'TestField');
        Observer.Expect('amtNotZero|text', 'Amt must be equal to ''0''  in LT RcA Main: No=20. Current value is ''3''.');
        Observer.Expect('amtNotZero|code', 'TestField');
        Observer.Expect('amtZero|text', 'Amt must have a value in LT RcA Main: No=20. It cannot be zero or empty.');
        Observer.Expect('amtZero|code', 'TestField');
        Observer.Expect('txBlank|text', 'Tx must have a value in LT RcA Main: No=20. It cannot be zero or empty.');
        Observer.Expect('txBlank|code', 'TestField');
        Observer.Expect('dtBlank|text', 'Dt must have a value in LT RcA Main: No=20. It cannot be zero or empty.');
        Observer.Expect('dtBlank|code', 'TestField');
        Observer.Expect('flagFalse|text', 'Flag must have a value in LT RcA Main: No=20. It cannot be zero or empty.');
        Observer.Expect('flagFalse|code', 'TestField');
        Observer.Expect('flagWrongValue|text', 'Flag must be equal to ''No''  in LT RcA Main: No=20. Current value is ''Yes''.');
        Observer.Expect('flagWrongValue|code', 'TestField');
        Observer.Expect('optFirst|text', 'Opt must not be Alpha in LT RcA Main: No=20');
        Observer.Expect('optFirst|code', 'TestField');
        Observer.Expect('optWrong|text', 'Opt must be equal to ''Gamma''  in LT RcA Main: No=20. Current value is ''Alpha''.');
        Observer.Expect('optWrong|code', 'TestField');
        Observer.Expect('enumZero|text', 'En must not be Zero in LT RcA Main: No=20');
        Observer.Expect('enumZero|code', 'TestField');
        Observer.Expect('enumWrong|text', 'En must be equal to ''Nine''  in LT RcA Main: No=20. Current value is ''Zero''.');
        Observer.Expect('enumWrong|code', 'TestField');
        Observer.Expect('codeBlank|text', 'Cd must have a value in LT RcA Main: No=20. It cannot be zero or empty.');
        Observer.Expect('codeBlank|code', 'TestField');
        Observer.Expect('codeWrong|text', 'Cd must be equal to ''X''  in LT RcA Main: No=20. Current value is ''''.');
        Observer.Expect('codeWrong|code', 'TestField');
        Observer.Verify();
    end;

    [Test]
    procedure TestField_Extra_Overloads()
    var
        R: Record "LT RcA Main";
    begin
        Seed.Main();
        R.Get(20);
        asserterror R.TestField(Name, 'x', ErrorInfo.Create('custom'));
        Observer.ObserveError('errorInfo');
        Observer.Expect('errorInfo|text', 'Name must be equal to ''x''  in LT RcA Main: No=20. Current value is ''N9''.');
        Observer.Expect('errorInfo|code', 'TestField');
        Observer.Verify();
    end;
}
