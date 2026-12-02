// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/text/text-data-type
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); self-contained test codeunit 69371
// Facts: the 20 text methods (Contains, EndsWith, IndexOf, IndexOfAny with a list of Char and with a Text, LastIndexOf, PadLeft, PadRight, Remove, Replace, Split with Text, with a list of Char and with a list of Text,
// StartsWith, Substring, ToLower, ToUpper, Trim, TrimEnd, TrimStart) called on a TextConst variable and, for each case, on a Text variable that holds the same text. Every case is observed twice, as "tc <case>" and
// "text <case>", and the two values are the same; the error cases pin the error text.
// BC versions: 27.0 and later

codeunit 56973 "LT T TextConst Method PadRight"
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
    procedure TextConst_PadRight()
    var
        Ok: Boolean;
    begin
        Clear(C);
        Clear(D);
        Clear(L);
        Clear(M);
        T := TcHello;
        Observer.Observe('tc default char', TcHello.PadRight(20));
        Observer.Observe('text default char', T.PadRight(20));
        Observer.Observe('tc given char', TcHello.PadRight(20, '*'));
        Observer.Observe('text given char', T.PadRight(20, '*'));
        Observer.Observe('tc shorter count', TcHello.PadRight(3));
        Observer.Observe('text shorter count', T.PadRight(3));
        Observer.Observe('tc same count', TcHello.PadRight(17, '*'));
        Observer.Observe('text same count', T.PadRight(17, '*'));
        Observer.Observe('tc count 0', TcHello.PadRight(0));
        Observer.Observe('text count 0', T.PadRight(0));
        Ok := Try11();
        Observer.Observe('tc negative count', Format(Ok) + '|' + GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        Ok := Try12();
        Observer.Observe('text negative count', Format(Ok) + '|' + GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        Observer.Expect('tc default char', 'Hello World Hello   ');
        Observer.Expect('text default char', 'Hello World Hello   ');
        Observer.Expect('tc given char', 'Hello World Hello***');
        Observer.Expect('text given char', 'Hello World Hello***');
        Observer.Expect('tc shorter count', 'Hello World Hello');
        Observer.Expect('text shorter count', 'Hello World Hello');
        Observer.Expect('tc same count', 'Hello World Hello');
        Observer.Expect('text same count', 'Hello World Hello');
        Observer.Expect('tc count 0', 'Hello World Hello');
        Observer.Expect('text count 0', 'Hello World Hello');
        Observer.Expect('tc negative count', 'No|totalWidth (''-1'') must be a non-negative value. (Parameter ''totalWidth'')\Actual value was -1.|ArgumentOutOfRange');
        Observer.Expect('text negative count', 'No|totalWidth (''-1'') must be a non-negative value. (Parameter ''totalWidth'')\Actual value was -1.|ArgumentOutOfRange');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure Try11()
    begin
        T2 := TcHello.PadRight(-1);
    end;

    [TryFunction]
    local procedure Try12()
    begin
        T2 := T.PadRight(-1);
    end;
}
