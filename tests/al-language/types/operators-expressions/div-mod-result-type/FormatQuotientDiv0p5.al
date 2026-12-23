// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-operators-and-expressions
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); LT DMR Kind (codeunit 84953)
// Probe: written against local BC 27.5, 28.5 and 29.0 service tiers. The corpus CI matrix confirms.
// BC versions: 27, 28, 29
// Probe for al-runner issue 10643 (review of the result type of div and mod): Format of the quotient D div 0.5 as the only argument and with (, 0, 9), D a Decimal local variable; the quotients 0, 3, -3, 2147483647, 2147483648, -2147483648, -2147483649, 10^15, and the largest Decimal D (999999999999999.99) and, for 0.5, half of it and the largest D (the quotient overflows).
codeunit 66722 "LT DMR Format Quotient Div0p5"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure Div0p5_Q0()
    var
        Observer: Codeunit "Probe Observer";
        D: Decimal;
        Res: Text;
    begin
        D := 0.2;
        Res := Format(D div 0.5);
        Observer.Observe('r', '[' + Res + ']');
        Observer.Expect('r', '[0]');
        Observer.Verify();
    end;

    [Test]
    procedure Div0p5_Q0_9()
    var
        Observer: Codeunit "Probe Observer";
        D: Decimal;
        Res: Text;
    begin
        D := 0.2;
        Res := Format(D div 0.5, 0, 9);
        Observer.Observe('r', '[' + Res + ']');
        Observer.Expect('r', '[0]');
        Observer.Verify();
    end;

    [Test]
    procedure Div0p5_Q3()
    var
        Observer: Codeunit "Probe Observer";
        D: Decimal;
        Res: Text;
    begin
        D := 1.7;
        Res := Format(D div 0.5);
        Observer.Observe('r', '[' + Res + ']');
        Observer.Expect('r', '[3]');
        Observer.Verify();
    end;

    [Test]
    procedure Div0p5_Q3_9()
    var
        Observer: Codeunit "Probe Observer";
        D: Decimal;
        Res: Text;
    begin
        D := 1.7;
        Res := Format(D div 0.5, 0, 9);
        Observer.Observe('r', '[' + Res + ']');
        Observer.Expect('r', '[3]');
        Observer.Verify();
    end;

    [Test]
    procedure Div0p5_QNeg3()
    var
        Observer: Codeunit "Probe Observer";
        D: Decimal;
        Res: Text;
    begin
        D := -1.7;
        Res := Format(D div 0.5);
        Observer.Observe('r', '[' + Res + ']');
        Observer.Expect('r', '[-3]');
        Observer.Verify();
    end;

    [Test]
    procedure Div0p5_QNeg3_9()
    var
        Observer: Codeunit "Probe Observer";
        D: Decimal;
        Res: Text;
    begin
        D := -1.7;
        Res := Format(D div 0.5, 0, 9);
        Observer.Observe('r', '[' + Res + ']');
        Observer.Expect('r', '[-3]');
        Observer.Verify();
    end;

    [Test]
    procedure Div0p5_Q2147483647()
    var
        Observer: Codeunit "Probe Observer";
        D: Decimal;
        Res: Text;
    begin
        D := 1073741823.7;
        Res := Format(D div 0.5);
        Observer.Observe('r', '[' + Res + ']');
        Observer.Expect('r', '[2,147,483,647]');
        Observer.Verify();
    end;

    [Test]
    procedure Div0p5_Q2147483647_9()
    var
        Observer: Codeunit "Probe Observer";
        D: Decimal;
        Res: Text;
    begin
        D := 1073741823.7;
        Res := Format(D div 0.5, 0, 9);
        Observer.Observe('r', '[' + Res + ']');
        Observer.Expect('r', '[2147483647]');
        Observer.Verify();
    end;

    [Test]
    procedure Div0p5_Q2147483648()
    var
        Observer: Codeunit "Probe Observer";
        D: Decimal;
        Res: Text;
    begin
        D := 1073741824.2;
        Res := Format(D div 0.5);
        Observer.Observe('r', '[' + Res + ']');
        Observer.Expect('r', '[2,147,483,648]');
        Observer.Verify();
    end;

    [Test]
    procedure Div0p5_Q2147483648_9()
    var
        Observer: Codeunit "Probe Observer";
        D: Decimal;
        Res: Text;
    begin
        D := 1073741824.2;
        Res := Format(D div 0.5, 0, 9);
        Observer.Observe('r', '[' + Res + ']');
        Observer.Expect('r', '[2147483648]');
        Observer.Verify();
    end;

    [Test]
    procedure Div0p5_QNeg2147483648()
    var
        Observer: Codeunit "Probe Observer";
        D: Decimal;
        Res: Text;
    begin
        D := -1073741824.2;
        Res := Format(D div 0.5);
        Observer.Observe('r', '[' + Res + ']');
        Observer.Expect('r', '[-2,147,483,648]');
        Observer.Verify();
    end;

    [Test]
    procedure Div0p5_QNeg2147483648_9()
    var
        Observer: Codeunit "Probe Observer";
        D: Decimal;
        Res: Text;
    begin
        D := -1073741824.2;
        Res := Format(D div 0.5, 0, 9);
        Observer.Observe('r', '[' + Res + ']');
        Observer.Expect('r', '[-2147483648]');
        Observer.Verify();
    end;

    [Test]
    procedure Div0p5_QNeg2147483649()
    var
        Observer: Codeunit "Probe Observer";
        D: Decimal;
        Res: Text;
    begin
        D := -1073741824.7;
        Res := Format(D div 0.5);
        Observer.Observe('r', '[' + Res + ']');
        Observer.Expect('r', '[-2,147,483,649]');
        Observer.Verify();
    end;

    [Test]
    procedure Div0p5_QNeg2147483649_9()
    var
        Observer: Codeunit "Probe Observer";
        D: Decimal;
        Res: Text;
    begin
        D := -1073741824.7;
        Res := Format(D div 0.5, 0, 9);
        Observer.Observe('r', '[' + Res + ']');
        Observer.Expect('r', '[-2147483649]');
        Observer.Verify();
    end;

    [Test]
    procedure Div0p5_Q1e15()
    var
        Observer: Codeunit "Probe Observer";
        D: Decimal;
        Res: Text;
    begin
        D := 500000000000000.2;
        asserterror Res := Format(D div 0.5);
        Observer.ObserveError('err');
        Observer.Expect('err|text', 'The value of Decimal parameter  is outside of the permitted range. The current value is: 1,000,000,000,000,000. The permitted range is: from -999,999,999,999,999.99 to 999,999,999,999,999.99.');
        Observer.Expect('err|code', 'OutsidePermittedRange');
        Observer.Verify();
    end;

    [Test]
    procedure Div0p5_Q1e15_9()
    var
        Observer: Codeunit "Probe Observer";
        D: Decimal;
        Res: Text;
    begin
        D := 500000000000000.2;
        asserterror Res := Format(D div 0.5, 0, 9);
        Observer.ObserveError('err');
        Observer.Expect('err|text', 'The value of Decimal parameter  is outside of the permitted range. The current value is: 1,000,000,000,000,000. The permitted range is: from -999,999,999,999,999.99 to 999,999,999,999,999.99.');
        Observer.Expect('err|code', 'OutsidePermittedRange');
        Observer.Verify();
    end;

    [Test]
    procedure Div0p5_QHalfMaxD()
    var
        Observer: Codeunit "Probe Observer";
        D: Decimal;
        Res: Text;
    begin
        D := 499999999999999.99;
        Res := Format(D div 0.5);
        Observer.Observe('r', '[' + Res + ']');
        Observer.Expect('r', '[999,999,999,999,999]');
        Observer.Verify();
    end;

    [Test]
    procedure Div0p5_QHalfMaxD_9()
    var
        Observer: Codeunit "Probe Observer";
        D: Decimal;
        Res: Text;
    begin
        D := 499999999999999.99;
        Res := Format(D div 0.5, 0, 9);
        Observer.Observe('r', '[' + Res + ']');
        Observer.Expect('r', '[999999999999999]');
        Observer.Verify();
    end;

    [Test]
    procedure Div0p5_QOverflowMaxD()
    var
        Observer: Codeunit "Probe Observer";
        D: Decimal;
        Res: Text;
    begin
        D := 999999999999999.99;
        asserterror Res := Format(D div 0.5);
        Observer.ObserveError('err');
        Observer.Expect('err|text', 'The value of Decimal parameter  is outside of the permitted range. The current value is: 1,999,999,999,999,999. The permitted range is: from -999,999,999,999,999.99 to 999,999,999,999,999.99.');
        Observer.Expect('err|code', 'OutsidePermittedRange');
        Observer.Verify();
    end;

    [Test]
    procedure Div0p5_QOverflowMaxD_9()
    var
        Observer: Codeunit "Probe Observer";
        D: Decimal;
        Res: Text;
    begin
        D := 999999999999999.99;
        asserterror Res := Format(D div 0.5, 0, 9);
        Observer.ObserveError('err');
        Observer.Expect('err|text', 'The value of Decimal parameter  is outside of the permitted range. The current value is: 1,999,999,999,999,999. The permitted range is: from -999,999,999,999,999.99 to 999,999,999,999,999.99.');
        Observer.Expect('err|code', 'OutsidePermittedRange');
        Observer.Verify();
    end;
}
