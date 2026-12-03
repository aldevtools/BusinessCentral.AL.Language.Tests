// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/list/list-data-type
// Scope: in-scope
// Fixtures used: self-contained codeunit 74611
// Probe: written against a local BC 29.0.54011.55816 service tier; every literal asserted below is what that tier produced. Other BC versions are checked by the corpus CI matrix.
// List of [Integer] error paths: Get/Set/Insert/RemoveAt/RemoveRange/GetRange out of range, empty list, error text and code.
// BC versions: 29 (27 and 28 by CI)

codeunit 56232 "LT ClT List Errors GetRange"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure Err_GetRange()
    var
        Observer: Codeunit "Probe Observer";
        L: List of [Integer];
        R: List of [Integer];
    begin
        L.Add(1);
        L.Add(2);
        L.Add(3);
        asserterror R := L.GetRange(0, 1);
        Observer.ObserveError('getrange 0,1');
        asserterror R := L.GetRange(4, 1);
        Observer.ObserveError('getrange 4,1');
        asserterror R := L.GetRange(2, 3);
        Observer.ObserveError('getrange 2,3 too long');
        asserterror R := L.GetRange(1, -1);
        Observer.ObserveError('getrange 1,-1');
        asserterror R := L.GetRange(-1, 1);
        Observer.ObserveError('getrange -1,1');
        asserterror R := L.GetRange(1, 4);
        Observer.ObserveError('getrange 1,4');
        Observer.Expect('getrange 0,1|text', 'An invalid argument was passed to a ''List'' data type method.');
        Observer.Expect('getrange 0,1|code', 'ArgumentOutOfRange');
        Observer.Expect('getrange 4,1|text', 'An invalid argument was passed to a ''List'' data type method.');
        Observer.Expect('getrange 4,1|code', 'Argument');
        Observer.Expect('getrange 2,3 too long|text', 'An invalid argument was passed to a ''List'' data type method.');
        Observer.Expect('getrange 2,3 too long|code', 'Argument');
        Observer.Expect('getrange 1,-1|text', 'An invalid argument was passed to a ''List'' data type method.');
        Observer.Expect('getrange 1,-1|code', 'ArgumentOutOfRange');
        Observer.Expect('getrange -1,1|text', 'An invalid argument was passed to a ''List'' data type method.');
        Observer.Expect('getrange -1,1|code', 'ArgumentOutOfRange');
        Observer.Expect('getrange 1,4|text', 'An invalid argument was passed to a ''List'' data type method.');
        Observer.Expect('getrange 1,4|code', 'Argument');
        Observer.Verify();
    end;

    [Test]
    procedure Err_GetRangeEdge()
    var
        Observer: Codeunit "Probe Observer";
        L: List of [Integer];
        R: List of [Integer];
    begin
        L.Add(1);
        L.Add(2);
        L.Add(3);
        R := L.GetRange(3, 1);
        Observer.Observe('getrange 3,1', Format(R.Count()));
        R := L.GetRange(1, 3);
        Observer.Observe('getrange 1,3', Format(R.Count()));
        R := L.GetRange(2, 0);
        Observer.Observe('getrange 2,0', Format(R.Count()));
        R := L.GetRange(4, 0);
        Observer.Observe('getrange 4,0', 'no error');
        Observer.Expect('getrange 3,1', '1');
        Observer.Expect('getrange 1,3', '3');
        Observer.Expect('getrange 2,0', '0');
        Observer.Expect('getrange 4,0', 'no error');
        Observer.Verify();
    end;
}
