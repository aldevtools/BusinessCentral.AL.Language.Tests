// BC Documentation: https://learn.microsoft.com/dynamics365/business-central/dev-itpro/developer/methods-auto/jsonarray/jsonarray-data-type
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160), self-contained codeunit 74406
// Probe: written against BC 29 (runtime 16); P88; the values are measured later on a local BC 29 service tier.
// Facts: JsonArray index errors, RemoveAt, IndexOf per value type
// BC versions: 29

codeunit 74406 "LT P88 Array Index"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";

    local procedure Txt(A: JsonArray): Text
    var
        R: Text;
    begin
        A.WriteTo(R);
        exit(R);
    end;

    local procedure Three(var A: JsonArray)
    begin
        Clear(A);
        A.Add(1);
        A.Add(2);
        A.Add(3);
    end;

    [Test]
    procedure SetIndexErrors()
    var
        A: JsonArray;
    begin
        Three(A);
        asserterror A.Set(-1, 5);
        Observer.ObserveError('set_minus1');
        asserterror A.Set(3, 5);
        Observer.ObserveError('set_3_of_3');
        asserterror A.Set(2147483647, 5);
        Observer.ObserveError('set_intmax');
        asserterror A.Set(-2147483647, 5);
        Observer.ObserveError('set_intmin');
        Observer.Observe('after_errors', Txt(A));
        A.Set(0, 'first');
        A.Set(2, false);
        Observer.Observe('after_sets', Txt(A));
        Clear(A);
        asserterror A.Set(0, 1);
        Observer.ObserveError('set_0_empty');
        asserterror A.Insert(1, 1);
        Observer.ObserveError('insert_1_empty');
        A.Insert(0, 1);
        Observer.Observe('insert_0_empty', Txt(A));
        Observer.Expect('set_minus1|text', 'Index out of bounds.');
        Observer.Expect('set_minus1|code', 'IndexOutOfBounds');
        Observer.Expect('set_3_of_3|text', 'Index out of bounds.');
        Observer.Expect('set_3_of_3|code', 'IndexOutOfBounds');
        Observer.Expect('set_intmax|text', 'Index out of bounds.');
        Observer.Expect('set_intmax|code', 'IndexOutOfBounds');
        Observer.Expect('set_intmin|text', 'Index out of bounds.');
        Observer.Expect('set_intmin|code', 'IndexOutOfBounds');
        Observer.Expect('after_errors', '[1,2,3]');
        Observer.Expect('after_sets', '["first",2,false]');
        Observer.Expect('set_0_empty|text', 'Index out of bounds.');
        Observer.Expect('set_0_empty|code', 'IndexOutOfBounds');
        Observer.Expect('insert_1_empty|text', 'Index out of bounds.');
        Observer.Expect('insert_1_empty|code', 'IndexOutOfBounds');
        Observer.Expect('insert_0_empty', '[1]');
        Observer.Verify();
    end;

    [Test]
    procedure GetAndRemoveErrors()
    var
        A: JsonArray;
        T: JsonToken;
    begin
        Three(A);
        asserterror A.Get(3, T);
        Observer.ObserveError('get_3_of_3');
        asserterror A.Get(-1, T);
        Observer.ObserveError('get_minus1');
        asserterror A.RemoveAt(3);
        Observer.ObserveError('removeat_3_of_3');
        asserterror A.RemoveAt(-1);
        Observer.ObserveError('removeat_minus1');
        Observer.Observe('removeat_1', Format(A.RemoveAt(1)));
        Observer.Observe('after_removeat', Txt(A));
        A.RemoveAt(0);
        A.RemoveAt(0);
        Observer.Observe('after_all_removed', Txt(A));
        asserterror A.RemoveAt(0);
        Observer.ObserveError('removeat_0_empty');
        Observer.Observe('count_empty', Format(A.Count()));
        Observer.Expect('get_3_of_3|text', 'Index out of bounds.');
        Observer.Expect('get_3_of_3|code', 'IndexOutOfBounds');
        Observer.Expect('get_minus1|text', 'Index out of bounds.');
        Observer.Expect('get_minus1|code', 'IndexOutOfBounds');
        Observer.Expect('removeat_3_of_3|text', 'Index out of bounds.');
        Observer.Expect('removeat_3_of_3|code', 'IndexOutOfBounds');
        Observer.Expect('removeat_minus1|text', 'Index out of bounds.');
        Observer.Expect('removeat_minus1|code', 'IndexOutOfBounds');
        Observer.Expect('removeat_1', 'Yes');
        Observer.Expect('after_removeat', '[1,3]');
        Observer.Expect('after_all_removed', '[]');
        Observer.Expect('removeat_0_empty|text', 'Index out of bounds.');
        Observer.Expect('removeat_0_empty|code', 'IndexOutOfBounds');
        Observer.Expect('count_empty', '0');
        Observer.Verify();
    end;
}
