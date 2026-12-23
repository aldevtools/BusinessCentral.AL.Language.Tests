// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-operators-and-expressions
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); LT DMR Kind (codeunit 84953)
// Probe: written against local BC 27.5, 28.5 and 29.0 service tiers. The corpus CI matrix confirms.
// BC versions: 27, 28, 29
// Probe for al-runner issue 10643 (review of the result type of div and mod): Format of a quotient of two Decimal literals, as the only argument and with (, 0, 9).
codeunit 66724 "LT DMR Format Quotient Lit"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure Lit7p9()
    var
        Observer: Codeunit "Probe Observer";
        Res: Text;
    begin
        Res := Format(7.9 div 2);
        Observer.Observe('r', '[' + Res + ']');
        Observer.Expect('r', '[3]');
        Observer.Verify();
    end;

    [Test]
    procedure Lit7p9_9()
    var
        Observer: Codeunit "Probe Observer";
        Res: Text;
    begin
        Res := Format(7.9 div 2, 0, 9);
        Observer.Observe('r', '[' + Res + ']');
        Observer.Expect('r', '[3]');
        Observer.Verify();
    end;

    [Test]
    procedure LitNeg7p9()
    var
        Observer: Codeunit "Probe Observer";
        Res: Text;
    begin
        Res := Format(-7.9 div 2);
        Observer.Observe('r', '[' + Res + ']');
        Observer.Expect('r', '[-3]');
        Observer.Verify();
    end;

    [Test]
    procedure LitNeg7p9_9()
    var
        Observer: Codeunit "Probe Observer";
        Res: Text;
    begin
        Res := Format(-7.9 div 2, 0, 9);
        Observer.Observe('r', '[' + Res + ']');
        Observer.Expect('r', '[-3]');
        Observer.Verify();
    end;

    [Test]
    procedure Lit6e9()
    var
        Observer: Codeunit "Probe Observer";
        Res: Text;
    begin
        Res := Format(6000000000.0 div 2);
        Observer.Observe('r', '[' + Res + ']');
        Observer.Expect('r', '[3,000,000,000]');
        Observer.Verify();
    end;

    [Test]
    procedure Lit6e9_9()
    var
        Observer: Codeunit "Probe Observer";
        Res: Text;
    begin
        Res := Format(6000000000.0 div 2, 0, 9);
        Observer.Observe('r', '[' + Res + ']');
        Observer.Expect('r', '[3000000000]');
        Observer.Verify();
    end;
}
