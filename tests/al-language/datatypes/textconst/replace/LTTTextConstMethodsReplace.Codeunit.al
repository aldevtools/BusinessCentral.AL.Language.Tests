// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/text/text-data-type
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); self-contained test codeunit 69371
// Facts: the 20 text methods (Contains, EndsWith, IndexOf, IndexOfAny with a list of Char and with a Text, LastIndexOf, PadLeft, PadRight, Remove, Replace, Split with Text, with a list of Char and with a list of Text,
// StartsWith, Substring, ToLower, ToUpper, Trim, TrimEnd, TrimStart) called on a TextConst variable and, for each case, on a Text variable that holds the same text. Every case is observed twice, as "tc <case>" and
// "text <case>", and the two values are the same; the error cases pin the error text.
// BC versions: 27.0 and later

codeunit 56975 "LT T TextConst Methods Replace"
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
    procedure TextConst_Replace()
    var
        Ok: Boolean;
    begin
        Clear(C);
        Clear(D);
        Clear(L);
        Clear(M);
        T := TcHello;
        Observer.Observe('tc single match', TcHello.Replace('World', 'There'));
        Observer.Observe('text single match', T.Replace('World', 'There'));
        Observer.Observe('tc repeated match', TcHello.Replace('Hello', 'Bye'));
        Observer.Observe('text repeated match', T.Replace('Hello', 'Bye'));
        Observer.Observe('tc missing', TcHello.Replace('zzz', 'Bye'));
        Observer.Observe('text missing', T.Replace('zzz', 'Bye'));
        Observer.Observe('tc remove by empty', TcHello.Replace('o', ''));
        Observer.Observe('text remove by empty', T.Replace('o', ''));
        Observer.Observe('tc different case', TcHello.Replace('hello', 'Bye'));
        Observer.Observe('text different case', T.Replace('hello', 'Bye'));
        Ok := Try23();
        Observer.Observe('tc empty old value', Format(Ok) + '|' + GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        Ok := Try24();
        Observer.Observe('text empty old value', Format(Ok) + '|' + GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        Observer.Expect('tc single match', 'Hello There Hello');
        Observer.Expect('text single match', 'Hello There Hello');
        Observer.Expect('tc repeated match', 'Bye World Bye');
        Observer.Expect('text repeated match', 'Bye World Bye');
        Observer.Expect('tc missing', 'Hello World Hello');
        Observer.Expect('text missing', 'Hello World Hello');
        Observer.Expect('tc remove by empty', 'Hell Wrld Hell');
        Observer.Expect('text remove by empty', 'Hell Wrld Hell');
        Observer.Expect('tc different case', 'Hello World Hello');
        Observer.Expect('text different case', 'Hello World Hello');
        Observer.Expect('tc empty old value', 'No|The value cannot be an empty string. (Parameter ''oldValue'')|Argument');
        Observer.Expect('text empty old value', 'No|The value cannot be an empty string. (Parameter ''oldValue'')|Argument');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure Try23()
    begin
        T2 := TcHello.Replace('', 'x');
    end;

    [TryFunction]
    local procedure Try24()
    begin
        T2 := T.Replace('', 'x');
    end;
}
