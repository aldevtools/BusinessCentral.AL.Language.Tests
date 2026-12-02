// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/list/list-data-type
// Scope: in-scope
// Fixtures used: self-contained codeunit 74611
// Probe: written against a local BC 29.0.54011.55816 service tier; every literal asserted below is what that tier produced. Other BC versions are checked by the corpus CI matrix.
// List of [Integer] error paths: Get/Set/Insert/RemoveAt/RemoveRange/GetRange out of range, empty list, error text and code.
// BC versions: 29 (27 and 28 by CI)

codeunit 56234 "LT ClT List Errors RemoveRange"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure Err_RemoveRangeBounds()
    var
        Observer: Codeunit "Probe Observer";
        L: List of [Integer];
    begin
        L.Add(1);
        L.Add(2);
        L.Add(3);
        asserterror L.RemoveRange(0, 1);
        Observer.ObserveError('removerange 0,1');
        asserterror L.RemoveRange(4, 1);
        Observer.ObserveError('removerange 4,1');
        asserterror L.RemoveRange(2, 3);
        Observer.ObserveError('removerange 2,3');
        asserterror L.RemoveRange(1, -1);
        Observer.ObserveError('removerange 1,-1');
        asserterror L.RemoveAt(0);
        Observer.ObserveError('removeat 0');
        asserterror L.RemoveAt(4);
        Observer.ObserveError('removeat 4');
        Observer.Observe('count unchanged', Format(L.Count()));
        Observer.Expect('removerange 0,1|text', 'An invalid argument was passed to a ''List'' data type method.');
        Observer.Expect('removerange 0,1|code', 'ArgumentOutOfRange');
        Observer.Expect('removerange 4,1|text', 'An invalid argument was passed to a ''List'' data type method.');
        Observer.Expect('removerange 4,1|code', 'Argument');
        Observer.Expect('removerange 2,3|text', 'An invalid argument was passed to a ''List'' data type method.');
        Observer.Expect('removerange 2,3|code', 'Argument');
        Observer.Expect('removerange 1,-1|text', 'An invalid argument was passed to a ''List'' data type method.');
        Observer.Expect('removerange 1,-1|code', 'ArgumentOutOfRange');
        Observer.Expect('removeat 0|text', 'An invalid argument was passed to a ''List'' data type method.');
        Observer.Expect('removeat 0|code', 'ArgumentOutOfRange');
        Observer.Expect('removeat 4|text', 'An invalid argument was passed to a ''List'' data type method.');
        Observer.Expect('removeat 4|code', 'ArgumentOutOfRange');
        Observer.Expect('count unchanged', '3');
        Observer.Verify();
    end;
}
