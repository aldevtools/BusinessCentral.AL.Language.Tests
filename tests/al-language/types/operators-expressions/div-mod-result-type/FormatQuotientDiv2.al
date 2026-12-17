// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-operators-and-expressions
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); LT DMR Kind (codeunit 66158)
// Probe: written against local BC 27.5, 28.5 and 29.0 service tiers. The corpus CI matrix confirms.
// BC versions: 27, 28, 29
// Probe for al-runner issue 10643 (review of the result type of div and mod): Format of the quotient D div 2 as the only argument and with (, 0, 9), D a Decimal local variable; the quotients 0, 3, -3, 2147483647, 2147483648, -2147483648, -2147483649, 10^15, and the largest Decimal D (999999999999999.99) and, for 0.5, half of it and the largest D (the quotient overflows).
codeunit 66268 "LT DMR Format Quotient Div2"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure Div2_Q0()
    var
        Observer: Codeunit "Probe Observer";
        D: Decimal;
        Res: Text;
    begin
        D := 0.8;
        Res := Format(D div 2);
        Observer.Observe('r', '[' + Res + ']');
        Observer.Expect('r', '[0]');
        Observer.Verify();
    end;

    [Test]
    procedure Div2_Q0_9()
    var
        Observer: Codeunit "Probe Observer";
        D: Decimal;
        Res: Text;
    begin
        D := 0.8;
        Res := Format(D div 2, 0, 9);
        Observer.Observe('r', '[' + Res + ']');
        Observer.Expect('r', '[0]');
        Observer.Verify();
    end;

    [Test]
    procedure Div2_Q3()
    var
        Observer: Codeunit "Probe Observer";
        D: Decimal;
        Res: Text;
    begin
        D := 6.8;
        Res := Format(D div 2);
        Observer.Observe('r', '[' + Res + ']');
        Observer.Expect('r', '[3]');
        Observer.Verify();
    end;

    [Test]
    procedure Div2_Q3_9()
    var
        Observer: Codeunit "Probe Observer";
        D: Decimal;
        Res: Text;
    begin
        D := 6.8;
        Res := Format(D div 2, 0, 9);
        Observer.Observe('r', '[' + Res + ']');
        Observer.Expect('r', '[3]');
        Observer.Verify();
    end;

    [Test]
    procedure Div2_QNeg3()
    var
        Observer: Codeunit "Probe Observer";
        D: Decimal;
        Res: Text;
    begin
        D := -6.8;
        Res := Format(D div 2);
        Observer.Observe('r', '[' + Res + ']');
        Observer.Expect('r', '[-3]');
        Observer.Verify();
    end;

    [Test]
    procedure Div2_QNeg3_9()
    var
        Observer: Codeunit "Probe Observer";
        D: Decimal;
        Res: Text;
    begin
        D := -6.8;
        Res := Format(D div 2, 0, 9);
        Observer.Observe('r', '[' + Res + ']');
        Observer.Expect('r', '[-3]');
        Observer.Verify();
    end;

    [Test]
    procedure Div2_Q2147483647()
    var
        Observer: Codeunit "Probe Observer";
        D: Decimal;
        Res: Text;
    begin
        D := 4294967294.8;
        Res := Format(D div 2);
        Observer.Observe('r', '[' + Res + ']');
        Observer.Expect('r', '[2,147,483,647]');
        Observer.Verify();
    end;

    [Test]
    procedure Div2_Q2147483647_9()
    var
        Observer: Codeunit "Probe Observer";
        D: Decimal;
        Res: Text;
    begin
        D := 4294967294.8;
        Res := Format(D div 2, 0, 9);
        Observer.Observe('r', '[' + Res + ']');
        Observer.Expect('r', '[2147483647]');
        Observer.Verify();
    end;

    [Test]
    procedure Div2_Q2147483648()
    var
        Observer: Codeunit "Probe Observer";
        D: Decimal;
        Res: Text;
    begin
        D := 4294967296.8;
        Res := Format(D div 2);
        Observer.Observe('r', '[' + Res + ']');
        Observer.Expect('r', '[2,147,483,648]');
        Observer.Verify();
    end;

    [Test]
    procedure Div2_Q2147483648_9()
    var
        Observer: Codeunit "Probe Observer";
        D: Decimal;
        Res: Text;
    begin
        D := 4294967296.8;
        Res := Format(D div 2, 0, 9);
        Observer.Observe('r', '[' + Res + ']');
        Observer.Expect('r', '[2147483648]');
        Observer.Verify();
    end;

    [Test]
    procedure Div2_QNeg2147483648()
    var
        Observer: Codeunit "Probe Observer";
        D: Decimal;
        Res: Text;
    begin
        D := -4294967296.8;
        Res := Format(D div 2);
        Observer.Observe('r', '[' + Res + ']');
        Observer.Expect('r', '[-2,147,483,648]');
        Observer.Verify();
    end;

    [Test]
    procedure Div2_QNeg2147483648_9()
    var
        Observer: Codeunit "Probe Observer";
        D: Decimal;
        Res: Text;
    begin
        D := -4294967296.8;
        Res := Format(D div 2, 0, 9);
        Observer.Observe('r', '[' + Res + ']');
        Observer.Expect('r', '[-2147483648]');
        Observer.Verify();
    end;

    [Test]
    procedure Div2_QNeg2147483649()
    var
        Observer: Codeunit "Probe Observer";
        D: Decimal;
        Res: Text;
    begin
        D := -4294967298.8;
        Res := Format(D div 2);
        Observer.Observe('r', '[' + Res + ']');
        Observer.Expect('r', '[-2,147,483,649]');
        Observer.Verify();
    end;

    [Test]
    procedure Div2_QNeg2147483649_9()
    var
        Observer: Codeunit "Probe Observer";
        D: Decimal;
        Res: Text;
    begin
        D := -4294967298.8;
        Res := Format(D div 2, 0, 9);
        Observer.Observe('r', '[' + Res + ']');
        Observer.Expect('r', '[-2147483649]');
        Observer.Verify();
    end;

    [Test]
    procedure Div2_Q1e15()
    var
        Observer: Codeunit "Probe Observer";
        D: Decimal;
        Res: Text;
    begin
        D := 2000000000000000.8;
        asserterror Res := Format(D div 2);
        Observer.ObserveError('err');
        Observer.Expect('err|text', 'The value of Decimal parameter  is outside of the permitted range. The current value is: 1,000,000,000,000,000. The permitted range is: from -999,999,999,999,999.99 to 999,999,999,999,999.99.');
        Observer.Expect('err|code', 'OutsidePermittedRange');
        Observer.Verify();
    end;

    [Test]
    procedure Div2_Q1e15_9()
    var
        Observer: Codeunit "Probe Observer";
        D: Decimal;
        Res: Text;
    begin
        D := 2000000000000000.8;
        asserterror Res := Format(D div 2, 0, 9);
        Observer.ObserveError('err');
        Observer.Expect('err|text', 'The value of Decimal parameter  is outside of the permitted range. The current value is: 1,000,000,000,000,000. The permitted range is: from -999,999,999,999,999.99 to 999,999,999,999,999.99.');
        Observer.Expect('err|code', 'OutsidePermittedRange');
        Observer.Verify();
    end;

    [Test]
    procedure Div2_Q7p9()
    var
        Observer: Codeunit "Probe Observer";
        D: Decimal;
        Res: Text;
    begin
        D := 7.9;
        Res := Format(D div 2);
        Observer.Observe('r', '[' + Res + ']');
        Observer.Expect('r', '[3]');
        Observer.Verify();
    end;

    [Test]
    procedure Div2_Q7p9_9()
    var
        Observer: Codeunit "Probe Observer";
        D: Decimal;
        Res: Text;
    begin
        D := 7.9;
        Res := Format(D div 2, 0, 9);
        Observer.Observe('r', '[' + Res + ']');
        Observer.Expect('r', '[3]');
        Observer.Verify();
    end;

    [Test]
    procedure Div2_QMaxD()
    var
        Observer: Codeunit "Probe Observer";
        D: Decimal;
        Res: Text;
    begin
        D := 999999999999999.99;
        Res := Format(D div 2);
        Observer.Observe('r', '[' + Res + ']');
        Observer.Expect('r', '[499,999,999,999,999]');
        Observer.Verify();
    end;

    [Test]
    procedure Div2_QMaxD_9()
    var
        Observer: Codeunit "Probe Observer";
        D: Decimal;
        Res: Text;
    begin
        D := 999999999999999.99;
        Res := Format(D div 2, 0, 9);
        Observer.Observe('r', '[' + Res + ']');
        Observer.Expect('r', '[499999999999999]');
        Observer.Verify();
    end;
}
