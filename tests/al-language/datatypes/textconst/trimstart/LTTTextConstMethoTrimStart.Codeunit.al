// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/text/text-data-type
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); self-contained test codeunit 69371
// Facts: the 20 text methods (Contains, EndsWith, IndexOf, IndexOfAny with a list of Char and with a Text, LastIndexOf, PadLeft, PadRight, Remove, Replace, Split with Text, with a list of Char and with a list of Text,
// StartsWith, Substring, ToLower, ToUpper, Trim, TrimEnd, TrimStart) called on a TextConst variable and, for each case, on a Text variable that holds the same text. Every case is observed twice, as "tc <case>" and
// "text <case>", and the two values are the same; the error cases pin the error text.
// BC versions: 27.0 and later

codeunit 56982 "LT T TextConst Metho TrimStart"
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
    procedure TextConst_TrimStart()
    var
        Ok: Boolean;
    begin
        T3 := TcPad;
        Clear(C);
        Clear(D);
        Clear(L);
        Clear(M);
        T := TcChars;
        Observer.Observe('tc default', '[' + TcChars.TrimStart() + ']');
        Observer.Observe('text default', '[' + T.TrimStart() + ']');
        Observer.Observe('tc given chars', '[' + TcChars.TrimStart('x') + ']');
        Observer.Observe('text given chars', '[' + T.TrimStart('x') + ']');
        Observer.Observe('tc several chars', '[' + TcChars.TrimStart('ax') + ']');
        Observer.Observe('text several chars', '[' + T.TrimStart('ax') + ']');
        Observer.Observe('tc char not at start', '[' + TcChars.TrimStart('c') + ']');
        Observer.Observe('text char not at start', '[' + T.TrimStart('c') + ']');
        Observer.Observe('tc padded default', '[' + TcPad.TrimStart() + ']');
        Observer.Observe('text padded default', '[' + T3.TrimStart() + ']');
        Observer.Expect('tc default', '[xxabcxx]');
        Observer.Expect('text default', '[xxabcxx]');
        Observer.Expect('tc given chars', '[abcxx]');
        Observer.Expect('text given chars', '[abcxx]');
        Observer.Expect('tc several chars', '[bcxx]');
        Observer.Expect('text several chars', '[bcxx]');
        Observer.Expect('tc char not at start', '[xxabcxx]');
        Observer.Expect('text char not at start', '[xxabcxx]');
        Observer.Expect('tc padded default', '[padded  ]');
        Observer.Expect('text padded default', '[padded  ]');
        Observer.Verify();
    end;
}
