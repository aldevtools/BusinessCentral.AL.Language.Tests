// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-operators-and-expressions
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); LT DMR Kind (codeunit 50400)
// Probe: written against local BC 27.5, 28.5 and 29.0 service tiers (Linux); every literal asserted below is what those tiers produced, identical on all three. The corpus CI matrix confirms.
// BC versions: 27, 28, 29
// Probe for al-runner issue 10643: the result type of div and mod. Corpus pull request 2099 measures `V := Dec div 1` only (Decimal, with the BC 27.5 conversion text);
// this folder measures the whole operator family.
// The result-type rule (div and mod, per operand pair) is measured in the matrix files of this folder; see the header of DivInteger.al.
// This file: the result into Integer, Decimal and BigInteger variables, past the Integer / BigInteger range, with fractional operands, and a Variant holding the result read back into typed variables.
// An Integer or BigInteger variable takes a Decimal result only when it is integral (7.5 mod 2 = 1.5 raises ConversionCast); a Decimal beyond 999,999,999,999,999.99 can be held by a Variant but not formatted.
codeunit 50482 "LT DMR Typed Sinks 3"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure Div_DecPastInteger_IntVar()
    var
        Observer: Codeunit "Probe Observer";
        Kind: Codeunit "LT DMR Kind";
        a: Decimal; I: Integer;
    begin
        a := 3000000000.0;
        asserterror I := a div 1;
        Observer.ObserveError('err');
        Observer.Observe('int', Format(I));
        Observer.Expect('err|text', 'Overflow under conversion of Microsoft.Dynamics.Nav.Runtime.Decimal18 value 3000000000 to System.Int32.');
        Observer.Expect('err|code', 'ConversionCast');
        Observer.Expect('int', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Div_DecPastInteger_BigVar()
    var
        Observer: Codeunit "Probe Observer";
        Kind: Codeunit "LT DMR Kind";
        a: Decimal; B: BigInteger;
    begin
        a := 3000000000.0;
        B := a div 1;
        Observer.Observe('big', Format(B));
        Observer.Expect('big', '3000000000');
        Observer.Verify();
    end;

    [Test]
    procedure Div_DecPastInteger_DecVar()
    var
        Observer: Codeunit "Probe Observer";
        Kind: Codeunit "LT DMR Kind";
        a: Decimal; X: Decimal;
    begin
        a := 3000000000.0;
        X := a div 1;
        Observer.Observe('dec', Format(X, 0, 9));
        Observer.Expect('dec', '3000000000');
        Observer.Verify();
    end;

    [Test]
    procedure Div_DecPastInteger_Variant()
    var
        Observer: Codeunit "Probe Observer";
        Kind: Codeunit "LT DMR Kind";
        a: Decimal; V: Variant;
    begin
        a := 3000000000.0;
        V := a div 1;
        Observer.Observe('kind', Kind.Describe(V));
        Observer.Expect('kind', 'Decimal,|3,000,000,000|3000000000');
        Observer.Verify();
    end;

    [Test]
    procedure Div_BigPastInteger_IntVar()
    var
        Observer: Codeunit "Probe Observer";
        Kind: Codeunit "LT DMR Kind";
        a: BigInteger; I: Integer;
    begin
        a := 3000000000L;
        asserterror I := a div 1;
        Observer.ObserveError('err');
        Observer.Observe('int', Format(I));
        Observer.Expect('err|text', 'Overflow under conversion of System.Int64 value 3000000000 to System.Int32.');
        Observer.Expect('err|code', 'ConversionCast');
        Observer.Expect('int', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Div_BigPastInteger_Variant()
    var
        Observer: Codeunit "Probe Observer";
        Kind: Codeunit "LT DMR Kind";
        a: BigInteger; V: Variant;
    begin
        a := 3000000000L;
        V := a div 1;
        Observer.Observe('kind', Kind.Describe(V));
        Observer.Expect('kind', 'BigInteger,|3000000000|3000000000');
        Observer.Verify();
    end;

    [Test]
    procedure Div_DecPastBigInteger_BigVar()
    var
        Observer: Codeunit "Probe Observer";
        Kind: Codeunit "LT DMR Kind";
        a: Decimal; B: BigInteger;
    begin
        a := 10000000000000000000.0;
        asserterror B := a div 1;
        Observer.ObserveError('err');
        Observer.Observe('big', Format(B));
        Observer.Expect('err|text', 'Overflow under conversion of Microsoft.Dynamics.Nav.Runtime.Decimal18 value 10000000000000000000 to System.Int64.');
        Observer.Expect('err|code', 'ConversionCast');
        Observer.Expect('big', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Div_DecPastBigInteger_Variant()
    var
        Observer: Codeunit "Probe Observer";
        Kind: Codeunit "LT DMR Kind";
        a: Decimal; V: Variant; Text: Text;
    begin
        a := 10000000000000000000.0;
        V := a div 1;
        Observer.Observe('flags', Kind.Flags(V));
        Observer.Observe('describe_ok', Format(Kind.TryDescribe(V, Text)));
        Observer.ObserveError('describe');
        Observer.Observe('text', Text);
        Observer.Expect('flags', 'Decimal,');
        Observer.Expect('describe_ok', 'No');
        Observer.Expect('describe|text', 'The value of Decimal parameter  is outside of the permitted range. The current value is: 10,000,000,000,000,000,000. The permitted range is: from -999,999,999,999,999.99 to 999,999,999,999,999.99.');
        Observer.Expect('describe|code', 'OutsidePermittedRange');
        Observer.Expect('text', '');
        Observer.Verify();
    end;

    [Test]
    procedure Div_DecPastBigInteger_DecVar()
    var
        Observer: Codeunit "Probe Observer";
        Kind: Codeunit "LT DMR Kind";
        a: Decimal; X: Decimal;
    begin
        a := 10000000000000000000.0;
        X := a div 1;
        asserterror Observer.Observe('dec', Format(X, 0, 9));
        Observer.ObserveError('format');
        Observer.Expect('format|text', 'The value of Decimal parameter  is outside of the permitted range. The current value is: 10,000,000,000,000,000,000. The permitted range is: from -999,999,999,999,999.99 to 999,999,999,999,999.99.');
        Observer.Expect('format|code', 'OutsidePermittedRange');
        Observer.Verify();
    end;

    [Test]
    procedure Assign_DecPastBigInteger_Variant()
    var
        Observer: Codeunit "Probe Observer";
        Kind: Codeunit "LT DMR Kind";
        a: Decimal; V: Variant; Text: Text;
    begin
        a := 10000000000000000000.0;
        V := a;
        Observer.Observe('flags', Kind.Flags(V));
        Observer.Observe('describe_ok', Format(Kind.TryDescribe(V, Text)));
        Observer.ObserveError('describe');
        Observer.Observe('text', Text);
        Observer.Expect('flags', 'Decimal,');
        Observer.Expect('describe_ok', 'No');
        Observer.Expect('describe|text', 'The value of Decimal parameter  is outside of the permitted range. The current value is: 10,000,000,000,000,000,000. The permitted range is: from -999,999,999,999,999.99 to 999,999,999,999,999.99.');
        Observer.Expect('describe|code', 'OutsidePermittedRange');
        Observer.Expect('text', '');
        Observer.Verify();
    end;

    [Test]
    procedure Div_DecNines15_Variant()
    var
        Observer: Codeunit "Probe Observer";
        Kind: Codeunit "LT DMR Kind";
        a: Decimal; V: Variant; Text: Text;
    begin
        a := 999999999999999.0;
        V := a div 1;
        Observer.Observe('flags', Kind.Flags(V));
        Observer.Observe('describe_ok', Format(Kind.TryDescribe(V, Text)));
        Observer.ObserveError('describe');
        Observer.Observe('text', Text);
        Observer.Expect('flags', 'Decimal,');
        Observer.Expect('describe_ok', 'Yes');
        // No error: GetLastErrorText and GetLastErrorCode are empty, which ObserveError records as '' (describe_ok = Yes above).
        Observer.Expect('describe|text', '');
        Observer.Expect('describe|code', '');
        Observer.Expect('text', 'Decimal,|999,999,999,999,999|999999999999999');
        Observer.Verify();
    end;

    [Test]
    procedure Div_DecOver15_Variant()
    var
        Observer: Codeunit "Probe Observer";
        Kind: Codeunit "LT DMR Kind";
        a: Decimal; V: Variant; Text: Text;
    begin
        a := 1000000000000000.0;
        V := a div 1;
        Observer.Observe('flags', Kind.Flags(V));
        Observer.Observe('describe_ok', Format(Kind.TryDescribe(V, Text)));
        Observer.ObserveError('describe');
        Observer.Observe('text', Text);
        Observer.Expect('flags', 'Decimal,');
        Observer.Expect('describe_ok', 'No');
        Observer.Expect('describe|text', 'The value of Decimal parameter  is outside of the permitted range. The current value is: 1,000,000,000,000,000. The permitted range is: from -999,999,999,999,999.99 to 999,999,999,999,999.99.');
        Observer.Expect('describe|code', 'OutsidePermittedRange');
        Observer.Expect('text', '');
        Observer.Verify();
    end;

}
