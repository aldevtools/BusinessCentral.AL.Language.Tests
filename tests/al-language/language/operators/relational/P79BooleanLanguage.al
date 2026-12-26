// Split from P79Boolean.al (corpus restructure): the tests of this file that belong to language/operators/relational.

codeunit 50191 "LT P79 Boolean Convert Lang"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure Boolean_FromVariantAndCompare()
    var
        Observer: Codeunit "Probe Observer";
        V: Variant;
        B: Boolean;
        Big: BigInteger;
    begin
        Big := 1;
        V := Big;
        Observer.Observe('big-var-isbigint', Format(V.IsBigInteger()));
        Observer.Observe('big-var-isbool', Format(V.IsBoolean()));
        V := true;
        Observer.Observe('bool-var-isbool', Format(V.IsBoolean()));
        Observer.Observe('bool-var-isint', Format(V.IsInteger()));
        B := V;
        Observer.Observe('bool-from-var', Format(B));
        V := 1;
        Observer.Observe('int-var-isint', Format(V.IsInteger()));
        Observer.Observe('int-var-isbool', Format(V.IsBoolean()));
        Observer.Expect('big-var-isbigint', 'Yes');
        Observer.Expect('big-var-isbool', 'No');
        Observer.Expect('bool-var-isbool', 'Yes');
        Observer.Expect('bool-var-isint', 'No');
        Observer.Expect('bool-from-var', 'Yes');
        Observer.Expect('int-var-isint', 'Yes');
        Observer.Expect('int-var-isbool', 'No');
        Observer.Verify();
    end;
}
