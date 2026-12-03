// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-data-type
// Scope: in-scope
// Fixtures used: LT RcA tables and seed codeunit in RcAObjects.al, Probe Observer (69160)
// Probe: written against a local BC 29.0.54011.55816 service tier; every literal asserted below is what that tier produced. Other BC versions are checked by the corpus CI matrix.
// BC versions: 29 (27 and 28 by CI)

codeunit 71502 "LT RcA NotFoundErrors"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Seed: Codeunit "LT RcA Seed";
        Observer: Codeunit "Probe Observer";

    [Test]
    procedure NotFound_Errors_Main_Table()
    var
        R: Record "LT RcA Main";
    begin
        R.DeleteAll();
        asserterror R.Get(1);
        Observer.ObserveError('getEmpty');
        asserterror R.FindFirst();
        Observer.ObserveError('findFirstEmpty');
        asserterror R.FindLast();
        Observer.ObserveError('findLastEmpty');
        asserterror R.FindSet();
        Observer.ObserveError('findSetEmpty');
        asserterror R.FindSet(true);
        Observer.ObserveError('findSetUpdateEmpty');
        asserterror R.Find('-');
        Observer.ObserveError('findMinusEmpty');
        asserterror R.Find('=');
        Observer.ObserveError('findEqEmpty');
        R.Next();
        Observer.Observe('nextEmpty', 'no error');
        Observer.Expect('getEmpty|text', 'The LT RcA Main does not exist. Identification fields and values: No=''1''');
        Observer.Expect('getEmpty|code', 'DB:RecordNotFound');
        Observer.Expect('findFirstEmpty|text', 'The LT RcA Main table is empty.');
        Observer.Expect('findFirstEmpty|code', 'DB:TableIsEmpty');
        Observer.Expect('findLastEmpty|text', 'The LT RcA Main table is empty.');
        Observer.Expect('findLastEmpty|code', 'DB:TableIsEmpty');
        Observer.Expect('findSetEmpty|text', 'The LT RcA Main table is empty.');
        Observer.Expect('findSetEmpty|code', 'DB:TableIsEmpty');
        Observer.Expect('findSetUpdateEmpty|text', 'The LT RcA Main table is empty.');
        Observer.Expect('findSetUpdateEmpty|code', 'DB:TableIsEmpty');
        Observer.Expect('findMinusEmpty|text', 'The LT RcA Main table is empty.');
        Observer.Expect('findMinusEmpty|code', 'DB:TableIsEmpty');
        Observer.Expect('findEqEmpty|text', 'The LT RcA Main does not exist. Identification fields and values: No=''0''');
        Observer.Expect('findEqEmpty|code', 'DB:RecordNotFound');
        Observer.Expect('nextEmpty', 'no error');
        Observer.Verify();
    end;

    [Test]
    procedure NotFound_Errors_With_Filters()
    var
        R: Record "LT RcA Main";
    begin
        Seed.Main();
        R.SetRange(No, 999);
        asserterror R.FindFirst();
        Observer.ObserveError('findFirstFiltered');
        R.SetRange(No);
        R.SetFilter(Name, 'zzz');
        asserterror R.FindFirst();
        Observer.ObserveError('findFirstTextFilter');
        R.Reset();
        R.SetRange(Cd, 'C1');
        R.SetRange(Flag, true);
        R.SetRange(Dt, DMY2Date(1, 1, 1999));
        asserterror R.FindFirst();
        Observer.ObserveError('findFirstThreeFilters');
        asserterror R.FindLast();
        Observer.ObserveError('findLastFiltered');
        asserterror R.FindSet();
        Observer.ObserveError('findSetFiltered');
        Observer.Expect('findFirstFiltered|text', 'There is no LT RcA Main within the filter.\\Filters: No: 999');
        Observer.Expect('findFirstFiltered|code', 'DB:NothingInsideFilter');
        Observer.Expect('findFirstTextFilter|text', 'There is no LT RcA Main within the filter.\\Filters: Name: zzz');
        Observer.Expect('findFirstTextFilter|code', 'DB:NothingInsideFilter');
        Observer.Expect('findFirstThreeFilters|text', 'There is no LT RcA Main within the filter.\\Filters: Cd: C1, Dt: 01/01/99, Flag: Yes');
        Observer.Expect('findFirstThreeFilters|code', 'DB:NothingInsideFilter');
        Observer.Expect('findLastFiltered|text', 'There is no LT RcA Main within the filter.\\Filters: Cd: C1, Dt: 01/01/99, Flag: Yes');
        Observer.Expect('findLastFiltered|code', 'DB:NothingInsideFilter');
        Observer.Expect('findSetFiltered|text', 'There is no LT RcA Main within the filter.\\Filters: Cd: C1, Dt: 01/01/99, Flag: Yes');
        Observer.Expect('findSetFiltered|code', 'DB:NothingInsideFilter');
        Observer.Verify();
    end;
}
