// Split from Evaluate.al (corpus restructure): the tests of this file that belong to language/operators/relational.

codeunit 50188 "LT DtT Evaluate Lang"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure DateFormula_Assign_Compare()
    var
        Observer: Codeunit "Probe Observer";
        A: DateFormula;
        B: DateFormula;
        C: DateFormula;
    begin
        Evaluate(A, '<1D>');
        Evaluate(B, '<1D>');
        Evaluate(C, '<2D>');
        Observer.Observe('A = B', Format(A = B));
        Observer.Observe('A = C', Format(A = C));
        Observer.Observe('A <> C', Format(A <> C));
        Observer.Observe('format A', Format(A));
        C := A;
        Observer.Observe('assigned', Format(C));
        Observer.Observe('assigned equal', Format(C = A));
        Clear(C);
        Observer.Observe('cleared', Format(C));
        Observer.Observe('cleared length', Format(StrLen(Format(C))));
        Observer.Observe('cleared = empty', Format(C = B));
        Observer.Observe('calcdate on cleared', Format(CalcDate(C, 20240115D), 0, 9));
        Evaluate(A, '<CM>');
        Observer.Observe('CM format', Format(A));
        Observer.Observe('CM calcdate', Format(CalcDate(A, 20240115D), 0, 9));
        Observer.Expect('A = B', 'Yes');
        Observer.Expect('A = C', 'No');
        Observer.Expect('A <> C', 'Yes');
        Observer.Expect('format A', '1D');
        Observer.Expect('assigned', '1D');
        Observer.Expect('assigned equal', 'Yes');
        Observer.Expect('cleared', '');
        Observer.Expect('cleared length', '0');
        Observer.Expect('cleared = empty', 'No');
        Observer.Expect('calcdate on cleared', '2024-01-15');
        Observer.Expect('CM format', 'CM');
        Observer.Expect('CM calcdate', '2024-01-31');
        Observer.Verify();
    end;
}
