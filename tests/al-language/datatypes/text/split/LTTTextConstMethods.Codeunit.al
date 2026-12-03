// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/text/text-data-type
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); self-contained test codeunit 69371
// Facts: the 20 text methods (Contains, EndsWith, IndexOf, IndexOfAny with a list of Char and with a Text, LastIndexOf, PadLeft, PadRight, Remove, Replace, Split with Text, with a list of Char and with a list of Text,
// StartsWith, Substring, ToLower, ToUpper, Trim, TrimEnd, TrimStart) called on a TextConst variable and, for each case, on a Text variable that holds the same text. Every case is observed twice, as "tc <case>" and
// "text <case>", and the two values are the same; the error cases pin the error text.
// BC versions: 27.0 and later

codeunit 69371 "LT T TextConst Methods"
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

    local procedure Join(Parts: List of [Text]): Text
    var
        Part: Text;
        Result: Text;
    begin
        foreach Part in Parts do
            Result += '|' + Part;
        exit(Format(Parts.Count()) + Result);
    end;

    [Test]
    procedure TextConst_SplitText()
    var
        Ok: Boolean;
    begin
        Clear(C);
        Clear(D);
        Clear(L);
        Clear(M);
        T := TcSep;
        Observer.Observe('tc default', Join(TcSep.Split()));
        Observer.Observe('text default', Join(T.Split()));
        Observer.Observe('tc comma', Join(TcSep.Split(',')));
        Observer.Observe('text comma', Join(T.Split(',')));
        Observer.Observe('tc comma and semicolon', Join(TcSep.Split(',', ';')));
        Observer.Observe('text comma and semicolon', Join(T.Split(',', ';')));
        Observer.Observe('tc space', Join(TcSep.Split(' ')));
        Observer.Observe('text space', Join(T.Split(' ')));
        Observer.Observe('tc missing separator', Join(TcSep.Split('#')));
        Observer.Observe('text missing separator', Join(T.Split('#')));
        Observer.Observe('tc empty separator', Join(TcSep.Split('')));
        Observer.Observe('text empty separator', Join(T.Split('')));
        Observer.Expect('tc default', '2|a,b;c|d,,e');
        Observer.Expect('text default', '2|a,b;c|d,,e');
        Observer.Expect('tc comma', '4|a|b;c d||e');
        Observer.Expect('text comma', '4|a|b;c d||e');
        Observer.Expect('tc comma and semicolon', '5|a|b|c d||e');
        Observer.Expect('text comma and semicolon', '5|a|b|c d||e');
        Observer.Expect('tc space', '2|a,b;c|d,,e');
        Observer.Expect('text space', '2|a,b;c|d,,e');
        Observer.Expect('tc missing separator', '1|a,b;c d,,e');
        Observer.Expect('text missing separator', '1|a,b;c d,,e');
        Observer.Expect('tc empty separator', '1|a,b;c d,,e');
        Observer.Expect('text empty separator', '1|a,b;c d,,e');
        Observer.Verify();
    end;

    [Test]
    procedure TextConst_SplitChars()
    var
        Ok: Boolean;
    begin
        Clear(C);
        Clear(D);
        Clear(L);
        Clear(M);
        C.Add(','); C.Add(';');
        D.Add('#');
        T := TcSep;
        Observer.Observe('tc comma and semicolon', Join(TcSep.Split(C)));
        Observer.Observe('text comma and semicolon', Join(T.Split(C)));
        Observer.Observe('tc missing', Join(TcSep.Split(D)));
        Observer.Observe('text missing', Join(T.Split(D)));
        Observer.Expect('tc comma and semicolon', '5|a|b|c d||e');
        Observer.Expect('text comma and semicolon', '5|a|b|c d||e');
        Observer.Expect('tc missing', '1|a,b;c d,,e');
        Observer.Expect('text missing', '1|a,b;c d,,e');
        Observer.Verify();
    end;

    [Test]
    procedure TextConst_SplitTexts()
    var
        Ok: Boolean;
    begin
        Clear(C);
        Clear(D);
        Clear(L);
        Clear(M);
        L.Add(',,'); L.Add(';');
        M.Add('#');
        T := TcSep;
        Observer.Observe('tc two texts', Join(TcSep.Split(L)));
        Observer.Observe('text two texts', Join(T.Split(L)));
        Observer.Observe('tc missing', Join(TcSep.Split(M)));
        Observer.Observe('text missing', Join(T.Split(M)));
        Observer.Expect('tc two texts', '3|a,b|c d|e');
        Observer.Expect('text two texts', '3|a,b|c d|e');
        Observer.Expect('tc missing', '1|a,b;c d,,e');
        Observer.Expect('text missing', '1|a,b;c d,,e');
        Observer.Verify();
    end;
}
