// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/text/text-data-type
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); self-contained test codeunit 69371
// Facts: the 20 text methods (Contains, EndsWith, IndexOf, IndexOfAny with a list of Char and with a Text, LastIndexOf, PadLeft, PadRight, Remove, Replace, Split with Text, with a list of Char and with a list of Text,
// StartsWith, Substring, ToLower, ToUpper, Trim, TrimEnd, TrimStart) called on a TextConst variable and, for each case, on a Text variable that holds the same text. Every case is observed twice, as "tc <case>" and
// "text <case>", and the two values are the same; the error cases pin the error text.
// BC versions: 27.0 and later

codeunit 56977 "LT T TextConst Metho Substring"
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
    procedure TextConst_Substring()
    var
        Ok: Boolean;
    begin
        Clear(C);
        Clear(D);
        Clear(L);
        Clear(M);
        T := TcHello;
        Observer.Observe('tc from 7', TcHello.Substring(7));
        Observer.Observe('text from 7', T.Substring(7));
        Observer.Observe('tc from 7 count 5', TcHello.Substring(7, 5));
        Observer.Observe('text from 7 count 5', T.Substring(7, 5));
        Observer.Observe('tc from 1 count 0', TcHello.Substring(1, 0));
        Observer.Observe('text from 1 count 0', T.Substring(1, 0));
        Observer.Observe('tc last char', TcHello.Substring(17, 1));
        Observer.Observe('text last char', T.Substring(17, 1));
        Ok := Try25();
        Observer.Observe('tc start 0', Format(Ok) + '|' + GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        Ok := Try26();
        Observer.Observe('text start 0', Format(Ok) + '|' + GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        Ok := Try27();
        Observer.Observe('tc start past end', Format(Ok) + '|' + GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        Ok := Try28();
        Observer.Observe('text start past end', Format(Ok) + '|' + GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        Ok := Try29();
        Observer.Observe('tc start after end', Format(Ok) + '|' + GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        Ok := Try30();
        Observer.Observe('text start after end', Format(Ok) + '|' + GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        Ok := Try31();
        Observer.Observe('tc count past end', Format(Ok) + '|' + GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        Ok := Try32();
        Observer.Observe('text count past end', Format(Ok) + '|' + GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        Ok := Try33();
        Observer.Observe('tc negative count', Format(Ok) + '|' + GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        Ok := Try34();
        Observer.Observe('text negative count', Format(Ok) + '|' + GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        Observer.Expect('tc from 7', 'World Hello');
        Observer.Expect('text from 7', 'World Hello');
        Observer.Expect('tc from 7 count 5', 'World');
        Observer.Expect('text from 7 count 5', 'World');
        Observer.Expect('tc from 1 count 0', '');
        Observer.Expect('text from 1 count 0', '');
        Observer.Expect('tc last char', 'o');
        Observer.Expect('text last char', 'o');
        Observer.Expect('tc start 0', 'No|startIndex (''-1'') must be a non-negative value. (Parameter ''startIndex'')\Actual value was -1.|ArgumentOutOfRange');
        Observer.Expect('text start 0', 'No|startIndex (''-1'') must be a non-negative value. (Parameter ''startIndex'')\Actual value was -1.|ArgumentOutOfRange');
        Observer.Expect('tc start past end', 'No|startIndex cannot be larger than length of string. (Parameter ''startIndex'')|ArgumentOutOfRange');
        Observer.Expect('text start past end', 'No|startIndex cannot be larger than length of string. (Parameter ''startIndex'')|ArgumentOutOfRange');
        Observer.Expect('tc start after end', 'Yes||');
        Observer.Expect('text start after end', 'Yes||');
        Observer.Expect('tc count past end', 'Yes||');
        Observer.Expect('text count past end', 'Yes||');
        Observer.Expect('tc negative count', 'No|length (''-1'') must be a non-negative value. (Parameter ''length'')\Actual value was -1.|ArgumentOutOfRange');
        Observer.Expect('text negative count', 'No|length (''-1'') must be a non-negative value. (Parameter ''length'')\Actual value was -1.|ArgumentOutOfRange');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure Try25()
    begin
        T2 := TcHello.Substring(0);
    end;

    [TryFunction]
    local procedure Try26()
    begin
        T2 := T.Substring(0);
    end;

    [TryFunction]
    local procedure Try27()
    begin
        T2 := TcHello.Substring(100);
    end;

    [TryFunction]
    local procedure Try28()
    begin
        T2 := T.Substring(100);
    end;

    [TryFunction]
    local procedure Try29()
    begin
        T2 := TcHello.Substring(18);
    end;

    [TryFunction]
    local procedure Try30()
    begin
        T2 := T.Substring(18);
    end;

    [TryFunction]
    local procedure Try31()
    begin
        T2 := TcHello.Substring(7, 100);
    end;

    [TryFunction]
    local procedure Try32()
    begin
        T2 := T.Substring(7, 100);
    end;

    [TryFunction]
    local procedure Try33()
    begin
        T2 := TcHello.Substring(7, -1);
    end;

    [TryFunction]
    local procedure Try34()
    begin
        T2 := T.Substring(7, -1);
    end;
}
