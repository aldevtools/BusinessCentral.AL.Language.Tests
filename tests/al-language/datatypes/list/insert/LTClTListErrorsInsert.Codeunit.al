// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/list/list-data-type
// Scope: in-scope
// Fixtures used: self-contained codeunit 74611
// Probe: written against a local BC 29.0.54011.55816 service tier; every literal asserted below is what that tier produced. Other BC versions are checked by the corpus CI matrix.
// List of [Integer] error paths: Get/Set/Insert/RemoveAt/RemoveRange/GetRange out of range, empty list, error text and code.
// BC versions: 29 (27 and 28 by CI)

codeunit 56233 "LT ClT List Errors Insert"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure Err_SetInsertRange()
    var
        Observer: Codeunit "Probe Observer";
        L: List of [Integer];
    begin
        L.Add(1);
        L.Add(2);
        asserterror L.Set(0, 5);
        Observer.ObserveError('set 0');
        asserterror L.Set(3, 5);
        Observer.ObserveError('set count+1');
        asserterror L.Set(-1, 5);
        Observer.ObserveError('set -1');
        asserterror L.Insert(0, 5);
        Observer.ObserveError('insert 0');
        asserterror L.Insert(4, 5);
        Observer.ObserveError('insert count+2');
        asserterror L.Insert(-1, 5);
        Observer.ObserveError('insert -1');
        Observer.Observe('insert count+1 ok', Format(L.Insert(3, 5)));
        Observer.Observe('count', Format(L.Count()));
        Observer.Expect('set 0|text', 'An invalid argument was passed to a ''List'' data type method.');
        Observer.Expect('set 0|code', 'ArgumentOutOfRange');
        Observer.Expect('set count+1|text', 'An invalid argument was passed to a ''List'' data type method.');
        Observer.Expect('set count+1|code', 'ArgumentOutOfRange');
        Observer.Expect('set -1|text', 'An invalid argument was passed to a ''List'' data type method.');
        Observer.Expect('set -1|code', 'ArgumentOutOfRange');
        Observer.Expect('insert 0|text', 'An invalid argument was passed to a ''List'' data type method.');
        Observer.Expect('insert 0|code', 'ArgumentOutOfRange');
        Observer.Expect('insert count+2|text', 'An invalid argument was passed to a ''List'' data type method.');
        Observer.Expect('insert count+2|code', 'ArgumentOutOfRange');
        Observer.Expect('insert -1|text', 'An invalid argument was passed to a ''List'' data type method.');
        Observer.Expect('insert -1|code', 'ArgumentOutOfRange');
        Observer.Expect('insert count+1 ok', 'Yes');
        Observer.Expect('count', '3');
        Observer.Verify();
    end;
}
