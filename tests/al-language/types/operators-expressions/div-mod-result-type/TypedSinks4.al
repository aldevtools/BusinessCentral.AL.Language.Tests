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
codeunit 50483 "LT DMR Typed Sinks 4"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure Div_IntMaxByOne_Variant()
    var
        Observer: Codeunit "Probe Observer";
        Kind: Codeunit "LT DMR Kind";
        a: Integer; V: Variant;
    begin
        a := 2147483647;
        V := a div 1;
        Observer.Observe('kind', Kind.Describe(V));
        Observer.Expect('kind', 'Integer,|2147483647|2147483647');
        Observer.Verify();
    end;

    [Test]
    procedure Div_IntMinByMinusOne_Variant()
    var
        Observer: Codeunit "Probe Observer";
        Kind: Codeunit "LT DMR Kind";
        a: Integer; b: Integer; V: Variant;
    begin
        a := -2147483647 - 1;
        b := -1;
        asserterror V := a div b;
        Observer.ObserveError('err');
        Observer.Expect('err|text', 'Arithmetic operation resulted in an overflow.');
        Observer.Expect('err|code', 'AL:Overflow');
        Observer.Verify();
    end;

    [Test]
    procedure Div_BigMinByMinusOne_Variant()
    var
        Observer: Codeunit "Probe Observer";
        Kind: Codeunit "LT DMR Kind";
        a: BigInteger; b: BigInteger; V: Variant;
    begin
        a := -9223372036854775807L - 1;
        b := -1;
        asserterror V := a div b;
        Observer.ObserveError('err');
        Observer.Expect('err|text', 'Arithmetic operation resulted in an overflow.');
        Observer.Expect('err|code', 'AL:Overflow');
        Observer.Verify();
    end;

    [Test]
    procedure Div_DecInt_VariantToInt()
    var
        Observer: Codeunit "Probe Observer";
        Kind: Codeunit "LT DMR Kind";
        a: Decimal; V: Variant; I: Integer;
    begin
        a := 7;
        V := a div 1;
        I := V;
        Observer.Observe('int', Format(I));
        Observer.Expect('int', '7');
        Observer.Verify();
    end;

    [Test]
    procedure Div_DecInt_VariantToDec()
    var
        Observer: Codeunit "Probe Observer";
        Kind: Codeunit "LT DMR Kind";
        a: Decimal; V: Variant; X: Decimal;
    begin
        a := 7;
        V := a div 1;
        X := V;
        Observer.Observe('dec', Format(X, 0, 9));
        Observer.Expect('dec', '7');
        Observer.Verify();
    end;

    [Test]
    procedure Div_DecInt_VariantToBig()
    var
        Observer: Codeunit "Probe Observer";
        Kind: Codeunit "LT DMR Kind";
        a: Decimal; V: Variant; B: BigInteger;
    begin
        a := 7;
        V := a div 1;
        B := V;
        Observer.Observe('big', Format(B));
        Observer.Expect('big', '7');
        Observer.Verify();
    end;

    [Test]
    procedure Div_DecInt_VariantToText()
    var
        Observer: Codeunit "Probe Observer";
        Kind: Codeunit "LT DMR Kind";
        a: Decimal; V: Variant; T: Text;
    begin
        a := 7;
        V := a div 1;
        asserterror T := V;
        Observer.ObserveError('err');
        Observer.Expect('err|text', 'The expression Microsoft.Dynamics.Nav.Runtime.NavIndirectValue cannot be type-converted to a Microsoft.Dynamics.Nav.Runtime.NavText value.');
        Observer.Expect('err|code', 'TypeConversion');
        Observer.Verify();
    end;

    [Test]
    procedure Div_IntInt_VariantToInt()
    var
        Observer: Codeunit "Probe Observer";
        Kind: Codeunit "LT DMR Kind";
        a: Integer; V: Variant; I: Integer;
    begin
        a := 7;
        V := a div 1;
        I := V;
        Observer.Observe('int', Format(I));
        Observer.Expect('int', '7');
        Observer.Verify();
    end;

    [Test]
    procedure Div_IntInt_VariantToDec()
    var
        Observer: Codeunit "Probe Observer";
        Kind: Codeunit "LT DMR Kind";
        a: Integer; V: Variant; X: Decimal;
    begin
        a := 7;
        V := a div 1;
        X := V;
        Observer.Observe('dec', Format(X, 0, 9));
        Observer.Expect('dec', '7');
        Observer.Verify();
    end;

    [Test]
    procedure Div_IntInt_VariantToBig()
    var
        Observer: Codeunit "Probe Observer";
        Kind: Codeunit "LT DMR Kind";
        a: Integer; V: Variant; B: BigInteger;
    begin
        a := 7;
        V := a div 1;
        B := V;
        Observer.Observe('big', Format(B));
        Observer.Expect('big', '7');
        Observer.Verify();
    end;

    [Test]
    procedure Div_IntInt_VariantToText()
    var
        Observer: Codeunit "Probe Observer";
        Kind: Codeunit "LT DMR Kind";
        a: Integer; V: Variant; T: Text;
    begin
        a := 7;
        V := a div 1;
        asserterror T := V;
        Observer.ObserveError('err');
        Observer.Expect('err|text', 'The expression Microsoft.Dynamics.Nav.Runtime.NavIndirectValue cannot be type-converted to a Microsoft.Dynamics.Nav.Runtime.NavText value.');
        Observer.Expect('err|code', 'TypeConversion');
        Observer.Verify();
    end;

    [Test]
    procedure Div_BigInt_VariantToInt()
    var
        Observer: Codeunit "Probe Observer";
        Kind: Codeunit "LT DMR Kind";
        a: BigInteger; V: Variant; I: Integer;
    begin
        a := 7;
        V := a div 1;
        I := V;
        Observer.Observe('int', Format(I));
        Observer.Expect('int', '7');
        Observer.Verify();
    end;

}
