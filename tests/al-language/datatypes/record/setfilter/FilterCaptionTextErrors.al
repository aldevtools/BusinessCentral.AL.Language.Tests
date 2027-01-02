// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-setfilter-method
// Scope: in-scope
// Fixtures used: Assert (60021); FilterCaptionTextFixtures.al
// Probe: measured on BC 28.5; every text is what it produced. Other versions by the corpus CI matrix.
// Facts: Record.SetFilter refuses unquoted Word (..) texts and @'..' texts with three different errors.
// BC versions: 27, 28, 29

codeunit 96608 "PKL Filter Text Errors"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Fill: Codeunit "PKL Fill";

    local procedure FilterText(C: Integer; IsOption: Boolean): Text
    var
        P: Text;
        A: Text;
        B: Text;
        D: Text;
    begin
        P := 'Paren (x)';
        if IsOption then begin
            A := '2';
            B := '3';
        end else begin
            A := 'Two Words';
            B := 'Open';
        end;
        D := 'Plain';
        case C of
            1:
                exit(D + '|' + P);
            2:
                exit(P + '|' + D + '|' + A);
            3:
                exit(D + '|' + P + '|' + A);
            4:
                exit(D + '|' + A + '|' + P);
            5:
                exit(P + '|' + D + '|' + A + '|' + B + '|' + D + '|' + A);
            6:
                exit(D + '|' + A + '|' + P + '|' + B + '|' + D + '|' + A);
            7:
                exit(D + '|' + A + '|' + B + '|' + D + '|' + A + '|' + P);
            8:
                exit('Zzz');
            9:
                exit('Zzz (y)');
            10:
                exit('Zzz (y)|Plain');
            11:
                exit('Plain|Zzz (y)');
            12:
                exit('Plain|Zzz');
            13:
                exit('Paren (x)|Zzz');
            14:
                exit('Paren (y)');
            15:
                exit('(x)');
            16:
                exit('Paren(x)');
            17:
                exit('@''zzz(''');
            18:
                exit('@''(*)''');
            19:
                exit('@''(''');
            20:
                exit('@''zzz''');
            21:
                exit('@''zzz (y)''');
            22:
                exit('@''paren (x)''|Plain');
            23:
                exit('Plain|@''paren (x)''');
            24:
                exit('@''paren (x)*''');
            25:
                exit('@''PAREN (X)''');
            26:
                exit('Zzz|Paren (x)');
        end;
    end;

    local procedure FieldName(IsOption: Boolean): Text
    begin
        if IsOption then
            exit('OptC');
        exit('Kind');
    end;

    local procedure Lead(C: Integer; IsOption: Boolean): Text
    begin
        exit(StrSubstNo('The filter "%1" is not valid for the %2 field on the PKL Row table. ', FilterText(C, IsOption), FieldName(IsOption)));
    end;

    local procedure NoParen(C: Integer; IsOption: Boolean): Text
    begin
        exit(Lead(C, IsOption) + 'An error occurred while interpreting the filter: Did not expect ''(''.\\For more information, see https://go.microsoft.com/fwlink/?linkid=2158058.');
    end;

    local procedure NoQuote(C: Integer; IsOption: Boolean): Text
    begin
        exit(Lead(C, IsOption) + 'An single quote ('') is missing.');
    end;

    local procedure NoOption(C: Integer; IsOption: Boolean; Word: Text): Text
    var
        Options: Text;
    begin
        if IsOption then
            Options := 'Plain,Paren (x),A|B,A&B,It''s,A..B,M6, Lead,A=B,A*B,It''s (x),Open(,A?,a@b,12'
        else
            Options := 'Plain,Paren (x),Open(,Close),A&B,A|B,A<B,A>B,A=B,A..B,A*B,A?B,A@B,It''s,A,B,50%, Lead,Trail ,,7,Open,It''s (x),''Q'',Dot.,Two Words,<>x,..x,%1,@x,"Q",A?,a@b,12,A,B*,A,B?,A,@b,1,2,Ext (x),Ext|B';
        exit(Lead(C, IsOption) + '''' + Word + ''' is not an option. The existing options are: ' + Options);
    end;

    local procedure Check(C: Integer; IsOption: Boolean; Expected: Text)
    var
        Row: Record "PKL Row";
    begin
        if IsOption then
            Fill.FillOptions()
        else
            Fill.Fill();
        if IsOption then
            asserterror Row.SetFilter(OptC, FilterText(C, IsOption))
        else
            asserterror Row.SetFilter(Kind, FilterText(C, IsOption));
        Assert.AreEqual(Expected, GetLastErrorText(), 'SetFilter error');
    end;

    // [SCENARIO] Enum field: a later or first term "Word (..)", unknown words, and @'..' texts
    [Test] procedure EnumPlainThenParen()
    begin Check(1, false, NoParen(1, false)); end;

    [Test] procedure EnumParenFirstOfThree()
    begin Check(2, false, NoParen(2, false)); end;

    [Test] procedure EnumParenSecondOfThree()
    begin Check(3, false, NoParen(3, false)); end;

    [Test] procedure EnumParenThirdOfThree()
    begin Check(4, false, NoParen(4, false)); end;

    [Test] procedure EnumParenFirstOfSix()
    begin Check(5, false, NoParen(5, false)); end;

    [Test] procedure EnumParenThirdOfSix()
    begin Check(6, false, NoParen(6, false)); end;

    [Test] procedure EnumParenLastOfSix()
    begin Check(7, false, NoParen(7, false)); end;

    [Test] procedure EnumUnknownWord()
    begin Check(8, false, NoOption(8, false, 'Zzz')); end;

    [Test] procedure EnumUnknownParenWord()
    begin Check(9, false, NoParen(9, false)); end;

    [Test] procedure EnumUnknownParenWordThenPlain()
    begin Check(10, false, NoParen(10, false)); end;

    [Test] procedure EnumPlainThenUnknownParenWord()
    begin Check(11, false, NoOption(11, false, 'Zzz')); end;

    [Test] procedure EnumPlainThenUnknownWord()
    begin Check(12, false, NoOption(12, false, 'Zzz')); end;

    [Test] procedure EnumParenThenUnknownWord()
    begin Check(13, false, NoParen(13, false)); end;

    [Test] procedure EnumOtherParenContent()
    begin Check(14, false, NoParen(14, false)); end;

    [Test] procedure EnumParenOnly()
    begin Check(15, false, NoOption(15, false, 'x')); end;

    [Test] procedure EnumParenWithoutBlank()
    begin Check(16, false, NoParen(16, false)); end;

    [Test] procedure EnumAtQuotedUnknownOpenParen()
    begin Check(17, false, NoQuote(17, false)); end;

    [Test] procedure EnumAtQuotedStarInParens()
    begin Check(18, false, NoQuote(18, false)); end;

    [Test] procedure EnumAtQuotedOpenParen()
    begin Check(19, false, NoQuote(19, false)); end;

    [Test] procedure EnumAtQuotedUnknownWord()
    begin Check(20, false, NoOption(20, false, '@''zzz''')); end;

    [Test] procedure EnumAtQuotedUnknownParen()
    begin Check(21, false, NoQuote(21, false)); end;

    [Test] procedure EnumAtQuotedParenThenPlain()
    begin Check(22, false, NoQuote(22, false)); end;

    [Test] procedure EnumPlainThenAtQuotedParen()
    begin Check(23, false, NoQuote(23, false)); end;

    [Test] procedure EnumAtQuotedParenStar()
    begin Check(24, false, NoParen(24, false)); end;

    [Test] procedure EnumAtQuotedUpperCaseParen()
    begin Check(25, false, NoQuote(25, false)); end;

    [Test] procedure EnumUnknownThenParen()
    begin Check(26, false, NoOption(26, false, 'Zzz')); end;

    // [SCENARIO] Option field: the same texts; a later "Paren (x)" term names the word 'Paren'
    [Test] procedure OptionPlainThenParen()
    begin Check(1, true, NoOption(1, true, 'Paren')); end;

    [Test] procedure OptionParenFirstOfThree()
    begin Check(2, true, NoParen(2, true)); end;

    [Test] procedure OptionParenSecondOfThree()
    begin Check(3, true, NoOption(3, true, 'Paren')); end;

    [Test] procedure OptionParenThirdOfThree()
    begin Check(4, true, NoOption(4, true, 'Paren')); end;

    [Test] procedure OptionParenFirstOfSix()
    begin Check(5, true, NoParen(5, true)); end;

    [Test] procedure OptionParenThirdOfSix()
    begin Check(6, true, NoOption(6, true, 'Paren')); end;

    [Test] procedure OptionParenLastOfSix()
    begin Check(7, true, NoOption(7, true, 'Paren')); end;

    [Test] procedure OptionUnknownWord()
    begin Check(8, true, NoOption(8, true, 'Zzz')); end;

    [Test] procedure OptionUnknownParenWord()
    begin Check(9, true, NoParen(9, true)); end;

    [Test] procedure OptionUnknownParenWordThenPlain()
    begin Check(10, true, NoParen(10, true)); end;

    [Test] procedure OptionPlainThenUnknownParenWord()
    begin Check(11, true, NoOption(11, true, 'Zzz')); end;

    [Test] procedure OptionPlainThenUnknownWord()
    begin Check(12, true, NoOption(12, true, 'Zzz')); end;

    [Test] procedure OptionParenThenUnknownWord()
    begin Check(13, true, NoParen(13, true)); end;

    [Test] procedure OptionOtherParenContent()
    begin Check(14, true, NoParen(14, true)); end;

    [Test] procedure OptionParenOnly()
    begin Check(15, true, NoOption(15, true, 'x')); end;

    [Test] procedure OptionParenWithoutBlank()
    begin Check(16, true, NoParen(16, true)); end;

    [Test] procedure OptionAtQuotedUnknownOpenParen()
    begin Check(17, true, NoQuote(17, true)); end;

    [Test] procedure OptionAtQuotedStarInParens()
    begin Check(18, true, NoQuote(18, true)); end;

    [Test] procedure OptionAtQuotedOpenParen()
    begin Check(19, true, NoQuote(19, true)); end;

    [Test] procedure OptionAtQuotedUnknownWord()
    begin Check(20, true, NoOption(20, true, '@''zzz''')); end;

    [Test] procedure OptionAtQuotedUnknownParen()
    begin Check(21, true, NoQuote(21, true)); end;

    [Test] procedure OptionAtQuotedParenThenPlain()
    begin Check(22, true, NoQuote(22, true)); end;

    [Test] procedure OptionPlainThenAtQuotedParen()
    begin Check(23, true, NoQuote(23, true)); end;

    [Test] procedure OptionAtQuotedParenStar()
    begin Check(24, true, NoParen(24, true)); end;

    [Test] procedure OptionAtQuotedUpperCaseParen()
    begin Check(25, true, NoQuote(25, true)); end;

    [Test] procedure OptionUnknownThenParen()
    begin Check(26, true, NoOption(26, true, 'Zzz')); end;
}
