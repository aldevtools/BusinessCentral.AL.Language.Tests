// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-operators-and-expressions
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); LT DMR Kind (codeunit 50400)
// Probe: written against local BC 27.5, 28.5 and 29.0 service tiers. The corpus CI matrix confirms.
// BC versions: 27, 28, 29
// Probe for al-runner issue 10643 (review of the result type of div and mod): a Decimal local variable (3.0, 0, 3.4, 3.5, 2.5, 3.6, -3.5 and 3000000000.0) as the argument of an Integer parameter of Format (the length, the standard number and the length with a format string); the result text in brackets, or the error text and code.
// A Decimal with a fraction raises ConversionCast at the parameter (no rounding); a whole Decimal converts. See ArgVariantFormat.al for a Variant.
codeunit 66258 "LT DMR Arg Dec Format"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure FormatLen_D3p0()
    var
        Observer: Codeunit "Probe Observer";
        D: Decimal;
        Res: Text;
    begin
        D := 3.0;
        Res := Format(5, D);
        Observer.Observe('r', '[' + Res + ']');
        Observer.Expect('r', '[  5]');
        Observer.Verify();
    end;

    [Test]
    procedure FormatLen_D0()
    var
        Observer: Codeunit "Probe Observer";
        D: Decimal;
        Res: Text;
    begin
        D := 0;
        Res := Format(5, D);
        Observer.Observe('r', '[' + Res + ']');
        Observer.Expect('r', '[5]');
        Observer.Verify();
    end;

    [Test]
    procedure FormatLen_D3p4()
    var
        Observer: Codeunit "Probe Observer";
        D: Decimal;
        Res: Text;
    begin
        D := 3.4;
        asserterror Res := Format(5, D);
        Observer.ObserveError('err');
        Observer.Expect('err|text', 'Overflow under conversion of Microsoft.Dynamics.Nav.Runtime.Decimal18 value 3.4 to System.Int32.');
        Observer.Expect('err|code', 'ConversionCast');
        Observer.Verify();
    end;

    [Test]
    procedure FormatLen_D3p5()
    var
        Observer: Codeunit "Probe Observer";
        D: Decimal;
        Res: Text;
    begin
        D := 3.5;
        asserterror Res := Format(5, D);
        Observer.ObserveError('err');
        Observer.Expect('err|text', 'Overflow under conversion of Microsoft.Dynamics.Nav.Runtime.Decimal18 value 3.5 to System.Int32.');
        Observer.Expect('err|code', 'ConversionCast');
        Observer.Verify();
    end;

    [Test]
    procedure FormatLen_D2p5()
    var
        Observer: Codeunit "Probe Observer";
        D: Decimal;
        Res: Text;
    begin
        D := 2.5;
        asserterror Res := Format(5, D);
        Observer.ObserveError('err');
        Observer.Expect('err|text', 'Overflow under conversion of Microsoft.Dynamics.Nav.Runtime.Decimal18 value 2.5 to System.Int32.');
        Observer.Expect('err|code', 'ConversionCast');
        Observer.Verify();
    end;

    [Test]
    procedure FormatLen_D3p6()
    var
        Observer: Codeunit "Probe Observer";
        D: Decimal;
        Res: Text;
    begin
        D := 3.6;
        asserterror Res := Format(5, D);
        Observer.ObserveError('err');
        Observer.Expect('err|text', 'Overflow under conversion of Microsoft.Dynamics.Nav.Runtime.Decimal18 value 3.6 to System.Int32.');
        Observer.Expect('err|code', 'ConversionCast');
        Observer.Verify();
    end;

    [Test]
    procedure FormatLen_DNeg3p5()
    var
        Observer: Codeunit "Probe Observer";
        D: Decimal;
        Res: Text;
    begin
        D := -3.5;
        asserterror Res := Format(5, D);
        Observer.ObserveError('err');
        Observer.Expect('err|text', 'Overflow under conversion of Microsoft.Dynamics.Nav.Runtime.Decimal18 value -3.5 to System.Int32.');
        Observer.Expect('err|code', 'ConversionCast');
        Observer.Verify();
    end;

    [Test]
    procedure FormatLen_D3e9()
    var
        Observer: Codeunit "Probe Observer";
        D: Decimal;
        Res: Text;
    begin
        D := 3000000000.0;
        asserterror Res := Format(5, D);
        Observer.ObserveError('err');
        Observer.Expect('err|text', 'Overflow under conversion of Microsoft.Dynamics.Nav.Runtime.Decimal18 value 3000000000.0 to System.Int32.');
        Observer.Expect('err|code', 'ConversionCast');
        Observer.Verify();
    end;

    [Test]
    procedure FormatLenNum_D3p0()
    var
        Observer: Codeunit "Probe Observer";
        D: Decimal;
        Res: Text;
    begin
        D := 3.0;
        Res := Format(5, D, 9);
        Observer.Observe('r', '[' + Res + ']');
        Observer.Expect('r', '[  5]');
        Observer.Verify();
    end;

    [Test]
    procedure FormatLenNum_D0()
    var
        Observer: Codeunit "Probe Observer";
        D: Decimal;
        Res: Text;
    begin
        D := 0;
        Res := Format(5, D, 9);
        Observer.Observe('r', '[' + Res + ']');
        Observer.Expect('r', '[5]');
        Observer.Verify();
    end;

    [Test]
    procedure FormatLenNum_D3p4()
    var
        Observer: Codeunit "Probe Observer";
        D: Decimal;
        Res: Text;
    begin
        D := 3.4;
        asserterror Res := Format(5, D, 9);
        Observer.ObserveError('err');
        Observer.Expect('err|text', 'Overflow under conversion of Microsoft.Dynamics.Nav.Runtime.Decimal18 value 3.4 to System.Int32.');
        Observer.Expect('err|code', 'ConversionCast');
        Observer.Verify();
    end;

    [Test]
    procedure FormatLenNum_D3p5()
    var
        Observer: Codeunit "Probe Observer";
        D: Decimal;
        Res: Text;
    begin
        D := 3.5;
        asserterror Res := Format(5, D, 9);
        Observer.ObserveError('err');
        Observer.Expect('err|text', 'Overflow under conversion of Microsoft.Dynamics.Nav.Runtime.Decimal18 value 3.5 to System.Int32.');
        Observer.Expect('err|code', 'ConversionCast');
        Observer.Verify();
    end;

    [Test]
    procedure FormatLenNum_D2p5()
    var
        Observer: Codeunit "Probe Observer";
        D: Decimal;
        Res: Text;
    begin
        D := 2.5;
        asserterror Res := Format(5, D, 9);
        Observer.ObserveError('err');
        Observer.Expect('err|text', 'Overflow under conversion of Microsoft.Dynamics.Nav.Runtime.Decimal18 value 2.5 to System.Int32.');
        Observer.Expect('err|code', 'ConversionCast');
        Observer.Verify();
    end;

    [Test]
    procedure FormatLenNum_D3p6()
    var
        Observer: Codeunit "Probe Observer";
        D: Decimal;
        Res: Text;
    begin
        D := 3.6;
        asserterror Res := Format(5, D, 9);
        Observer.ObserveError('err');
        Observer.Expect('err|text', 'Overflow under conversion of Microsoft.Dynamics.Nav.Runtime.Decimal18 value 3.6 to System.Int32.');
        Observer.Expect('err|code', 'ConversionCast');
        Observer.Verify();
    end;

    [Test]
    procedure FormatLenNum_DNeg3p5()
    var
        Observer: Codeunit "Probe Observer";
        D: Decimal;
        Res: Text;
    begin
        D := -3.5;
        asserterror Res := Format(5, D, 9);
        Observer.ObserveError('err');
        Observer.Expect('err|text', 'Overflow under conversion of Microsoft.Dynamics.Nav.Runtime.Decimal18 value -3.5 to System.Int32.');
        Observer.Expect('err|code', 'ConversionCast');
        Observer.Verify();
    end;

    [Test]
    procedure FormatLenNum_D3e9()
    var
        Observer: Codeunit "Probe Observer";
        D: Decimal;
        Res: Text;
    begin
        D := 3000000000.0;
        asserterror Res := Format(5, D, 9);
        Observer.ObserveError('err');
        Observer.Expect('err|text', 'Overflow under conversion of Microsoft.Dynamics.Nav.Runtime.Decimal18 value 3000000000.0 to System.Int32.');
        Observer.Expect('err|code', 'ConversionCast');
        Observer.Verify();
    end;

    [Test]
    procedure FormatNum_D3p0()
    var
        Observer: Codeunit "Probe Observer";
        D: Decimal;
        Res: Text;
    begin
        D := 3.0;
        Res := Format(1234.5, 0, D);
        Observer.Observe('r', '[' + Res + ']');
        Observer.Expect('r', '[1,234.5 ]');
        Observer.Verify();
    end;

    [Test]
    procedure FormatNum_D0()
    var
        Observer: Codeunit "Probe Observer";
        D: Decimal;
        Res: Text;
    begin
        D := 0;
        Res := Format(1234.5, 0, D);
        Observer.Observe('r', '[' + Res + ']');
        Observer.Expect('r', '[1,234.5]');
        Observer.Verify();
    end;

    [Test]
    procedure FormatNum_D3p4()
    var
        Observer: Codeunit "Probe Observer";
        D: Decimal;
        Res: Text;
    begin
        D := 3.4;
        asserterror Res := Format(1234.5, 0, D);
        Observer.ObserveError('err');
        Observer.Expect('err|text', 'Overflow under conversion of Microsoft.Dynamics.Nav.Runtime.Decimal18 value 3.4 to System.Int32.');
        Observer.Expect('err|code', 'ConversionCast');
        Observer.Verify();
    end;

    [Test]
    procedure FormatNum_D3p5()
    var
        Observer: Codeunit "Probe Observer";
        D: Decimal;
        Res: Text;
    begin
        D := 3.5;
        asserterror Res := Format(1234.5, 0, D);
        Observer.ObserveError('err');
        Observer.Expect('err|text', 'Overflow under conversion of Microsoft.Dynamics.Nav.Runtime.Decimal18 value 3.5 to System.Int32.');
        Observer.Expect('err|code', 'ConversionCast');
        Observer.Verify();
    end;

    [Test]
    procedure FormatNum_D2p5()
    var
        Observer: Codeunit "Probe Observer";
        D: Decimal;
        Res: Text;
    begin
        D := 2.5;
        asserterror Res := Format(1234.5, 0, D);
        Observer.ObserveError('err');
        Observer.Expect('err|text', 'Overflow under conversion of Microsoft.Dynamics.Nav.Runtime.Decimal18 value 2.5 to System.Int32.');
        Observer.Expect('err|code', 'ConversionCast');
        Observer.Verify();
    end;

    [Test]
    procedure FormatNum_D3p6()
    var
        Observer: Codeunit "Probe Observer";
        D: Decimal;
        Res: Text;
    begin
        D := 3.6;
        asserterror Res := Format(1234.5, 0, D);
        Observer.ObserveError('err');
        Observer.Expect('err|text', 'Overflow under conversion of Microsoft.Dynamics.Nav.Runtime.Decimal18 value 3.6 to System.Int32.');
        Observer.Expect('err|code', 'ConversionCast');
        Observer.Verify();
    end;

    [Test]
    procedure FormatNum_DNeg3p5()
    var
        Observer: Codeunit "Probe Observer";
        D: Decimal;
        Res: Text;
    begin
        D := -3.5;
        asserterror Res := Format(1234.5, 0, D);
        Observer.ObserveError('err');
        Observer.Expect('err|text', 'Overflow under conversion of Microsoft.Dynamics.Nav.Runtime.Decimal18 value -3.5 to System.Int32.');
        Observer.Expect('err|code', 'ConversionCast');
        Observer.Verify();
    end;

    [Test]
    procedure FormatNum_D3e9()
    var
        Observer: Codeunit "Probe Observer";
        D: Decimal;
        Res: Text;
    begin
        D := 3000000000.0;
        asserterror Res := Format(1234.5, 0, D);
        Observer.ObserveError('err');
        Observer.Expect('err|text', 'Overflow under conversion of Microsoft.Dynamics.Nav.Runtime.Decimal18 value 3000000000.0 to System.Int32.');
        Observer.Expect('err|code', 'ConversionCast');
        Observer.Verify();
    end;

    [Test]
    procedure FormatLenStr_D3p0()
    var
        Observer: Codeunit "Probe Observer";
        D: Decimal;
        Res: Text;
    begin
        D := 3.0;
        Res := Format(5, D, '<Integer>');
        Observer.Observe('r', '[' + Res + ']');
        Observer.Expect('r', '[  5]');
        Observer.Verify();
    end;

    [Test]
    procedure FormatLenStr_D0()
    var
        Observer: Codeunit "Probe Observer";
        D: Decimal;
        Res: Text;
    begin
        D := 0;
        Res := Format(5, D, '<Integer>');
        Observer.Observe('r', '[' + Res + ']');
        Observer.Expect('r', '[5]');
        Observer.Verify();
    end;

    [Test]
    procedure FormatLenStr_D3p4()
    var
        Observer: Codeunit "Probe Observer";
        D: Decimal;
        Res: Text;
    begin
        D := 3.4;
        asserterror Res := Format(5, D, '<Integer>');
        Observer.ObserveError('err');
        Observer.Expect('err|text', 'Overflow under conversion of Microsoft.Dynamics.Nav.Runtime.Decimal18 value 3.4 to System.Int32.');
        Observer.Expect('err|code', 'ConversionCast');
        Observer.Verify();
    end;

    [Test]
    procedure FormatLenStr_D3p5()
    var
        Observer: Codeunit "Probe Observer";
        D: Decimal;
        Res: Text;
    begin
        D := 3.5;
        asserterror Res := Format(5, D, '<Integer>');
        Observer.ObserveError('err');
        Observer.Expect('err|text', 'Overflow under conversion of Microsoft.Dynamics.Nav.Runtime.Decimal18 value 3.5 to System.Int32.');
        Observer.Expect('err|code', 'ConversionCast');
        Observer.Verify();
    end;

    [Test]
    procedure FormatLenStr_D2p5()
    var
        Observer: Codeunit "Probe Observer";
        D: Decimal;
        Res: Text;
    begin
        D := 2.5;
        asserterror Res := Format(5, D, '<Integer>');
        Observer.ObserveError('err');
        Observer.Expect('err|text', 'Overflow under conversion of Microsoft.Dynamics.Nav.Runtime.Decimal18 value 2.5 to System.Int32.');
        Observer.Expect('err|code', 'ConversionCast');
        Observer.Verify();
    end;

    [Test]
    procedure FormatLenStr_D3p6()
    var
        Observer: Codeunit "Probe Observer";
        D: Decimal;
        Res: Text;
    begin
        D := 3.6;
        asserterror Res := Format(5, D, '<Integer>');
        Observer.ObserveError('err');
        Observer.Expect('err|text', 'Overflow under conversion of Microsoft.Dynamics.Nav.Runtime.Decimal18 value 3.6 to System.Int32.');
        Observer.Expect('err|code', 'ConversionCast');
        Observer.Verify();
    end;

    [Test]
    procedure FormatLenStr_DNeg3p5()
    var
        Observer: Codeunit "Probe Observer";
        D: Decimal;
        Res: Text;
    begin
        D := -3.5;
        asserterror Res := Format(5, D, '<Integer>');
        Observer.ObserveError('err');
        Observer.Expect('err|text', 'Overflow under conversion of Microsoft.Dynamics.Nav.Runtime.Decimal18 value -3.5 to System.Int32.');
        Observer.Expect('err|code', 'ConversionCast');
        Observer.Verify();
    end;

    [Test]
    procedure FormatLenStr_D3e9()
    var
        Observer: Codeunit "Probe Observer";
        D: Decimal;
        Res: Text;
    begin
        D := 3000000000.0;
        asserterror Res := Format(5, D, '<Integer>');
        Observer.ObserveError('err');
        Observer.Expect('err|text', 'Overflow under conversion of Microsoft.Dynamics.Nav.Runtime.Decimal18 value 3000000000.0 to System.Int32.');
        Observer.Expect('err|code', 'ConversionCast');
        Observer.Verify();
    end;
}
