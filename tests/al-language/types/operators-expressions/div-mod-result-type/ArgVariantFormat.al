// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-operators-and-expressions
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); LT DMR Kind (codeunit 50400)
// Probe: written against local BC 27.5, 28.5 and 29.0 service tiers. The corpus CI matrix confirms.
// BC versions: 27, 28, 29
// Probe for al-runner issue 10643 (review of the result type of div and mod): a Variant (a Decimal 3.0, a Decimal 3.5, the quotient of a Decimal 6 div 2, an Integer 3, a BigInteger 3, a Decimal 3000000000.0) as the argument of an Integer parameter of Format (the length, the standard number and the length with a format string); the result text in brackets, or the error text and code.
// Not here: a Variant as the standard number, Format(1234.5, 0, V), does not compile (AL0196, must-not-compile case 5308); the Variant as the length compiles with a number and with a format string.
codeunit 66263 "LT DMR Arg Variant Format"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure FormatLen_VDec3()
    var
        Observer: Codeunit "Probe Observer";
        V: Variant;
        D: Decimal;
        Res: Text;
    begin
        D := 3.0;
        V := D;
        Res := Format(5, V);
        Observer.Observe('r', '[' + Res + ']');
        Observer.Expect('r', '[  5]');
        Observer.Verify();
    end;

    [Test]
    procedure FormatLen_VDec3p5()
    var
        Observer: Codeunit "Probe Observer";
        V: Variant;
        D: Decimal;
        Res: Text;
    begin
        D := 3.5;
        V := D;
        asserterror Res := Format(5, V);
        Observer.ObserveError('err');
        Observer.Expect('err|text', 'Overflow under conversion of Microsoft.Dynamics.Nav.Runtime.Decimal18 value 3.5 to System.Int32.');
        Observer.Expect('err|code', 'ConversionCast');
        Observer.Verify();
    end;

    [Test]
    procedure FormatLen_VQuot()
    var
        Observer: Codeunit "Probe Observer";
        V: Variant;
        D: Decimal;
        Res: Text;
    begin
        D := 6;
        V := D div 2;
        Res := Format(5, V);
        Observer.Observe('r', '[' + Res + ']');
        Observer.Expect('r', '[  5]');
        Observer.Verify();
    end;

    [Test]
    procedure FormatLen_VInt3()
    var
        Observer: Codeunit "Probe Observer";
        V: Variant;
        I: Integer;
        Res: Text;
    begin
        I := 3;
        V := I;
        Res := Format(5, V);
        Observer.Observe('r', '[' + Res + ']');
        Observer.Expect('r', '[  5]');
        Observer.Verify();
    end;

    [Test]
    procedure FormatLen_VBig3()
    var
        Observer: Codeunit "Probe Observer";
        V: Variant;
        B: BigInteger;
        Res: Text;
    begin
        B := 3;
        V := B;
        Res := Format(5, V);
        Observer.Observe('r', '[' + Res + ']');
        Observer.Expect('r', '[  5]');
        Observer.Verify();
    end;

    [Test]
    procedure FormatLen_VDec3e9()
    var
        Observer: Codeunit "Probe Observer";
        V: Variant;
        D: Decimal;
        Res: Text;
    begin
        D := 3000000000.0;
        V := D;
        asserterror Res := Format(5, V);
        Observer.ObserveError('err');
        Observer.Expect('err|text', 'Overflow under conversion of Microsoft.Dynamics.Nav.Runtime.Decimal18 value 3000000000.0 to System.Int32.');
        Observer.Expect('err|code', 'ConversionCast');
        Observer.Verify();
    end;

    [Test]
    procedure FormatLenNum_VDec3()
    var
        Observer: Codeunit "Probe Observer";
        V: Variant;
        D: Decimal;
        Res: Text;
    begin
        D := 3.0;
        V := D;
        Res := Format(5, V, 9);
        Observer.Observe('r', '[' + Res + ']');
        Observer.Expect('r', '[  5]');
        Observer.Verify();
    end;

    [Test]
    procedure FormatLenNum_VDec3p5()
    var
        Observer: Codeunit "Probe Observer";
        V: Variant;
        D: Decimal;
        Res: Text;
    begin
        D := 3.5;
        V := D;
        asserterror Res := Format(5, V, 9);
        Observer.ObserveError('err');
        Observer.Expect('err|text', 'Overflow under conversion of Microsoft.Dynamics.Nav.Runtime.Decimal18 value 3.5 to System.Int32.');
        Observer.Expect('err|code', 'ConversionCast');
        Observer.Verify();
    end;

    [Test]
    procedure FormatLenNum_VQuot()
    var
        Observer: Codeunit "Probe Observer";
        V: Variant;
        D: Decimal;
        Res: Text;
    begin
        D := 6;
        V := D div 2;
        Res := Format(5, V, 9);
        Observer.Observe('r', '[' + Res + ']');
        Observer.Expect('r', '[  5]');
        Observer.Verify();
    end;

    [Test]
    procedure FormatLenNum_VInt3()
    var
        Observer: Codeunit "Probe Observer";
        V: Variant;
        I: Integer;
        Res: Text;
    begin
        I := 3;
        V := I;
        Res := Format(5, V, 9);
        Observer.Observe('r', '[' + Res + ']');
        Observer.Expect('r', '[  5]');
        Observer.Verify();
    end;

    [Test]
    procedure FormatLenNum_VBig3()
    var
        Observer: Codeunit "Probe Observer";
        V: Variant;
        B: BigInteger;
        Res: Text;
    begin
        B := 3;
        V := B;
        Res := Format(5, V, 9);
        Observer.Observe('r', '[' + Res + ']');
        Observer.Expect('r', '[  5]');
        Observer.Verify();
    end;

    [Test]
    procedure FormatLenNum_VDec3e9()
    var
        Observer: Codeunit "Probe Observer";
        V: Variant;
        D: Decimal;
        Res: Text;
    begin
        D := 3000000000.0;
        V := D;
        asserterror Res := Format(5, V, 9);
        Observer.ObserveError('err');
        Observer.Expect('err|text', 'Overflow under conversion of Microsoft.Dynamics.Nav.Runtime.Decimal18 value 3000000000.0 to System.Int32.');
        Observer.Expect('err|code', 'ConversionCast');
        Observer.Verify();
    end;

    [Test]
    procedure FormatLenStr_VDec3()
    var
        Observer: Codeunit "Probe Observer";
        V: Variant;
        D: Decimal;
        Res: Text;
    begin
        D := 3.0;
        V := D;
        Res := Format(5, V, '<Integer>');
        Observer.Observe('r', '[' + Res + ']');
        Observer.Expect('r', '[  5]');
        Observer.Verify();
    end;

    [Test]
    procedure FormatLenStr_VDec3p5()
    var
        Observer: Codeunit "Probe Observer";
        V: Variant;
        D: Decimal;
        Res: Text;
    begin
        D := 3.5;
        V := D;
        asserterror Res := Format(5, V, '<Integer>');
        Observer.ObserveError('err');
        Observer.Expect('err|text', 'Overflow under conversion of Microsoft.Dynamics.Nav.Runtime.Decimal18 value 3.5 to System.Int32.');
        Observer.Expect('err|code', 'ConversionCast');
        Observer.Verify();
    end;

    [Test]
    procedure FormatLenStr_VQuot()
    var
        Observer: Codeunit "Probe Observer";
        V: Variant;
        D: Decimal;
        Res: Text;
    begin
        D := 6;
        V := D div 2;
        Res := Format(5, V, '<Integer>');
        Observer.Observe('r', '[' + Res + ']');
        Observer.Expect('r', '[  5]');
        Observer.Verify();
    end;

    [Test]
    procedure FormatLenStr_VInt3()
    var
        Observer: Codeunit "Probe Observer";
        V: Variant;
        I: Integer;
        Res: Text;
    begin
        I := 3;
        V := I;
        Res := Format(5, V, '<Integer>');
        Observer.Observe('r', '[' + Res + ']');
        Observer.Expect('r', '[  5]');
        Observer.Verify();
    end;

    [Test]
    procedure FormatLenStr_VBig3()
    var
        Observer: Codeunit "Probe Observer";
        V: Variant;
        B: BigInteger;
        Res: Text;
    begin
        B := 3;
        V := B;
        Res := Format(5, V, '<Integer>');
        Observer.Observe('r', '[' + Res + ']');
        Observer.Expect('r', '[  5]');
        Observer.Verify();
    end;

    [Test]
    procedure FormatLenStr_VDec3e9()
    var
        Observer: Codeunit "Probe Observer";
        V: Variant;
        D: Decimal;
        Res: Text;
    begin
        D := 3000000000.0;
        V := D;
        asserterror Res := Format(5, V, '<Integer>');
        Observer.ObserveError('err');
        Observer.Expect('err|text', 'Overflow under conversion of Microsoft.Dynamics.Nav.Runtime.Decimal18 value 3000000000.0 to System.Int32.');
        Observer.Expect('err|code', 'ConversionCast');
        Observer.Verify();
    end;
}
