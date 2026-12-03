// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/text/text-data-type
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); self-contained test codeunit 69371
// Facts: the 20 text methods (Contains, EndsWith, IndexOf, IndexOfAny with a list of Char and with a Text, LastIndexOf, PadLeft, PadRight, Remove, Replace, Split with Text, with a list of Char and with a list of Text,
// StartsWith, Substring, ToLower, ToUpper, Trim, TrimEnd, TrimStart) called on a TextConst variable and, for each case, on a Text variable that holds the same text. Every case is observed twice, as "tc <case>" and
// "text <case>", and the two values are the same; the error cases pin the error text.
// BC versions: 27.0 and later

codeunit 56971 "LT T TextConst Met LastIndexOf"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        TcHello: TextConst ENU = 'Hello World Hello';
        TcSep: TextConst ENU = 'a,b;c d,,e';
        TcMixed: TextConst ENU = 'MiXed Case 123 ÄÖ';
        TcPad: TextConst ENU = '  padded  ';
        TcChars: TextConst ENU = 'xxabcxx';
        T: Text;
        T2: Text;
        T3: Text;
        I: Integer;
        C: List of [Char];
        D: List of [Char];
        L: List of [Text];
        M: List of [Text];

    [Test]
    procedure TextConst_LastIndexOf()
    var
        Ok: Boolean;
    begin
        Clear(C);
        Clear(D);
        Clear(L);
        Clear(M);
        T := TcHello;
        Observer.Observe('tc found', Format(TcHello.LastIndexOf('o')));
        Observer.Observe('text found', Format(T.LastIndexOf('o')));
        Observer.Observe('tc found with start 17', Format(TcHello.LastIndexOf('o', 17)));
        Observer.Observe('text found with start 17', Format(T.LastIndexOf('o', 17)));
        Observer.Observe('tc found with start 10', Format(TcHello.LastIndexOf('o', 10)));
        Observer.Observe('text found with start 10', Format(T.LastIndexOf('o', 10)));
        Observer.Observe('tc found text', Format(TcHello.LastIndexOf('Hello')));
        Observer.Observe('text found text', Format(T.LastIndexOf('Hello')));
        Observer.Observe('tc missing', Format(TcHello.LastIndexOf('zzz')));
        Observer.Observe('text missing', Format(T.LastIndexOf('zzz')));
        Observer.Observe('tc missing with start 5', Format(TcHello.LastIndexOf('zzz', 5)));
        Observer.Observe('text missing with start 5', Format(T.LastIndexOf('zzz', 5)));
        Ok := Try5();
        Observer.Observe('tc start 0', Format(Ok) + '|' + GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        Ok := Try6();
        Observer.Observe('text start 0', Format(Ok) + '|' + GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        Ok := Try7();
        Observer.Observe('tc start past end', Format(Ok) + '|' + GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        Ok := Try8();
        Observer.Observe('text start past end', Format(Ok) + '|' + GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        Observer.Expect('tc found', '17');
        Observer.Expect('text found', '17');
        Observer.Expect('tc found with start 17', '17');
        Observer.Expect('text found with start 17', '17');
        Observer.Expect('tc found with start 10', '8');
        Observer.Expect('text found with start 10', '8');
        Observer.Expect('tc found text', '13');
        Observer.Expect('text found text', '13');
        Observer.Expect('tc missing', '0');
        Observer.Expect('text missing', '0');
        Observer.Expect('tc missing with start 5', '0');
        Observer.Expect('text missing with start 5', '0');
        Observer.Expect('tc start 0', 'No|Index was out of range. Must be non-negative and less than the size of the collection. (Parameter ''startIndex'')|ArgumentOutOfRange');
        Observer.Expect('text start 0', 'No|Index was out of range. Must be non-negative and less than the size of the collection. (Parameter ''startIndex'')|ArgumentOutOfRange');
        Observer.Expect('tc start past end', 'No|Index was out of range. Must be non-negative and less than the size of the collection. (Parameter ''startIndex'')|ArgumentOutOfRange');
        Observer.Expect('text start past end', 'No|Index was out of range. Must be non-negative and less than the size of the collection. (Parameter ''startIndex'')|ArgumentOutOfRange');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure Try5()
    begin
        I := TcHello.LastIndexOf('o', 0);
    end;

    [TryFunction]
    local procedure Try6()
    begin
        I := T.LastIndexOf('o', 0);
    end;

    [TryFunction]
    local procedure Try7()
    begin
        I := TcHello.LastIndexOf('o', 100);
    end;

    [TryFunction]
    local procedure Try8()
    begin
        I := T.LastIndexOf('o', 100);
    end;
}
