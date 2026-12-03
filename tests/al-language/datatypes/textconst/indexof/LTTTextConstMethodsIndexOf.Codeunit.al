// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/text/text-data-type
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); self-contained test codeunit 69371
// Facts: the 20 text methods (Contains, EndsWith, IndexOf, IndexOfAny with a list of Char and with a Text, LastIndexOf, PadLeft, PadRight, Remove, Replace, Split with Text, with a list of Char and with a list of Text,
// StartsWith, Substring, ToLower, ToUpper, Trim, TrimEnd, TrimStart) called on a TextConst variable and, for each case, on a Text variable that holds the same text. Every case is observed twice, as "tc <case>" and
// "text <case>", and the two values are the same; the error cases pin the error text.
// BC versions: 27.0 and later

codeunit 56970 "LT T TextConst Methods IndexOf"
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
    procedure TextConst_IndexOf()
    var
        Ok: Boolean;
    begin
        Clear(C);
        Clear(D);
        Clear(L);
        Clear(M);
        T := TcHello;
        Observer.Observe('tc found', Format(TcHello.IndexOf('o')));
        Observer.Observe('text found', Format(T.IndexOf('o')));
        Observer.Observe('tc found from 6', Format(TcHello.IndexOf('o', 6)));
        Observer.Observe('text found from 6', Format(T.IndexOf('o', 6)));
        Observer.Observe('tc found text from 2', Format(TcHello.IndexOf('Hello', 2)));
        Observer.Observe('text found text from 2', Format(T.IndexOf('Hello', 2)));
        Observer.Observe('tc missing', Format(TcHello.IndexOf('zzz')));
        Observer.Observe('text missing', Format(T.IndexOf('zzz')));
        Observer.Observe('tc missing from 3', Format(TcHello.IndexOf('zzz', 3)));
        Observer.Observe('text missing from 3', Format(T.IndexOf('zzz', 3)));
        Observer.Observe('tc different case', Format(TcHello.IndexOf('world')));
        Observer.Observe('text different case', Format(T.IndexOf('world')));
        Observer.Observe('tc empty value', Format(TcHello.IndexOf('')));
        Observer.Observe('text empty value', Format(T.IndexOf('')));
        Ok := Try1();
        Observer.Observe('tc start 0', Format(Ok) + '|' + GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        Ok := Try2();
        Observer.Observe('text start 0', Format(Ok) + '|' + GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        Ok := Try3();
        Observer.Observe('tc start past end', Format(Ok) + '|' + GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        Ok := Try4();
        Observer.Observe('text start past end', Format(Ok) + '|' + GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        Observer.Expect('tc found', '5');
        Observer.Expect('text found', '5');
        Observer.Expect('tc found from 6', '8');
        Observer.Expect('text found from 6', '8');
        Observer.Expect('tc found text from 2', '13');
        Observer.Expect('text found text from 2', '13');
        Observer.Expect('tc missing', '0');
        Observer.Expect('text missing', '0');
        Observer.Expect('tc missing from 3', '0');
        Observer.Expect('text missing from 3', '0');
        Observer.Expect('tc different case', '0');
        Observer.Expect('text different case', '0');
        Observer.Expect('tc empty value', '1');
        Observer.Expect('text empty value', '1');
        Observer.Expect('tc start 0', 'No|Index was out of range. Must be non-negative and less than or equal to the size of the collection. (Parameter ''startIndex'')|ArgumentOutOfRange');
        Observer.Expect('text start 0', 'No|Index was out of range. Must be non-negative and less than or equal to the size of the collection. (Parameter ''startIndex'')|ArgumentOutOfRange');
        Observer.Expect('tc start past end', 'No|Index was out of range. Must be non-negative and less than or equal to the size of the collection. (Parameter ''startIndex'')|ArgumentOutOfRange');
        Observer.Expect('text start past end', 'No|Index was out of range. Must be non-negative and less than or equal to the size of the collection. (Parameter ''startIndex'')|ArgumentOutOfRange');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure Try1()
    begin
        I := TcHello.IndexOf('o', 0);
    end;

    [TryFunction]
    local procedure Try2()
    begin
        I := T.IndexOf('o', 0);
    end;

    [TryFunction]
    local procedure Try3()
    begin
        I := TcHello.IndexOf('o', 100);
    end;

    [TryFunction]
    local procedure Try4()
    begin
        I := T.IndexOf('o', 100);
    end;
}
