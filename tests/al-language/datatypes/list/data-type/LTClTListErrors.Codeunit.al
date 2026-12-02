// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/list/list-data-type
// Scope: in-scope
// Fixtures used: self-contained codeunit 74611
// Probe: written against a local BC 29.0.54011.55816 service tier; every literal asserted below is what that tier produced. Other BC versions are checked by the corpus CI matrix.
// List of [Integer] error paths: Get/Set/Insert/RemoveAt/RemoveRange/GetRange out of range, empty list, error text and code.
// BC versions: 29 (27 and 28 by CI)

codeunit 74611 "LT ClT List Errors"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure Err_GetOutOfRange()
    var
        Observer: Codeunit "Probe Observer";
        L: List of [Integer];
        V: Integer;
    begin
        L.Add(1);
        L.Add(2);
        L.Add(3);
        asserterror V := L.Get(0);
        Observer.ObserveError('get 0');
        asserterror V := L.Get(4);
        Observer.ObserveError('get count+1');
        asserterror V := L.Get(-1);
        Observer.ObserveError('get -1');
        asserterror V := L.Get(2147483647);
        Observer.ObserveError('get maxint');
        asserterror V := L.Get(1000);
        Observer.ObserveError('get 1000');
        Observer.Expect('get 0|text', 'An invalid argument was passed to a ''List'' data type method.');
        Observer.Expect('get 0|code', 'ArgumentOutOfRange');
        Observer.Expect('get count+1|text', 'An invalid argument was passed to a ''List'' data type method.');
        Observer.Expect('get count+1|code', 'ArgumentOutOfRange');
        Observer.Expect('get -1|text', 'An invalid argument was passed to a ''List'' data type method.');
        Observer.Expect('get -1|code', 'ArgumentOutOfRange');
        Observer.Expect('get maxint|text', 'An invalid argument was passed to a ''List'' data type method.');
        Observer.Expect('get maxint|code', 'ArgumentOutOfRange');
        Observer.Expect('get 1000|text', 'An invalid argument was passed to a ''List'' data type method.');
        Observer.Expect('get 1000|code', 'ArgumentOutOfRange');
        Observer.Verify();
    end;

    [Test]
    procedure Err_EmptyList()
    var
        Observer: Codeunit "Probe Observer";
        L: List of [Integer];
        V: Integer;
    begin
        asserterror V := L.Get(1);
        Observer.ObserveError('get 1 on empty');
        asserterror L.Set(1, 5);
        Observer.ObserveError('set 1 on empty');
        asserterror L.RemoveAt(1);
        Observer.ObserveError('removeat 1 on empty');
        asserterror L.RemoveRange(1, 1);
        Observer.ObserveError('removerange 1,1 on empty');
        asserterror L := L.GetRange(1, 1);
        Observer.ObserveError('getrange 1,1 on empty');
        Observer.Observe('insert 1 on empty ret', Format(L.Insert(1, 5)));
        Observer.Observe('count after insert', Format(L.Count()));
        Observer.Expect('get 1 on empty|text', 'An invalid argument was passed to a ''List'' data type method.');
        Observer.Expect('get 1 on empty|code', 'ArgumentOutOfRange');
        Observer.Expect('set 1 on empty|text', 'An invalid argument was passed to a ''List'' data type method.');
        Observer.Expect('set 1 on empty|code', 'ArgumentOutOfRange');
        Observer.Expect('removeat 1 on empty|text', 'An invalid argument was passed to a ''List'' data type method.');
        Observer.Expect('removeat 1 on empty|code', 'ArgumentOutOfRange');
        Observer.Expect('removerange 1,1 on empty|text', 'An invalid argument was passed to a ''List'' data type method.');
        Observer.Expect('removerange 1,1 on empty|code', 'Argument');
        Observer.Expect('getrange 1,1 on empty|text', 'An invalid argument was passed to a ''List'' data type method.');
        Observer.Expect('getrange 1,1 on empty|code', 'Argument');
        Observer.Expect('insert 1 on empty ret', 'Yes');
        Observer.Expect('count after insert', '1');
        Observer.Verify();
    end;

    [Test]
    procedure Err_UninitialisedAndTextOverflow()
    var
        Observer: Codeunit "Probe Observer";
        LT: List of [Text[3]];
        LC: List of [Code[3]];
    begin
        asserterror LT.Add('abcdef');
        Observer.ObserveError('af161');
        asserterror Observer.Observe('text[3] add long', LT.Get(1));
        Observer.ObserveError('af163');
        asserterror LC.Add('abcdef');
        Observer.ObserveError('af165');
        asserterror Observer.Observe('code[3] add long', LC.Get(1));
        Observer.ObserveError('af167');
        LC.Add('xy');
        asserterror Observer.Observe('code lowercased', LC.Get(2));
        Observer.ObserveError('af170');
        Observer.Expect('af161|text', 'The length of the string is 6, but it must be less than or equal to 3 characters. Value: abcdef');
        Observer.Expect('af161|code', 'StringLengthExceeded');
        Observer.Expect('af163|text', 'An invalid argument was passed to a ''List'' data type method.');
        Observer.Expect('af163|code', 'ArgumentOutOfRange');
        Observer.Expect('af165|text', 'The length of the string is 6, but it must be less than or equal to 3 characters. Value: abcdef');
        Observer.Expect('af165|code', 'StringLengthExceeded');
        Observer.Expect('af167|text', 'An invalid argument was passed to a ''List'' data type method.');
        Observer.Expect('af167|code', 'ArgumentOutOfRange');
        Observer.Expect('af170|text', 'An invalid argument was passed to a ''List'' data type method.');
        Observer.Expect('af170|code', 'ArgumentOutOfRange');
        Observer.Verify();
    end;
}
