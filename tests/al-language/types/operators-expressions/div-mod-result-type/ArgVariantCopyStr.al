// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-operators-and-expressions
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); LT DMR Kind (codeunit 84953)
// Probe: written against local BC 27.5, 28.5 and 29.0 service tiers. The corpus CI matrix confirms.
// BC versions: 27, 28, 29
// Probe for al-runner issue 10643 (review of the result type of div and mod): a Variant (a Decimal 3.0, a Decimal 3.5, the quotient of a Decimal 6 div 2, an Integer 3, a BigInteger 3, a Decimal 3000000000.0) as the argument of an Integer parameter of CopyStr (the position and the length); the result text in brackets, or the error text and code.
codeunit 66264 "LT DMR Arg Variant CopyStr"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure CopyPos_VDec3()
    var
        Observer: Codeunit "Probe Observer";
        V: Variant;
        D: Decimal;
        Res: Text;
    begin
        D := 3.0;
        V := D;
        Res := CopyStr('abcdef', V);
        Observer.Observe('r', '[' + Res + ']');
        Observer.Expect('r', '[cdef]');
        Observer.Verify();
    end;

    [Test]
    procedure CopyPos_VDec3p5()
    var
        Observer: Codeunit "Probe Observer";
        V: Variant;
        D: Decimal;
        Res: Text;
    begin
        D := 3.5;
        V := D;
        asserterror Res := CopyStr('abcdef', V);
        Observer.ObserveError('err');
        Observer.Expect('err|text', 'Overflow under conversion of Microsoft.Dynamics.Nav.Runtime.Decimal18 value 3.5 to System.Int32.');
        Observer.Expect('err|code', 'ConversionCast');
        Observer.Verify();
    end;

    [Test]
    procedure CopyPos_VQuot()
    var
        Observer: Codeunit "Probe Observer";
        V: Variant;
        D: Decimal;
        Res: Text;
    begin
        D := 6;
        V := D div 2;
        Res := CopyStr('abcdef', V);
        Observer.Observe('r', '[' + Res + ']');
        Observer.Expect('r', '[cdef]');
        Observer.Verify();
    end;

    [Test]
    procedure CopyPos_VInt3()
    var
        Observer: Codeunit "Probe Observer";
        V: Variant;
        I: Integer;
        Res: Text;
    begin
        I := 3;
        V := I;
        Res := CopyStr('abcdef', V);
        Observer.Observe('r', '[' + Res + ']');
        Observer.Expect('r', '[cdef]');
        Observer.Verify();
    end;

    [Test]
    procedure CopyPos_VBig3()
    var
        Observer: Codeunit "Probe Observer";
        V: Variant;
        B: BigInteger;
        Res: Text;
    begin
        B := 3;
        V := B;
        Res := CopyStr('abcdef', V);
        Observer.Observe('r', '[' + Res + ']');
        Observer.Expect('r', '[cdef]');
        Observer.Verify();
    end;

    [Test]
    procedure CopyPos_VDec3e9()
    var
        Observer: Codeunit "Probe Observer";
        V: Variant;
        D: Decimal;
        Res: Text;
    begin
        D := 3000000000.0;
        V := D;
        asserterror Res := CopyStr('abcdef', V);
        Observer.ObserveError('err');
        Observer.Expect('err|text', 'Overflow under conversion of Microsoft.Dynamics.Nav.Runtime.Decimal18 value 3000000000.0 to System.Int32.');
        Observer.Expect('err|code', 'ConversionCast');
        Observer.Verify();
    end;

    [Test]
    procedure CopyPosLen_VDec3()
    var
        Observer: Codeunit "Probe Observer";
        V: Variant;
        D: Decimal;
        Res: Text;
    begin
        D := 3.0;
        V := D;
        Res := CopyStr('abcdef', V, 2);
        Observer.Observe('r', '[' + Res + ']');
        Observer.Expect('r', '[cd]');
        Observer.Verify();
    end;

    [Test]
    procedure CopyPosLen_VDec3p5()
    var
        Observer: Codeunit "Probe Observer";
        V: Variant;
        D: Decimal;
        Res: Text;
    begin
        D := 3.5;
        V := D;
        asserterror Res := CopyStr('abcdef', V, 2);
        Observer.ObserveError('err');
        Observer.Expect('err|text', 'Overflow under conversion of Microsoft.Dynamics.Nav.Runtime.Decimal18 value 3.5 to System.Int32.');
        Observer.Expect('err|code', 'ConversionCast');
        Observer.Verify();
    end;

    [Test]
    procedure CopyPosLen_VQuot()
    var
        Observer: Codeunit "Probe Observer";
        V: Variant;
        D: Decimal;
        Res: Text;
    begin
        D := 6;
        V := D div 2;
        Res := CopyStr('abcdef', V, 2);
        Observer.Observe('r', '[' + Res + ']');
        Observer.Expect('r', '[cd]');
        Observer.Verify();
    end;

    [Test]
    procedure CopyPosLen_VInt3()
    var
        Observer: Codeunit "Probe Observer";
        V: Variant;
        I: Integer;
        Res: Text;
    begin
        I := 3;
        V := I;
        Res := CopyStr('abcdef', V, 2);
        Observer.Observe('r', '[' + Res + ']');
        Observer.Expect('r', '[cd]');
        Observer.Verify();
    end;

    [Test]
    procedure CopyPosLen_VBig3()
    var
        Observer: Codeunit "Probe Observer";
        V: Variant;
        B: BigInteger;
        Res: Text;
    begin
        B := 3;
        V := B;
        Res := CopyStr('abcdef', V, 2);
        Observer.Observe('r', '[' + Res + ']');
        Observer.Expect('r', '[cd]');
        Observer.Verify();
    end;

    [Test]
    procedure CopyPosLen_VDec3e9()
    var
        Observer: Codeunit "Probe Observer";
        V: Variant;
        D: Decimal;
        Res: Text;
    begin
        D := 3000000000.0;
        V := D;
        asserterror Res := CopyStr('abcdef', V, 2);
        Observer.ObserveError('err');
        Observer.Expect('err|text', 'Overflow under conversion of Microsoft.Dynamics.Nav.Runtime.Decimal18 value 3000000000.0 to System.Int32.');
        Observer.Expect('err|code', 'ConversionCast');
        Observer.Verify();
    end;

    [Test]
    procedure CopyLen_VDec3()
    var
        Observer: Codeunit "Probe Observer";
        V: Variant;
        D: Decimal;
        Res: Text;
    begin
        D := 3.0;
        V := D;
        Res := CopyStr('abcdef', 2, V);
        Observer.Observe('r', '[' + Res + ']');
        Observer.Expect('r', '[bcd]');
        Observer.Verify();
    end;

    [Test]
    procedure CopyLen_VDec3p5()
    var
        Observer: Codeunit "Probe Observer";
        V: Variant;
        D: Decimal;
        Res: Text;
    begin
        D := 3.5;
        V := D;
        asserterror Res := CopyStr('abcdef', 2, V);
        Observer.ObserveError('err');
        Observer.Expect('err|text', 'Overflow under conversion of Microsoft.Dynamics.Nav.Runtime.Decimal18 value 3.5 to System.Int32.');
        Observer.Expect('err|code', 'ConversionCast');
        Observer.Verify();
    end;

    [Test]
    procedure CopyLen_VQuot()
    var
        Observer: Codeunit "Probe Observer";
        V: Variant;
        D: Decimal;
        Res: Text;
    begin
        D := 6;
        V := D div 2;
        Res := CopyStr('abcdef', 2, V);
        Observer.Observe('r', '[' + Res + ']');
        Observer.Expect('r', '[bcd]');
        Observer.Verify();
    end;

    [Test]
    procedure CopyLen_VInt3()
    var
        Observer: Codeunit "Probe Observer";
        V: Variant;
        I: Integer;
        Res: Text;
    begin
        I := 3;
        V := I;
        Res := CopyStr('abcdef', 2, V);
        Observer.Observe('r', '[' + Res + ']');
        Observer.Expect('r', '[bcd]');
        Observer.Verify();
    end;

    [Test]
    procedure CopyLen_VBig3()
    var
        Observer: Codeunit "Probe Observer";
        V: Variant;
        B: BigInteger;
        Res: Text;
    begin
        B := 3;
        V := B;
        Res := CopyStr('abcdef', 2, V);
        Observer.Observe('r', '[' + Res + ']');
        Observer.Expect('r', '[bcd]');
        Observer.Verify();
    end;

    [Test]
    procedure CopyLen_VDec3e9()
    var
        Observer: Codeunit "Probe Observer";
        V: Variant;
        D: Decimal;
        Res: Text;
    begin
        D := 3000000000.0;
        V := D;
        asserterror Res := CopyStr('abcdef', 2, V);
        Observer.ObserveError('err');
        Observer.Expect('err|text', 'Overflow under conversion of Microsoft.Dynamics.Nav.Runtime.Decimal18 value 3000000000.0 to System.Int32.');
        Observer.Expect('err|code', 'ConversionCast');
        Observer.Verify();
    end;
}
