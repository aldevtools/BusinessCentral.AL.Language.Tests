// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-control-addin-object
// Scope: in-scope
// Fixtures used: page 90230 "LT CQN Card" and its extension (CqnAddinFixtures.al).
// Probe: the error of a control add-in call shows the usercontrol's metadata name, not its declared name: a space or a double
// quote is _, another ASCII character that is no letter, digit or _ is a and its code, a leading digit gets _ in front
// (al-runner issue 12765).
// BC versions: 27, 28, 29

codeunit 90232 "LT CQN Tests"
{
    Subtype = Test;

    [Test]
    procedure CQN_Hyphen()
    var
        TP: TestPage "LT CQN Card";
    begin
        TP.OpenEdit();
        asserterror TP.Hyphen.Invoke();
        Check('CQNa45Ctl');
    end;

    [Test]
    procedure CQN_AsciiPunctuationLow()
    var
        TP: TestPage "LT CQN Card";
    begin
        TP.OpenEdit();
        asserterror TP.AsciiLow.Invoke();
        Check('N1a33a35a36a37a38a39a40a41a42a43a44a45a46a47');
    end;

    [Test]
    procedure CQN_AsciiPunctuationHigh()
    var
        TP: TestPage "LT CQN Card";
    begin
        TP.OpenEdit();
        asserterror TP.AsciiHigh.Invoke();
        Check('N2a58a59a60a61a62a63a64a91a92a93a94_a96a123a124a125a126');
    end;

    [Test]
    procedure CQN_LeadingDigit()
    var
        TP: TestPage "LT CQN Card";
    begin
        TP.OpenEdit();
        asserterror TP.LeadingDigit.Invoke();
        Check('_5N_x');
    end;

    [Test]
    procedure CQN_HyphenOtherCaseShowsDeclaredName()
    var
        TP: TestPage "LT CQN Card";
    begin
        TP.OpenEdit();
        asserterror TP.HyphenOtherCase.Invoke();
        Check('CQNa45Ctl');
    end;

    [Test]
    procedure CQN_Dot()
    var
        TP: TestPage "LT CQN Card";
    begin
        TP.OpenEdit();
        asserterror TP.Dot.Invoke();
        Check('CQNa46Ctl');
    end;

    [Test]
    procedure CQN_Semicolon()
    var
        TP: TestPage "LT CQN Card";
    begin
        TP.OpenEdit();
        asserterror TP.Semicolon.Invoke();
        Check('CQNa59Ctl');
    end;

    [Test]
    procedure CQN_DoubledQuote()
    var
        TP: TestPage "LT CQN Card";
    begin
        TP.OpenEdit();
        asserterror TP.DoubledQuote.Invoke();
        Check('CQN__Q__Ctl');
    end;

    [Test]
    procedure CQN_Punctuation()
    var
        TP: TestPage "LT CQN Card";
    begin
        TP.OpenEdit();
        asserterror TP.Punctuation.Invoke();
        Check('CQN_a40a371a41_a47a38a60xa62');
    end;

    [Test]
    procedure CQN_NonAscii()
    var
        TP: TestPage "LT CQN Card";
    begin
        TP.OpenEdit();
        asserterror TP.NonAscii.Invoke();
        Check('CQN_Ctl_é');
    end;

    [Test]
    procedure CQN_PageExtensionUserControl()
    var
        TP: TestPage "LT CQN Card";
    begin
        TP.OpenEdit();
        asserterror TP.ExtHyphen.Invoke();
        Check('CQNa45Ext_Ctl');
    end;

    [Test]
    procedure CQN_CharacterKinds()
    begin
        CheckArgsCard(11, 'CQNa45Ⅻ', 0);
        CheckArgsCard(12, 'CQNa45काु', 0);
        CheckArgsCard(13, 'CQNa45q̇', 0);
        CheckArgsCard(14, 'CQNa45a55360a56320', 0);
        CheckArgsCard(15, 'CQNa45٣', 0);
        CheckArgsCard(16, '_٣a45CQN', 0);
    end;

    [Test]
    procedure CQN_SymbolsAndNumbers()
    begin
        CheckArgsCard(17, 'CQNa45a178a189a8364a8211a183', 0);
    end;

    [Test]
    procedure CQN_ArgumentProcedureNoParentheses()
    begin
        CheckArgsCard(1, 'CQNa45Ctl', 1);
    end;

    [Test]
    procedure CQN_ArgumentProcedureWithParentheses()
    begin
        CheckArgsCard(2, 'CQNa45Ctl', 1);
    end;

    [Test]
    procedure CQN_ArgumentErrorComesFirst()
    var
        P: Page "LT CQN Args Card";
        Which: Integer;
    begin
        for Which := 3 to 4 do begin
            asserterror P.Call(Which);
#if BC28PLUS
            if GetLastErrorText() <> 'CQN BOOM' then
                Error('call %1 text [%2]', Which, GetLastErrorText());
#endif
        end;
    end;

    local procedure CheckArgsCard(Which: Integer; Control: Text; Evaluations: Integer)
    var
        P: Page "LT CQN Args Card";
        Message: Text;
    begin
        asserterror P.Call(Which);
        Message := GetLastErrorText();
#if BC28PLUS
        if Message <> 'The control add-in on control ' + Control + ' on page LT CQN Args Card has not been instantiated.' then
            Error('call %1 text [%2]', Which, Message);
        if P.Count() <> Evaluations then
            Error('call %1 evaluations %2', Which, P.Count());
#endif
    end;

    local procedure Check(Control: Text)
    var
        Code: Text;
        Message: Text;
    begin
        Code := GetLastErrorCode();
        Message := GetLastErrorText();
#if BC28PLUS
        if (Message <> 'The control add-in on control ' + Control + ' on page LT CQN Card has not been instantiated.') or
           (Code <> 'TestWrapped:DotNetControlAddInNotCreated')
        then
            Error('code [%1] text [%2]', Code, Message);
#endif
    end;
}
