// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/text/text-data-type
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); self-contained codeunit 70000
// Probe: written against a local BC 29.0.54011.55816 service tier; every literal asserted below is what that tier produced. Other BC versions are checked by the corpus CI matrix.
// Text.Contains, StartsWith, EndsWith, IndexOf, LastIndexOf, IndexOfAny on variables and literals.
// BC versions: 29 (27 and 28 by CI)

codeunit 70000 "LT TxA Search 1"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure LastIndexOf_Basic()
    var
        Observer: Codeunit "Probe Observer";
        T: Text;
        E: Text;
    begin
        T := 'abcabcabc';
        Observer.Observe('lio_b', Format(T.LastIndexOf('b')));
        Observer.Observe('lio_abc', Format(T.LastIndexOf('abc')));
        Observer.Observe('lio_cab', Format(T.LastIndexOf('cab')));
        Observer.Observe('lio_missing', Format(T.LastIndexOf('x')));
        Observer.Observe('lio_case', Format(T.LastIndexOf('B')));
        Observer.Observe('lio_empty', Format(T.LastIndexOf('')));
        Observer.Observe('lio_longer', Format(T.LastIndexOf('abcabcabcabc')));
        Observer.Observe('lio_self', Format(T.LastIndexOf(T)));
        Observer.Observe('empty_lio_empty', Format(E.LastIndexOf('')));
        Observer.Observe('empty_lio_a', Format(E.LastIndexOf('a')));
        Observer.Observe('lit_lio', Format('hello'.LastIndexOf('l')));
        Observer.Observe('lit_lio_ll', Format('hello'.LastIndexOf('ll')));
        Observer.Observe('lit_lio_o', Format('hello'.LastIndexOf('o')));
        Observer.Observe('lit_lio_h', Format('hello'.LastIndexOf('h')));
        Observer.Expect('lio_b', '8');
        Observer.Expect('lio_abc', '7');
        Observer.Expect('lio_cab', '6');
        Observer.Expect('lio_missing', '0');
        Observer.Expect('lio_case', '0');
        Observer.Expect('lio_empty', '10');
        Observer.Expect('lio_longer', '0');
        Observer.Expect('lio_self', '1');
        Observer.Expect('empty_lio_empty', '1');
        Observer.Expect('empty_lio_a', '0');
        Observer.Expect('lit_lio', '4');
        Observer.Expect('lit_lio_ll', '3');
        Observer.Expect('lit_lio_o', '5');
        Observer.Expect('lit_lio_h', '1');
        Observer.Verify();
    end;

    [Test]
    procedure LastIndexOf_StartIndex()
    var
        Observer: Codeunit "Probe Observer";
        T: Text;
    begin
        T := 'abcabcabc';
        Observer.Observe('lstart9', Format(T.LastIndexOf('abc', 9)));
        Observer.Observe('lstart8', Format(T.LastIndexOf('abc', 8)));
        Observer.Observe('lstart7', Format(T.LastIndexOf('abc', 7)));
        Observer.Observe('lstart6', Format(T.LastIndexOf('abc', 6)));
        Observer.Observe('lstart3', Format(T.LastIndexOf('abc', 3)));
        Observer.Observe('lstart1', Format(T.LastIndexOf('abc', 1)));
        Observer.Observe('lstart1_a', Format(T.LastIndexOf('a', 1)));
        Observer.Observe('lstart2_a', Format(T.LastIndexOf('a', 2)));
        Observer.Observe('lstart9_empty', Format(T.LastIndexOf('', 9)));
        Observer.Observe('lstart5_empty', Format(T.LastIndexOf('', 5)));
        asserterror Observer.Observe('lstart0', Format(T.LastIndexOf('a', 0)));
        Observer.ObserveError('lstart0_err');
        asserterror Observer.Observe('lstartneg', Format(T.LastIndexOf('a', -1)));
        Observer.ObserveError('lstartneg_err');
        Observer.Observe('lstart10', Format(T.LastIndexOf('a', 10)));
        Observer.Observe('lstart10_err', 'no error');
        asserterror Observer.Observe('lstart100', Format(T.LastIndexOf('a', 100)));
        Observer.ObserveError('lstart100_err');
        Observer.Expect('lstart9', '7');
        Observer.Expect('lstart8', '4');
        Observer.Expect('lstart7', '4');
        Observer.Expect('lstart6', '4');
        Observer.Expect('lstart3', '1');
        Observer.Expect('lstart1', '0');
        Observer.Expect('lstart1_a', '1');
        Observer.Expect('lstart2_a', '1');
        Observer.Expect('lstart9_empty', '10');
        Observer.Expect('lstart5_empty', '6');
        Observer.Expect('lstart0_err|text', 'Index was out of range. Must be non-negative and less than the size of the collection. (Parameter ''startIndex'')');
        Observer.Expect('lstart0_err|code', 'ArgumentOutOfRange');
        Observer.Expect('lstartneg_err|text', 'Index was out of range. Must be non-negative and less than the size of the collection. (Parameter ''startIndex'')');
        Observer.Expect('lstartneg_err|code', 'ArgumentOutOfRange');
        Observer.Expect('lstart10', '7');
        Observer.Expect('lstart10_err', 'no error');
        Observer.Expect('lstart100_err|text', 'Index was out of range. Must be non-negative and less than the size of the collection. (Parameter ''startIndex'')');
        Observer.Expect('lstart100_err|code', 'ArgumentOutOfRange');
        Observer.Verify();
    end;

    [Test]
    procedure LastIndexOf_StartIndex_Empty()
    var
        Observer: Codeunit "Probe Observer";
        E: Text;
    begin
        Observer.Observe('empty_l1', Format(E.LastIndexOf('', 1)));
        Observer.Observe('empty_l1_err', 'no error');
        Observer.Observe('empty_l1_a', Format(E.LastIndexOf('a', 1)));
        Observer.Observe('empty_l1_a_err', 'no error');
        Observer.Observe('empty_l0', Format(E.LastIndexOf('a', 0)));
        Observer.Observe('empty_l0_err', 'no error');
        Observer.Observe('lit_l5', Format('hello'.LastIndexOf('l', 5)));
        Observer.Observe('lit_l3', Format('hello'.LastIndexOf('l', 3)));
        Observer.Observe('lit_l2', Format('hello'.LastIndexOf('l', 2)));
        Observer.Observe('lit_l6', Format('hello'.LastIndexOf('l', 6)));
        Observer.Observe('lit_l6_err', 'no error');
        Observer.Expect('empty_l1', '1');
        Observer.Expect('empty_l1_err', 'no error');
        Observer.Expect('empty_l1_a', '0');
        Observer.Expect('empty_l1_a_err', 'no error');
        Observer.Expect('empty_l0', '0');
        Observer.Expect('empty_l0_err', 'no error');
        Observer.Expect('lit_l5', '4');
        Observer.Expect('lit_l3', '3');
        Observer.Expect('lit_l2', '0');
        Observer.Expect('lit_l6', '4');
        Observer.Expect('lit_l6_err', 'no error');
        Observer.Verify();
    end;
    // Writer PW: docs/probes-needed.md "Values and builtins": Text.LastIndexOf('', 0) on an empty text (LastIndexOf('', 1) is 1 above), and the
    // neighbors: an empty value with start 0 and -1 on an empty and a non-empty text.
    [TryFunction]
    local procedure PwTryLastIndexOf(T: Text; Value: Text; StartIndex: Integer; var Result: Integer)
    begin
        Result := T.LastIndexOf(Value, StartIndex);
    end;

    local procedure PwLastIndexOf(T: Text; Value: Text; StartIndex: Integer): Text
    var
        Result: Integer;
        Outcome: Text;
    begin
        ClearLastError();
        if PwTryLastIndexOf(T, Value, StartIndex, Result) then
            exit(Format(Result));
        Outcome := 'error:' + GetLastErrorText() + '|' + GetLastErrorCode();
        ClearLastError();
        exit(Outcome);
    end;

    [Test]
    procedure PW_LastIndexOf_EmptyValue_StartZero()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('empty_text_empty_value_0', PwLastIndexOf('', '', 0));
        Observer.Observe('empty_text_empty_value_minus1', PwLastIndexOf('', '', -1));
        Observer.Observe('empty_text_empty_value_2', PwLastIndexOf('', '', 2));
        Observer.Observe('hello_empty_value_0', PwLastIndexOf('hello', '', 0));
        Observer.Observe('hello_empty_value_1', PwLastIndexOf('hello', '', 1));
        Observer.Observe('hello_empty_value_5', PwLastIndexOf('hello', '', 5));
        Observer.Observe('hello_empty_value_6', PwLastIndexOf('hello', '', 6));
        Observer.Observe('hello_empty_value_7', PwLastIndexOf('hello', '', 7));
        Observer.Expect('empty_text_empty_value_0', '1');
        Observer.Expect('empty_text_empty_value_minus1', 'error:Index was out of range. Must be non-negative and less than the size of the collection. (Parameter ''startIndex'')|ArgumentOutOfRange');
        Observer.Expect('empty_text_empty_value_2', 'error:Index was out of range. Must be non-negative and less than the size of the collection. (Parameter ''startIndex'')|ArgumentOutOfRange');
        Observer.Expect('hello_empty_value_0', 'error:Index was out of range. Must be non-negative and less than the size of the collection. (Parameter ''startIndex'')|ArgumentOutOfRange');
        Observer.Expect('hello_empty_value_1', '2');
        Observer.Expect('hello_empty_value_5', '6');
        Observer.Expect('hello_empty_value_6', '6');
        Observer.Expect('hello_empty_value_7', 'error:Index was out of range. Must be non-negative and less than the size of the collection. (Parameter ''startIndex'')|ArgumentOutOfRange');
        Observer.Verify();
    end;
}
