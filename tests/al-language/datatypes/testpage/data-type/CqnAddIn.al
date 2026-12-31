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
