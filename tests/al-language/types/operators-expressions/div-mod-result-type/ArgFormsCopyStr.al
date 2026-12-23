// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-operators-and-expressions
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); LT DMR Kind (codeunit 84953)
// Probe: written against local BC 27.5, 28.5 and 29.0 service tiers. The corpus CI matrix confirms.
// BC versions: 27, 28, 29
// Probe for al-runner issue 10643 (review of the result type of div and mod): an expression built on D div 2 (D = 6, 7.9, -6 or -7.9), a conditional (Cond ? a : b) and a Decimal literal as the argument of an Integer parameter of CopyStr (the position); the result text in brackets, or the error text and code.
codeunit 66719 "LT DMR Arg Forms CopyStr"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure CopyPos_Q6()
    var
        Observer: Codeunit "Probe Observer";
        D: Decimal;
        Res: Text;
    begin
        D := 6;
        Res := CopyStr('abcdef', D div 2);
        Observer.Observe('r', '[' + Res + ']');
        Observer.Expect('r', '[cdef]');
        Observer.Verify();
    end;

    [Test]
    procedure CopyPos_Q79()
    var
        Observer: Codeunit "Probe Observer";
        D: Decimal;
        Res: Text;
    begin
        D := 7.9;
        Res := CopyStr('abcdef', D div 2);
        Observer.Observe('r', '[' + Res + ']');
        Observer.Expect('r', '[cdef]');
        Observer.Verify();
    end;

    [Test]
    procedure CopyPos_QPlus1_6()
    var
        Observer: Codeunit "Probe Observer";
        D: Decimal;
        Res: Text;
    begin
        D := 6;
        Res := CopyStr('abcdef', D div 2 + 1);
        Observer.Observe('r', '[' + Res + ']');
        Observer.Expect('r', '[def]');
        Observer.Verify();
    end;

    [Test]
    procedure CopyPos_QPlus1_79()
    var
        Observer: Codeunit "Probe Observer";
        D: Decimal;
        Res: Text;
    begin
        D := 7.9;
        Res := CopyStr('abcdef', D div 2 + 1);
        Observer.Observe('r', '[' + Res + ']');
        Observer.Expect('r', '[def]');
        Observer.Verify();
    end;

    [Test]
    procedure CopyPos_QPlusHalf6()
    var
        Observer: Codeunit "Probe Observer";
        D: Decimal;
        Res: Text;
    begin
        D := 6;
        asserterror Res := CopyStr('abcdef', D div 2 + 0.5);
        Observer.ObserveError('err');
        Observer.Expect('err|text', 'Overflow under conversion of Microsoft.Dynamics.Nav.Runtime.Decimal18 value 3.5 to System.Int32.');
        Observer.Expect('err|code', 'ConversionCast');
        Observer.Verify();
    end;

    [Test]
    procedure CopyPos_Neg6()
    var
        Observer: Codeunit "Probe Observer";
        D: Decimal;
        Res: Text;
    begin
        D := 6;
        asserterror Res := CopyStr('abcdef', -(D div 2));
        Observer.ObserveError('err');
        Observer.Expect('err|text', 'The value of COPYSTR parameter 2 is outside of the permitted range. The current value is: -3. The permitted range is: from 1 to 2048.');
        Observer.Expect('err|code', 'OutsidePermittedRange');
        Observer.Verify();
    end;

    [Test]
    procedure CopyPos_NegNeg6()
    var
        Observer: Codeunit "Probe Observer";
        D: Decimal;
        Res: Text;
    begin
        D := -6;
        Res := CopyStr('abcdef', -(D div 2));
        Observer.Observe('r', '[' + Res + ']');
        Observer.Expect('r', '[cdef]');
        Observer.Verify();
    end;

    [Test]
    procedure CopyPos_QTimes2_6()
    var
        Observer: Codeunit "Probe Observer";
        D: Decimal;
        Res: Text;
    begin
        D := 6;
        Res := CopyStr('abcdef', (D div 2) * 2);
        Observer.Observe('r', '[' + Res + ']');
        Observer.Expect('r', '[f]');
        Observer.Verify();
    end;

    [Test]
    procedure CopyPos_QTimes2_79()
    var
        Observer: Codeunit "Probe Observer";
        D: Decimal;
        Res: Text;
    begin
        D := 7.9;
        Res := CopyStr('abcdef', (D div 2) * 2);
        Observer.Observe('r', '[' + Res + ']');
        Observer.Expect('r', '[f]');
        Observer.Verify();
    end;

    [Test]
    procedure CopyPos_Abs6()
    var
        Observer: Codeunit "Probe Observer";
        D: Decimal;
        Res: Text;
    begin
        D := 6;
        Res := CopyStr('abcdef', Abs(D div 2));
        Observer.Observe('r', '[' + Res + ']');
        Observer.Expect('r', '[cdef]');
        Observer.Verify();
    end;

    [Test]
    procedure CopyPos_AbsNeg79()
    var
        Observer: Codeunit "Probe Observer";
        D: Decimal;
        Res: Text;
    begin
        D := -7.9;
        Res := CopyStr('abcdef', Abs(D div 2));
        Observer.Observe('r', '[' + Res + ']');
        Observer.Expect('r', '[cdef]');
        Observer.Verify();
    end;

    [Test]
    procedure CopyPos_Slash6()
    var
        Observer: Codeunit "Probe Observer";
        D: Decimal;
        Res: Text;
    begin
        D := 6;
        Res := CopyStr('abcdef', D / 2);
        Observer.Observe('r', '[' + Res + ']');
        Observer.Expect('r', '[cdef]');
        Observer.Verify();
    end;

    [Test]
    procedure CopyPos_Slash7()
    var
        Observer: Codeunit "Probe Observer";
        D: Decimal;
        Res: Text;
    begin
        D := 7;
        asserterror Res := CopyStr('abcdef', D / 2);
        Observer.ObserveError('err');
        Observer.Expect('err|text', 'Overflow under conversion of Microsoft.Dynamics.Nav.Runtime.Decimal18 value 3.5 to System.Int32.');
        Observer.Expect('err|code', 'ConversionCast');
        Observer.Verify();
    end;

    [Test]
    procedure CopyPos_CondTaken6()
    var
        Observer: Codeunit "Probe Observer";
        D: Decimal;
        Cond: Boolean;
        Res: Text;
    begin
        D := 6;
        Cond := true;
        Res := CopyStr('abcdef', Cond ? D div 2 : 3.5);
        Observer.Observe('r', '[' + Res + ']');
        Observer.Expect('r', '[cdef]');
        Observer.Verify();
    end;

    [Test]
    procedure CopyPos_CondTaken79()
    var
        Observer: Codeunit "Probe Observer";
        D: Decimal;
        Cond: Boolean;
        Res: Text;
    begin
        D := 7.9;
        Cond := true;
        Res := CopyStr('abcdef', Cond ? D div 2 : 3.5);
        Observer.Observe('r', '[' + Res + ']');
        Observer.Expect('r', '[cdef]');
        Observer.Verify();
    end;

    [Test]
    procedure CopyPos_CondNotTaken30_6()
    var
        Observer: Codeunit "Probe Observer";
        D: Decimal;
        Cond: Boolean;
        Res: Text;
    begin
        D := 6;
        Cond := true;
        Res := CopyStr('abcdef', Cond ? 3.0 : D div 2);
        Observer.Observe('r', '[' + Res + ']');
        Observer.Expect('r', '[cdef]');
        Observer.Verify();
    end;

    [Test]
    procedure CopyPos_CondNotTaken35_6()
    var
        Observer: Codeunit "Probe Observer";
        D: Decimal;
        Cond: Boolean;
        Res: Text;
    begin
        D := 6;
        Cond := true;
        asserterror Res := CopyStr('abcdef', Cond ? 3.5 : D div 2);
        Observer.ObserveError('err');
        Observer.Expect('err|text', 'Overflow under conversion of Microsoft.Dynamics.Nav.Runtime.Decimal18 value 3.5 to System.Int32.');
        Observer.Expect('err|code', 'ConversionCast');
        Observer.Verify();
    end;

    [Test]
    procedure CopyPos_CondNotTaken30_79()
    var
        Observer: Codeunit "Probe Observer";
        D: Decimal;
        Cond: Boolean;
        Res: Text;
    begin
        D := 7.9;
        Cond := true;
        Res := CopyStr('abcdef', Cond ? 3.0 : D div 2);
        Observer.Observe('r', '[' + Res + ']');
        Observer.Expect('r', '[cdef]');
        Observer.Verify();
    end;

    [Test]
    procedure CopyPos_CondNotTaken35_79()
    var
        Observer: Codeunit "Probe Observer";
        D: Decimal;
        Cond: Boolean;
        Res: Text;
    begin
        D := 7.9;
        Cond := true;
        asserterror Res := CopyStr('abcdef', Cond ? 3.5 : D div 2);
        Observer.ObserveError('err');
        Observer.Expect('err|text', 'Overflow under conversion of Microsoft.Dynamics.Nav.Runtime.Decimal18 value 3.5 to System.Int32.');
        Observer.Expect('err|code', 'ConversionCast');
        Observer.Verify();
    end;

    [Test]
    procedure CopyPos_CondElse6()
    var
        Observer: Codeunit "Probe Observer";
        D: Decimal;
        Cond: Boolean;
        Res: Text;
    begin
        D := 6;
        Cond := false;
        Res := CopyStr('abcdef', Cond ? 3.5 : D div 2);
        Observer.Observe('r', '[' + Res + ']');
        Observer.Expect('r', '[cdef]');
        Observer.Verify();
    end;

    [Test]
    procedure CopyPos_CondElse79()
    var
        Observer: Codeunit "Probe Observer";
        D: Decimal;
        Cond: Boolean;
        Res: Text;
    begin
        D := 7.9;
        Cond := false;
        Res := CopyStr('abcdef', Cond ? 3.5 : D div 2);
        Observer.Observe('r', '[' + Res + ']');
        Observer.Expect('r', '[cdef]');
        Observer.Verify();
    end;

    [Test]
    procedure CopyPos_Lit30()
    var
        Observer: Codeunit "Probe Observer";
        D: Decimal;
        Res: Text;
    begin
        D := 0;
        Res := CopyStr('abcdef', 3.0);
        Observer.Observe('r', '[' + Res + ']');
        Observer.Expect('r', '[cdef]');
        Observer.Verify();
    end;

    [Test]
    procedure CopyPos_Lit35()
    var
        Observer: Codeunit "Probe Observer";
        D: Decimal;
        Res: Text;
    begin
        D := 0;
        asserterror Res := CopyStr('abcdef', 3.5);
        Observer.ObserveError('err');
        Observer.Expect('err|text', 'Overflow under conversion of Microsoft.Dynamics.Nav.Runtime.Decimal18 value 3.5 to System.Int32.');
        Observer.Expect('err|code', 'ConversionCast');
        Observer.Verify();
    end;
}
