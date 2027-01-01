// Split from PnC12ClearEvaluate.al (corpus restructure): the tests of this file that belong to objects/table/properties/initvalue.

codeunit 71116 "LT PnC DateFormula Init Test"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure InitValue_DateFormula()
    var
        Observer: Codeunit "Probe Observer";
        T: Record "LT PnC DateFormula Init";
        D: Date;
    begin
        T.DeleteAll();
        T.Init();
        Observer.Observe('df', Format(T.DF));
        Observer.Observe('df2', Format(T.DF2));
        Observer.Observe('df3', Format(T.DF3));
        Observer.Observe('count', Format(T.Qty));
        D := CalcDate(T.DF, DMY2Date(15, 3, 2024));
        Observer.Observe('calc1Y', Format(D, 0, 9));
        D := CalcDate(T.DF2, DMY2Date(15, 3, 2024));
        Observer.Observe('calc1M+CM', Format(D, 0, 9));
        T.Insert();
        T.Get(0);
        Observer.Observe('df.afterGet', Format(T.DF));
        Clear(T);
        Observer.Observe('df.afterClear', Format(T.DF));
        Observer.Observe('count.afterClear', Format(T.Qty));
        Observer.Expect('df', '1Y');
        Observer.Expect('df2', '1M+CM');
        Observer.Expect('df3', '');
        Observer.Expect('count', '7');
        Observer.Expect('calc1Y', '2025-03-15');
        Observer.Expect('calc1M+CM', '2024-04-30');
        Observer.Expect('df.afterGet', '1Y');
        Observer.Expect('df.afterClear', '1Y');
        Observer.Expect('count.afterClear', '7');
        Observer.Verify();
    end;
}
