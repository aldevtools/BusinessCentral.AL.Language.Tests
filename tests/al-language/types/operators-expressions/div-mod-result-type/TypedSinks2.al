// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-operators-and-expressions
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); LT DMR Kind (codeunit 50400)
// Probe: written against local BC 27.5, 28.5 and 29.0 service tiers (Linux); every literal asserted below is what those tiers produced, identical on all three. The corpus CI matrix confirms.
// BC versions: 27, 28, 29
// Probe for al-runner issue 10643: the result type of div and mod. Corpus pull request 2099 measures `V := Dec div 1` only (Decimal, with the BC 27.5 conversion text);
// this folder measures the whole operator family.
// The rule, measured over all 222 pairs below (operand kinds: Integer, BigInteger, Decimal, Char, Byte, Option, Enum, Duration, and the literals 7, 7L, 7.0; Char, Byte, Option and Enum act as Integer, a
// literal acts as a variable of its own type):
//   div: Decimal when an operand is Decimal; BigInteger for Duration div Duration; Decimal when only one operand is Duration; otherwise BigInteger when an operand is BigInteger; otherwise Integer.
//   mod: Decimal when an operand is Decimal; otherwise BigInteger when an operand is BigInteger or Duration; otherwise Integer.
//   The quotient is truncated toward zero (7 div 2 = 3; 7.5 div 2 = 3), the remainder keeps the sign of the dividend (-7 mod 2 = -1, 7.5 mod 2 = 1.5). A Variant that receives the result keeps that type
//   (observed through the Is* flags of the Variant, Format(V) and Format(V, 0, 9)).
// This file: the result into Integer, Decimal and BigInteger variables, past the Integer / BigInteger range, with fractional operands, and a Variant holding the result read back into typed variables.
// An Integer or BigInteger variable takes a Decimal result only when it is integral (7.5 mod 2 = 1.5 raises ConversionCast); a Decimal beyond 999,999,999,999,999.99 can be held by a Variant but not formatted.
codeunit 50481 "LT DMR Typed Sinks 2"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure Mod_DecFraction_IntVar()
    var
        Observer: Codeunit "Probe Observer";
        Kind: Codeunit "LT DMR Kind";
        a: Decimal; I: Integer;
    begin
        a := 7.5;
        asserterror I := a mod 2;
        Observer.ObserveError('err');
        Observer.Observe('int', Format(I));
        Observer.Expect('err|text', 'Overflow under conversion of Microsoft.Dynamics.Nav.Runtime.Decimal18 value 1.5 to System.Int32.');
        Observer.Expect('err|code', 'ConversionCast');
        Observer.Expect('int', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Mod_DecFraction_DecVar()
    var
        Observer: Codeunit "Probe Observer";
        Kind: Codeunit "LT DMR Kind";
        a: Decimal; X: Decimal;
    begin
        a := 7.5;
        X := a mod 2;
        Observer.Observe('dec', Format(X, 0, 9));
        Observer.Expect('dec', '1.5');
        Observer.Verify();
    end;

    [Test]
    procedure Mod_DecFraction_BigVar()
    var
        Observer: Codeunit "Probe Observer";
        Kind: Codeunit "LT DMR Kind";
        a: Decimal; B: BigInteger;
    begin
        a := 7.5;
        asserterror B := a mod 2;
        Observer.ObserveError('err');
        Observer.Observe('big', Format(B));
        Observer.Expect('err|text', 'Overflow under conversion of Microsoft.Dynamics.Nav.Runtime.Decimal18 value 1.5 to System.Int64.');
        Observer.Expect('err|code', 'ConversionCast');
        Observer.Expect('big', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Mod_DecNegFraction_IntVar()
    var
        Observer: Codeunit "Probe Observer";
        Kind: Codeunit "LT DMR Kind";
        a: Decimal; I: Integer;
    begin
        a := -7.5;
        asserterror I := a mod 2;
        Observer.ObserveError('err');
        Observer.Observe('int', Format(I));
        Observer.Expect('err|text', 'Overflow under conversion of Microsoft.Dynamics.Nav.Runtime.Decimal18 value -1.5 to System.Int32.');
        Observer.Expect('err|code', 'ConversionCast');
        Observer.Expect('int', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Mod_IntByDecFraction_IntVar()
    var
        Observer: Codeunit "Probe Observer";
        Kind: Codeunit "LT DMR Kind";
        a: Integer; b: Decimal; I: Integer;
    begin
        a := 7;
        b := 2.5;
        I := a mod b;
        Observer.Observe('int', Format(I));
        Observer.Expect('int', '2');
        Observer.Verify();
    end;

    [Test]
    procedure Mod_IntByDecFraction_DecVar()
    var
        Observer: Codeunit "Probe Observer";
        Kind: Codeunit "LT DMR Kind";
        a: Integer; b: Decimal; X: Decimal;
    begin
        a := 7;
        b := 2.5;
        X := a mod b;
        Observer.Observe('dec', Format(X, 0, 9));
        Observer.Expect('dec', '2');
        Observer.Verify();
    end;

    [Test]
    procedure Mod_DecFraction_VariantToInt()
    var
        Observer: Codeunit "Probe Observer";
        Kind: Codeunit "LT DMR Kind";
        a: Decimal; V: Variant; I: Integer;
    begin
        a := 7.5;
        V := a mod 2;
        asserterror I := V;
        Observer.ObserveError('err');
        Observer.Observe('int', Format(I));
        Observer.Expect('err|text', 'Overflow under conversion of Microsoft.Dynamics.Nav.Runtime.Decimal18 value 1.5 to System.Int32.');
        Observer.Expect('err|code', 'ConversionCast');
        Observer.Expect('int', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Mod_DecFraction_VariantToDate()
    var
        Observer: Codeunit "Probe Observer";
        Kind: Codeunit "LT DMR Kind";
        a: Decimal; V: Variant; Dt: Date;
    begin
        a := 7.5;
        V := a mod 2;
        asserterror Dt := V;
        Observer.ObserveError('err');
        Observer.Expect('err|text', 'The expression Microsoft.Dynamics.Nav.Runtime.NavIndirectValue cannot be type-converted to a Microsoft.Dynamics.Nav.Runtime.NavDate value.');
        Observer.Expect('err|code', 'TypeConversion');
        Observer.Verify();
    end;

    [Test]
    procedure Mod_IntInt_VariantToDate()
    var
        Observer: Codeunit "Probe Observer";
        Kind: Codeunit "LT DMR Kind";
        a: Integer; V: Variant; Dt: Date;
    begin
        a := 7;
        V := a mod 2;
        asserterror Dt := V;
        Observer.ObserveError('err');
        Observer.Expect('err|text', 'The expression Microsoft.Dynamics.Nav.Runtime.NavIndirectValue cannot be type-converted to a Microsoft.Dynamics.Nav.Runtime.NavDate value.');
        Observer.Expect('err|code', 'TypeConversion');
        Observer.Verify();
    end;

    [Test]
    procedure Mod_BigInt_VariantToDate()
    var
        Observer: Codeunit "Probe Observer";
        Kind: Codeunit "LT DMR Kind";
        a: BigInteger; V: Variant; Dt: Date;
    begin
        a := 7;
        V := a mod 2;
        asserterror Dt := V;
        Observer.ObserveError('err');
        Observer.Expect('err|text', 'The expression Microsoft.Dynamics.Nav.Runtime.NavIndirectValue cannot be type-converted to a Microsoft.Dynamics.Nav.Runtime.NavDate value.');
        Observer.Expect('err|code', 'TypeConversion');
        Observer.Verify();
    end;

    [Test]
    procedure Mod_DecInt_VariantToDate()
    var
        Observer: Codeunit "Probe Observer";
        Kind: Codeunit "LT DMR Kind";
        a: Decimal; V: Variant; Dt: Date;
    begin
        a := 7;
        V := a mod 2;
        asserterror Dt := V;
        Observer.ObserveError('err');
        Observer.Expect('err|text', 'The expression Microsoft.Dynamics.Nav.Runtime.NavIndirectValue cannot be type-converted to a Microsoft.Dynamics.Nav.Runtime.NavDate value.');
        Observer.Expect('err|code', 'TypeConversion');
        Observer.Verify();
    end;

    [Test]
    procedure Mod_Negative_Variant()
    var
        Observer: Codeunit "Probe Observer";
        Kind: Codeunit "LT DMR Kind";
        a: Integer; V: Variant;
    begin
        a := -7;
        V := a mod 2;
        Observer.Observe('kind', Kind.Describe(V));
        Observer.Expect('kind', 'Integer,|-1|-1');
        Observer.Verify();
    end;

}
