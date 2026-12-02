// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/text/text-data-type
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); self-contained test codeunit 69371
// Facts: the 20 text methods (Contains, EndsWith, IndexOf, IndexOfAny with a list of Char and with a Text, LastIndexOf, PadLeft, PadRight, Remove, Replace, Split with Text, with a list of Char and with a list of Text,
// StartsWith, Substring, ToLower, ToUpper, Trim, TrimEnd, TrimStart) called on a TextConst variable and, for each case, on a Text variable that holds the same text. Every case is observed twice, as "tc <case>" and
// "text <case>", and the two values are the same; the error cases pin the error text.
// BC versions: 27.0 and later

codeunit 56974 "LT T TextConst Methods Remove"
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
    procedure TextConst_Remove()
    var
        Ok: Boolean;
    begin
        Clear(C);
        Clear(D);
        Clear(L);
        Clear(M);
        T := TcHello;
        Observer.Observe('tc from 7', TcHello.Remove(7));
        Observer.Observe('text from 7', T.Remove(7));
        Observer.Observe('tc from 7 count 6', TcHello.Remove(7, 6));
        Observer.Observe('text from 7 count 6', T.Remove(7, 6));
        Observer.Observe('tc from 1 count 0', TcHello.Remove(1, 0));
        Observer.Observe('text from 1 count 0', T.Remove(1, 0));
        Observer.Observe('tc last char', TcHello.Remove(17, 1));
        Observer.Observe('text last char', T.Remove(17, 1));
        Ok := Try13();
        Observer.Observe('tc start 0', Format(Ok) + '|' + GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        Ok := Try14();
        Observer.Observe('text start 0', Format(Ok) + '|' + GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        Ok := Try15();
        Observer.Observe('tc start past end', Format(Ok) + '|' + GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        Ok := Try16();
        Observer.Observe('text start past end', Format(Ok) + '|' + GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        Ok := Try17();
        Observer.Observe('tc start after end', Format(Ok) + '|' + GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        Ok := Try18();
        Observer.Observe('text start after end', Format(Ok) + '|' + GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        Ok := Try19();
        Observer.Observe('tc count past end', Format(Ok) + '|' + GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        Ok := Try20();
        Observer.Observe('text count past end', Format(Ok) + '|' + GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        Ok := Try21();
        Observer.Observe('tc negative count', Format(Ok) + '|' + GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        Ok := Try22();
        Observer.Observe('text negative count', Format(Ok) + '|' + GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        Observer.Expect('tc from 7', 'Hello ');
        Observer.Expect('text from 7', 'Hello ');
        Observer.Expect('tc from 7 count 6', 'Hello Hello');
        Observer.Expect('text from 7 count 6', 'Hello Hello');
        Observer.Expect('tc from 1 count 0', 'Hello World Hello');
        Observer.Expect('text from 1 count 0', 'Hello World Hello');
        Observer.Expect('tc last char', 'Hello World Hell');
        Observer.Expect('text last char', 'Hello World Hell');
        Observer.Expect('tc start 0', 'No|StartIndex cannot be less than 1. (Parameter ''startIndex'')|ArgumentOutOfRange');
        Observer.Expect('text start 0', 'No|StartIndex cannot be less than 1. (Parameter ''startIndex'')|ArgumentOutOfRange');
        Observer.Expect('tc start past end', 'No|startIndex cannot be larger than length of string. (Parameter ''startIndex'')|ArgumentOutOfRange');
        Observer.Expect('text start past end', 'No|startIndex cannot be larger than length of string. (Parameter ''startIndex'')|ArgumentOutOfRange');
        Observer.Expect('tc start after end', 'Yes||');
        Observer.Expect('text start after end', 'Yes||');
        Observer.Expect('tc count past end', 'No|count (''100'') must be less than or equal to ''11''. (Parameter ''count'')\Actual value was 100.|ArgumentOutOfRange');
        Observer.Expect('text count past end', 'No|count (''100'') must be less than or equal to ''11''. (Parameter ''count'')\Actual value was 100.|ArgumentOutOfRange');
        Observer.Expect('tc negative count', 'No|count (''-1'') must be a non-negative value. (Parameter ''count'')\Actual value was -1.|ArgumentOutOfRange');
        Observer.Expect('text negative count', 'No|count (''-1'') must be a non-negative value. (Parameter ''count'')\Actual value was -1.|ArgumentOutOfRange');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure Try13()
    begin
        T2 := TcHello.Remove(0);
    end;

    [TryFunction]
    local procedure Try14()
    begin
        T2 := T.Remove(0);
    end;

    [TryFunction]
    local procedure Try15()
    begin
        T2 := TcHello.Remove(100);
    end;

    [TryFunction]
    local procedure Try16()
    begin
        T2 := T.Remove(100);
    end;

    [TryFunction]
    local procedure Try17()
    begin
        T2 := TcHello.Remove(18);
    end;

    [TryFunction]
    local procedure Try18()
    begin
        T2 := T.Remove(18);
    end;

    [TryFunction]
    local procedure Try19()
    begin
        T2 := TcHello.Remove(7, 100);
    end;

    [TryFunction]
    local procedure Try20()
    begin
        T2 := T.Remove(7, 100);
    end;

    [TryFunction]
    local procedure Try21()
    begin
        T2 := TcHello.Remove(7, -1);
    end;

    [TryFunction]
    local procedure Try22()
    begin
        T2 := T.Remove(7, -1);
    end;
}
