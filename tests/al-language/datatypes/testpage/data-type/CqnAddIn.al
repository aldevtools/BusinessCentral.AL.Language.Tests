// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-control-addin-object
// Scope: in-scope
// Fixtures used: page 90230 "LT CQN Card" and its extension (CqnAddinFixtures.al).
// Probe: the error of a control add-in call shows the usercontrol's declared name, whatever characters the quoted name has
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
        Check('CQN-Ctl');
    end;

    [Test]
    procedure CQN_HyphenOtherCaseShowsDeclaredName()
    var
        TP: TestPage "LT CQN Card";
    begin
        TP.OpenEdit();
        asserterror TP.HyphenOtherCase.Invoke();
        Check('CQN-Ctl');
    end;

    [Test]
    procedure CQN_Dot()
    var
        TP: TestPage "LT CQN Card";
    begin
        TP.OpenEdit();
        asserterror TP.Dot.Invoke();
        Check('CQN.Ctl');
    end;

    [Test]
    procedure CQN_Semicolon()
    var
        TP: TestPage "LT CQN Card";
    begin
        TP.OpenEdit();
        asserterror TP.Semicolon.Invoke();
        Check('CQN;Ctl');
    end;

    [Test]
    procedure CQN_DoubledQuote()
    var
        TP: TestPage "LT CQN Card";
    begin
        TP.OpenEdit();
        asserterror TP.DoubledQuote.Invoke();
        Check('CQN "Q" Ctl');
    end;

    [Test]
    procedure CQN_Punctuation()
    var
        TP: TestPage "LT CQN Card";
    begin
        TP.OpenEdit();
        asserterror TP.Punctuation.Invoke();
        Check('CQN (%1) /&<x>');
    end;

    [Test]
    procedure CQN_NonAscii()
    var
        TP: TestPage "LT CQN Card";
    begin
        TP.OpenEdit();
        asserterror TP.NonAscii.Invoke();
        Check('CQN Ctl é');
    end;

    [Test]
    procedure CQN_PageExtensionUserControl()
    var
        TP: TestPage "LT CQN Card";
    begin
        TP.OpenEdit();
        asserterror TP.ExtHyphen.Invoke();
        Check('CQN-Ext Ctl');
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
