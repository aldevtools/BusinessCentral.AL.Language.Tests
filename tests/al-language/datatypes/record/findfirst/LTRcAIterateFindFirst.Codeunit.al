// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-data-type
// Scope: in-scope
// Fixtures used: LT RcA tables and seed codeunit in RcAObjects.al, Probe Observer (69160)
// Probe: written against a local BC 29.0.54011.55816 service tier; every literal asserted below is what that tier produced. Other BC versions are checked by the corpus CI matrix.
// BC versions: 29 (27 and 28 by CI)

codeunit 56581 "LT RcA Iterate FindFirst"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Seed: Codeunit "LT RcA Seed";
        Observer: Codeunit "Probe Observer";

    [Test]
    procedure FindFirst_FindLast_Basic()
    var
        R: Record "LT RcA Main";
    begin
        Seed.Main();
        Observer.Observe('first', Format(R.FindFirst()));
        Observer.Observe('firstNo', Format(R.No));
        Observer.Observe('last', Format(R.FindLast()));
        Observer.Observe('lastNo', Format(R.No));
        R.SetRange(No, 25, 65);
        Observer.Observe('rangeFirst', Format(R.FindFirst()));
        Observer.Observe('rangeFirstNo', Format(R.No));
        Observer.Observe('rangeLast', Format(R.FindLast()));
        Observer.Observe('rangeLastNo', Format(R.No));
        R.SetRange(No, 1000);
        Observer.Observe('noneFirst', Format(R.FindFirst()));
        Observer.Observe('noneLast', Format(R.FindLast()));
        Observer.Observe('noneFirstNo', Format(R.No));
        Observer.Expect('first', 'Yes');
        Observer.Expect('firstNo', '10');
        Observer.Expect('last', 'Yes');
        Observer.Expect('lastNo', '100');
        Observer.Expect('rangeFirst', 'Yes');
        Observer.Expect('rangeFirstNo', '30');
        Observer.Expect('rangeLast', 'Yes');
        Observer.Expect('rangeLastNo', '60');
        Observer.Expect('noneFirst', 'No');
        Observer.Expect('noneLast', 'No');
        Observer.Expect('noneFirstNo', '60');
        Observer.Verify();
    end;

    [Test]
    procedure FindFirst_Empty_Table_Error_Text()
    var
        R: Record "LT RcA Main";
    begin
        R.DeleteAll();
        Observer.Observe('first', Format(R.FindFirst()));
        Observer.Observe('last', Format(R.FindLast()));
        Observer.Observe('set', Format(R.FindSet()));
        Observer.Observe('setUpdate', Format(R.FindSet(true)));
        Observer.Observe('find', Format(R.Find('-')));
        Observer.Observe('count', Format(R.Count()));
        Observer.Observe('isEmpty', Format(R.IsEmpty()));
        Observer.Expect('first', 'No');
        Observer.Expect('last', 'No');
        Observer.Expect('set', 'No');
        Observer.Expect('setUpdate', 'No');
        Observer.Expect('find', 'No');
        Observer.Expect('count', '0');
        Observer.Expect('isEmpty', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure FindFirst_Respects_Key_And_Filter()
    var
        R: Record "LT RcA Main";
    begin
        Seed.Main();
        R.SetCurrentKey(Name);
        Observer.Observe('firstByName', Format(R.FindFirst()));
        Observer.Observe('firstByNameNo', Format(R.No));
        Observer.Observe('firstByNameName', R.Name);
        Observer.Observe('lastByName', Format(R.FindLast()));
        Observer.Observe('lastByNameName', R.Name);
        R.SetCurrentKey(Amt);
        R.Ascending(false);
        Observer.Observe('firstDesc', Format(R.FindFirst()));
        Observer.Observe('firstDescNo', Format(R.No));
        Observer.Observe('lastDesc', Format(R.FindLast()));
        Observer.Observe('lastDescNo', Format(R.No));
        Observer.Expect('firstByName', 'Yes');
        Observer.Expect('firstByNameNo', '100');
        Observer.Expect('firstByNameName', 'N1');
        Observer.Expect('lastByName', 'Yes');
        Observer.Expect('lastByNameName', 'N9');
        Observer.Expect('firstDesc', 'Yes');
        Observer.Expect('firstDescNo', '100');
        Observer.Expect('lastDesc', 'Yes');
        Observer.Expect('lastDescNo', '10');
        Observer.Verify();
    end;
}
