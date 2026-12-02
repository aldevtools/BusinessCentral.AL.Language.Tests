// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-data-type
// Scope: in-scope
// Fixtures used: LT RcA tables and seed codeunit in RcAObjects.al, Probe Observer (69160)
// Probe: written against a local BC 29.0.54011.55816 service tier; every literal asserted below is what that tier produced. Other BC versions are checked by the corpus CI matrix.
// BC versions: 29 (27 and 28 by CI)

codeunit 56578 "LT RcA NotFoundErrors Get"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Seed: Codeunit "LT RcA Seed";
        Observer: Codeunit "Probe Observer";

    [Test]
    procedure NotFound_Errors_Get_Key_Shapes()
    var
        CK: Record "LT RcA CodeKey";
        TK: Record "LT RcA TextKey";
        DK: Record "LT RcA DecKey";
        DtK: Record "LT RcA DateKey";
        BK: Record "LT RcA BoolKey";
        OK: Record "LT RcA OptKey";
        EK: Record "LT RcA EnumKey";
        MK: Record "LT RcA Multi";
    begin
        Seed.Keys();
        asserterror CK.Get('nope');
        Observer.ObserveError('code');
        asserterror TK.Get('nope');
        Observer.ObserveError('text');
        asserterror DK.Get(77.7);
        Observer.ObserveError('decimal');
        asserterror DtK.Get(DMY2Date(9, 9, 2029));
        Observer.ObserveError('date');
        BK.DeleteAll();
        asserterror BK.Get(true);
        Observer.ObserveError('boolean');
        OK.DeleteAll();
        asserterror OK.Get(OK.Op::Beta);
        Observer.ObserveError('option');
        EK.DeleteAll();
        asserterror EK.Get(EK.En::Nine);
        Observer.ObserveError('enum');
        asserterror MK.Get('Z', 1, 0D);
        Observer.ObserveError('multi');
        asserterror CK.Get('');
        Observer.ObserveError('blankCode');
        Observer.Expect('code|text', 'The LT RcA CodeKey does not exist. Identification fields and values: Cd=''NOPE''');
        Observer.Expect('code|code', 'DB:RecordNotFound');
        Observer.Expect('text|text', 'The LT RcA TextKey does not exist. Identification fields and values: Tx=''nope''');
        Observer.Expect('text|code', 'DB:RecordNotFound');
        Observer.Expect('decimal|text', 'The LT RcA DecKey does not exist. Identification fields and values: Dc=''77.7''');
        Observer.Expect('decimal|code', 'DB:RecordNotFound');
        Observer.Expect('date|text', 'The LT RcA DateKey does not exist. Identification fields and values: Dt=''09/09/29''');
        Observer.Expect('date|code', 'DB:RecordNotFound');
        Observer.Expect('boolean|text', 'The LT RcA BoolKey does not exist. Identification fields and values: Bl=''Yes''');
        Observer.Expect('boolean|code', 'DB:RecordNotFound');
        Observer.Expect('option|text', 'The LT RcA OptKey does not exist. Identification fields and values: Op=''Beta''');
        Observer.Expect('option|code', 'DB:RecordNotFound');
        Observer.Expect('enum|text', 'The LT RcA EnumKey does not exist. Identification fields and values: En=''Nine''');
        Observer.Expect('enum|code', 'DB:RecordNotFound');
        Observer.Expect('multi|text', 'The LT RcA Multi does not exist. Identification fields and values: A=''Z'',B=''1'',C=''''');
        Observer.Expect('multi|code', 'DB:RecordNotFound');
        Observer.Expect('blankCode|text', 'The LT RcA CodeKey does not exist. Identification fields and values: Cd=''''');
        Observer.Expect('blankCode|code', 'DB:RecordNotFound');
        Observer.Verify();
    end;

    [Test]
    procedure NotFound_Errors_Get_With_Filters_Set()
    var
        R: Record "LT RcA Main";
    begin
        Seed.Main();
        R.SetRange(No, 500);
        Observer.Observe('getIgnoresFilter', Format(R.Get(20)));
        R.SetFilter(Name, 'zzz');
        asserterror R.Get(999);
        Observer.ObserveError('getMissFiltered');
        Observer.Expect('getIgnoresFilter', 'Yes');
        Observer.Expect('getMissFiltered|text', 'The LT RcA Main does not exist. Identification fields and values: No=''999''');
        Observer.Expect('getMissFiltered|code', 'DB:RecordNotFound');
        Observer.Verify();
    end;
}
