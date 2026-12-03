// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/text/text-data-type
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); self-contained test codeunit 69371
// Facts: the 20 text methods (Contains, EndsWith, IndexOf, IndexOfAny with a list of Char and with a Text, LastIndexOf, PadLeft, PadRight, Remove, Replace, Split with Text, with a list of Char and with a list of Text,
// StartsWith, Substring, ToLower, ToUpper, Trim, TrimEnd, TrimStart) called on a TextConst variable and, for each case, on a Text variable that holds the same text. Every case is observed twice, as "tc <case>" and
// "text <case>", and the two values are the same; the error cases pin the error text.
// BC versions: 27.0 and later

codeunit 56967 "LT T TextConst Meth IndexOfAny"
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
    procedure TextConst_IndexOfAnyChars()
    var
        Ok: Boolean;
    begin
        Clear(C);
        Clear(D);
        Clear(L);
        Clear(M);
        C.Add('W'); C.Add('o');
        D.Add('z'); D.Add('q');
        T := TcHello;
        Observer.Observe('tc found', Format(TcHello.IndexOfAny(C)));
        Observer.Observe('text found', Format(T.IndexOfAny(C)));
        Observer.Observe('tc found from 6', Format(TcHello.IndexOfAny(C, 6)));
        Observer.Observe('text found from 6', Format(T.IndexOfAny(C, 6)));
        Observer.Observe('tc missing', Format(TcHello.IndexOfAny(D)));
        Observer.Observe('text missing', Format(T.IndexOfAny(D)));
        Observer.Observe('tc missing from 3', Format(TcHello.IndexOfAny(D, 3)));
        Observer.Observe('text missing from 3', Format(T.IndexOfAny(D, 3)));
        Observer.Expect('tc found', '5');
        Observer.Expect('text found', '5');
        Observer.Expect('tc found from 6', '7');
        Observer.Expect('text found from 6', '7');
        Observer.Expect('tc missing', '0');
        Observer.Expect('text missing', '0');
        Observer.Expect('tc missing from 3', '0');
        Observer.Expect('text missing from 3', '0');
        Observer.Verify();
    end;

    [Test]
    procedure TextConst_IndexOfAnyText()
    var
        Ok: Boolean;
    begin
        Clear(C);
        Clear(D);
        Clear(L);
        Clear(M);
        T := TcHello;
        Observer.Observe('tc found', Format(TcHello.IndexOfAny('Wo')));
        Observer.Observe('text found', Format(T.IndexOfAny('Wo')));
        Observer.Observe('tc found from 6', Format(TcHello.IndexOfAny('Wo', 6)));
        Observer.Observe('text found from 6', Format(T.IndexOfAny('Wo', 6)));
        Observer.Observe('tc missing', Format(TcHello.IndexOfAny('zq')));
        Observer.Observe('text missing', Format(T.IndexOfAny('zq')));
        Observer.Observe('tc missing from 3', Format(TcHello.IndexOfAny('zq', 3)));
        Observer.Observe('text missing from 3', Format(T.IndexOfAny('zq', 3)));
        Observer.Expect('tc found', '5');
        Observer.Expect('text found', '5');
        Observer.Expect('tc found from 6', '7');
        Observer.Expect('text found from 6', '7');
        Observer.Expect('tc missing', '0');
        Observer.Expect('text missing', '0');
        Observer.Expect('tc missing from 3', '0');
        Observer.Expect('text missing from 3', '0');
        Observer.Verify();
    end;
}
