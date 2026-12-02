// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/text/text-data-type
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); self-contained codeunit 70000
// Probe: written against a local BC 29.0.54011.55816 service tier; every literal asserted below is what that tier produced. Other BC versions are checked by the corpus CI matrix.
// Text.Contains, StartsWith, EndsWith, IndexOf, LastIndexOf, IndexOfAny on variables and literals.
// BC versions: 29 (27 and 28 by CI)

codeunit 56963 "LT TxA Search 1 IndexOf"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure IndexOf_Basic()
    var
        Observer: Codeunit "Probe Observer";
        T: Text;
        E: Text;
    begin
        T := 'abcabcabc';
        Observer.Observe('io_b', Format(T.IndexOf('b')));
        Observer.Observe('io_abc', Format(T.IndexOf('abc')));
        Observer.Observe('io_cab', Format(T.IndexOf('cab')));
        Observer.Observe('io_missing', Format(T.IndexOf('x')));
        Observer.Observe('io_case', Format(T.IndexOf('B')));
        Observer.Observe('io_empty', Format(T.IndexOf('')));
        Observer.Observe('io_longer', Format(T.IndexOf('abcabcabcabc')));
        Observer.Observe('io_self', Format(T.IndexOf(T)));
        Observer.Observe('empty_io_empty', Format(E.IndexOf('')));
        Observer.Observe('empty_io_a', Format(E.IndexOf('a')));
        Observer.Observe('lit_io', Format('hello'.IndexOf('l')));
        Observer.Observe('lit_io_ll', Format('hello'.IndexOf('ll')));
        Observer.Observe('lit_io_uml', Format('Straße'.IndexOf('ss')));
        Observer.Observe('lit_io_sz', Format('Straße'.IndexOf('ß')));
        Observer.Expect('io_b', '2');
        Observer.Expect('io_abc', '1');
        Observer.Expect('io_cab', '3');
        Observer.Expect('io_missing', '0');
        Observer.Expect('io_case', '0');
        Observer.Expect('io_empty', '1');
        Observer.Expect('io_longer', '0');
        Observer.Expect('io_self', '1');
        Observer.Expect('empty_io_empty', '1');
        Observer.Expect('empty_io_a', '0');
        Observer.Expect('lit_io', '3');
        Observer.Expect('lit_io_ll', '3');
        Observer.Expect('lit_io_uml', '0');
        Observer.Expect('lit_io_sz', '5');
        Observer.Verify();
    end;

    [Test]
    procedure IndexOf_StartIndex()
    var
        Observer: Codeunit "Probe Observer";
        T: Text;
    begin
        T := 'abcabcabc';
        Observer.Observe('start1', Format(T.IndexOf('abc', 1)));
        Observer.Observe('start2', Format(T.IndexOf('abc', 2)));
        Observer.Observe('start4', Format(T.IndexOf('abc', 4)));
        Observer.Observe('start7', Format(T.IndexOf('abc', 7)));
        Observer.Observe('start8', Format(T.IndexOf('abc', 8)));
        Observer.Observe('start9_c', Format(T.IndexOf('c', 9)));
        Observer.Observe('start9_empty', Format(T.IndexOf('', 9)));
        Observer.Observe('start10_empty', Format(T.IndexOf('', 10)));
        Observer.Observe('start5_empty', Format(T.IndexOf('', 5)));
        Observer.Observe('start3_b', Format(T.IndexOf('b', 3)));
        asserterror Observer.Observe('start0', Format(T.IndexOf('a', 0)));
        Observer.ObserveError('start0_err');
        asserterror Observer.Observe('startneg', Format(T.IndexOf('a', -1)));
        Observer.ObserveError('startneg_err');
        Observer.Observe('start10', Format(T.IndexOf('a', 10)));
        Observer.Observe('start10_err', 'no error');
        asserterror Observer.Observe('start11', Format(T.IndexOf('a', 11)));
        Observer.ObserveError('start11_err');
        asserterror Observer.Observe('start100', Format(T.IndexOf('a', 100)));
        Observer.ObserveError('start100_err');
        Observer.Expect('start1', '1');
        Observer.Expect('start2', '4');
        Observer.Expect('start4', '4');
        Observer.Expect('start7', '7');
        Observer.Expect('start8', '0');
        Observer.Expect('start9_c', '9');
        Observer.Expect('start9_empty', '9');
        Observer.Expect('start10_empty', '10');
        Observer.Expect('start5_empty', '5');
        Observer.Expect('start3_b', '5');
        Observer.Expect('start0_err|text', 'Index was out of range. Must be non-negative and less than or equal to the size of the collection. (Parameter ''startIndex'')');
        Observer.Expect('start0_err|code', 'ArgumentOutOfRange');
        Observer.Expect('startneg_err|text', 'Index was out of range. Must be non-negative and less than or equal to the size of the collection. (Parameter ''startIndex'')');
        Observer.Expect('startneg_err|code', 'ArgumentOutOfRange');
        Observer.Expect('start10', '0');
        Observer.Expect('start10_err', 'no error');
        Observer.Expect('start11_err|text', 'Index was out of range. Must be non-negative and less than or equal to the size of the collection. (Parameter ''startIndex'')');
        Observer.Expect('start11_err|code', 'ArgumentOutOfRange');
        Observer.Expect('start100_err|text', 'Index was out of range. Must be non-negative and less than or equal to the size of the collection. (Parameter ''startIndex'')');
        Observer.Expect('start100_err|code', 'ArgumentOutOfRange');
        Observer.Verify();
    end;

    [Test]
    procedure IndexOf_StartIndex_EmptyAndLiteral()
    var
        Observer: Codeunit "Probe Observer";
        E: Text;
    begin
        Observer.Observe('empty_start1', Format(E.IndexOf('', 1)));
        Observer.Observe('empty_start1_err', 'no error');
        Observer.Observe('empty_start1_a', Format(E.IndexOf('a', 1)));
        Observer.Observe('empty_start1_a_err', 'no error');
        asserterror Observer.Observe('empty_start0', Format(E.IndexOf('a', 0)));
        Observer.ObserveError('empty_start0_err');
        Observer.Observe('lit_start2', Format('hello'.IndexOf('l', 4)));
        Observer.Observe('lit_start_past_match', Format('hello'.IndexOf('h', 2)));
        Observer.Observe('lit_start5', Format('hello'.IndexOf('o', 5)));
        Observer.Observe('lit_start6', Format('hello'.IndexOf('o', 6)));
        Observer.Observe('lit_start6_err', 'no error');
        Observer.Expect('empty_start1', '1');
        Observer.Expect('empty_start1_err', 'no error');
        Observer.Expect('empty_start1_a', '0');
        Observer.Expect('empty_start1_a_err', 'no error');
        Observer.Expect('empty_start0_err|text', 'Index was out of range. Must be non-negative and less than or equal to the size of the collection. (Parameter ''startIndex'')');
        Observer.Expect('empty_start0_err|code', 'ArgumentOutOfRange');
        Observer.Expect('lit_start2', '4');
        Observer.Expect('lit_start_past_match', '0');
        Observer.Expect('lit_start5', '5');
        Observer.Expect('lit_start6', '0');
        Observer.Expect('lit_start6_err', 'no error');
        Observer.Verify();
    end;
}
