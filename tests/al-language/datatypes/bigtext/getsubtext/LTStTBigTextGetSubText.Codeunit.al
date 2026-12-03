// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/bigtext/bigtext-data-type
// Scope: in-scope
// Fixtures used: table 74200, codeunit 69160 "Probe Observer"
// Probe: written against a local BC 29.0.54011.55816 service tier; every literal asserted below is what that tier produced. Other BC versions are checked by the corpus CI matrix.
// BC versions: 29 (27 and 28 by CI)

codeunit 56811 "LT StT BigText GetSubText"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure GetSubTextForms()
    var
        Big: BigText;
        Observer: Codeunit "Probe Observer";
        T: Text;
        N: Integer;
    begin
        Big.AddText('0123456789');
        N := Big.GetSubText(T, 3, 4);
        Observer.Observe('n-3-4', Format(N));
        Observer.Observe('t-3-4', T);
        N := Big.GetSubText(T, 8);
        Observer.Observe('n-8', Format(N));
        Observer.Observe('t-8', T);
        N := Big.GetSubText(T, 8, 100);
        Observer.Observe('n-8-100', Format(N));
        Observer.Observe('t-8-100', T);
        N := Big.GetSubText(T, 1, 0);
        Observer.Observe('n-1-0', Format(N));
        Observer.Observe('t-1-0', T);
        N := Big.GetSubText(T, 10, 1);
        Observer.Observe('n-10-1', Format(N));
        Observer.Observe('t-10-1', T);
        Observer.Expect('n-3-4', '4');
        Observer.Expect('t-3-4', '2345');
        Observer.Expect('n-8', '3');
        Observer.Expect('t-8', '789');
        Observer.Expect('n-8-100', '3');
        Observer.Expect('t-8-100', '789');
        Observer.Expect('n-1-0', '0');
        Observer.Expect('t-1-0', '');
        Observer.Expect('n-10-1', '1');
        Observer.Expect('t-10-1', '9');
        Observer.Verify();
    end;

    [Test]
    procedure GetSubTextErrors()
    var
        Big: BigText;
        Observer: Codeunit "Probe Observer";
        T: Text;
        N: Integer;
    begin
        Big.AddText('0123456789');
        asserterror N := Big.GetSubText(T, 0, 1);
        Observer.ObserveError('pos0');
        N := Big.GetSubText(T, 11, 1);
        Observer.Observe('pos-len-plus-1', 'no error');
        N := Big.GetSubText(T, 20);
        Observer.Observe('pos-20', 'no error');
        asserterror N := Big.GetSubText(T, 1, -1);
        Observer.ObserveError('neg-len');
        asserterror N := Big.GetSubText(T, -3, 1);
        Observer.ObserveError('neg-pos');
        Observer.Expect('pos0|text', 'The value of COPYSTR parameter 2 is outside of the permitted range. The current value is: 0. The permitted range is: from 1 to 2,147,483,647.');
        Observer.Expect('pos0|code', 'OutsidePermittedRange');
        Observer.Expect('pos-len-plus-1', 'no error');
        Observer.Expect('pos-20', 'no error');
        Observer.Expect('neg-len|text', 'The value of COPYSTR parameter 3 is outside of the permitted range. The current value is: -1. The permitted range is: from 0 to 2,147,483,647.');
        Observer.Expect('neg-len|code', 'OutsidePermittedRange');
        Observer.Expect('neg-pos|text', 'The value of COPYSTR parameter 2 is outside of the permitted range. The current value is: -3. The permitted range is: from 1 to 2,147,483,647.');
        Observer.Expect('neg-pos|code', 'OutsidePermittedRange');
        Observer.Verify();
    end;

    [Test]
    procedure GetSubTextPastEnd()
    var
        Big: BigText;
        Observer: Codeunit "Probe Observer";
        T: Text;
        N: Integer;
    begin
        Big.AddText('0123456789');
        T := 'keep';
        N := Big.GetSubText(T, 11, 1);
        Observer.Observe('n-11-1', Format(N));
        Observer.Observe('t-11-1', T);
        T := 'keep';
        N := Big.GetSubText(T, 20);
        Observer.Observe('n-20', Format(N));
        Observer.Observe('t-20', T);
        T := 'keep';
        N := Big.GetSubText(T, 11);
        Observer.Observe('n-11', Format(N));
        Observer.Observe('t-11', T);
        T := 'keep';
        N := Big.GetSubText(T, 10, 5);
        Observer.Observe('n-10-5', Format(N));
        Observer.Observe('t-10-5', T);
        Observer.Expect('n-11-1', '0');
        Observer.Expect('t-11-1', '');
        Observer.Expect('n-20', '0');
        Observer.Expect('t-20', '');
        Observer.Expect('n-11', '0');
        Observer.Expect('t-11', '');
        Observer.Expect('n-10-5', '1');
        Observer.Expect('t-10-5', '9');
        Observer.Verify();
    end;

    [Test]
    procedure GetSubTextOfEmptyBigText()
    var
        Big: BigText;
        Observer: Codeunit "Probe Observer";
        T: Text;
        N: Integer;
    begin
        T := 'keep';
        N := Big.GetSubText(T, 1, 1);
        Observer.Observe('n-1-1', Format(N));
        Observer.Observe('t-1-1', T);
        T := 'keep';
        N := Big.GetSubText(T, 1);
        Observer.Observe('n-1', Format(N));
        Observer.Observe('t-1', T);
        T := 'keep';
        N := Big.GetSubText(T, 5, 2);
        Observer.Observe('n-5-2', Format(N));
        Observer.Observe('t-5-2', T);
        T := 'keep';
        asserterror N := Big.GetSubText(T, 0, 1);
        Observer.ObserveError('pos0');
        Observer.Expect('n-1-1', '0');
        Observer.Expect('t-1-1', '');
        Observer.Expect('n-1', '0');
        Observer.Expect('t-1', '');
        Observer.Expect('n-5-2', '0');
        Observer.Expect('t-5-2', '');
        Observer.Expect('pos0|text', 'The value of COPYSTR parameter 2 is outside of the permitted range. The current value is: 0. The permitted range is: from 1 to 2,147,483,647.');
        Observer.Expect('pos0|code', 'OutsidePermittedRange');
        Observer.Verify();
    end;
}
