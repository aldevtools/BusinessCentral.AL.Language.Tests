// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/text/text-data-type
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); self-contained test codeunit 69371
// Facts: the 20 text methods (Contains, EndsWith, IndexOf, IndexOfAny with a list of Char and with a Text, LastIndexOf, PadLeft, PadRight, Remove, Replace, Split with Text, with a list of Char and with a list of Text,
// StartsWith, Substring, ToLower, ToUpper, Trim, TrimEnd, TrimStart) called on a TextConst variable and, for each case, on a Text variable that holds the same text. Every case is observed twice, as "tc <case>" and
// "text <case>", and the two values are the same; the error cases pin the error text.
// BC versions: 27.0 and later

codeunit 56969 "LT T TextConst Method EndsWith"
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
    procedure TextConst_EndsWith()
    var
        Ok: Boolean;
    begin
        Clear(C);
        Clear(D);
        Clear(L);
        Clear(M);
        T := TcHello;
        Observer.Observe('tc true', Format(TcHello.EndsWith('Hello')));
        Observer.Observe('text true', Format(T.EndsWith('Hello')));
        Observer.Observe('tc false', Format(TcHello.EndsWith('World')));
        Observer.Observe('text false', Format(T.EndsWith('World')));
        Observer.Observe('tc different case', Format(TcHello.EndsWith('hello')));
        Observer.Observe('text different case', Format(T.EndsWith('hello')));
        Observer.Observe('tc empty value', Format(TcHello.EndsWith('')));
        Observer.Observe('text empty value', Format(T.EndsWith('')));
        Observer.Expect('tc true', 'Yes');
        Observer.Expect('text true', 'Yes');
        Observer.Expect('tc false', 'No');
        Observer.Expect('text false', 'No');
        Observer.Expect('tc different case', 'No');
        Observer.Expect('text different case', 'No');
        Observer.Expect('tc empty value', 'Yes');
        Observer.Expect('text empty value', 'Yes');
        Observer.Verify();
    end;
}
