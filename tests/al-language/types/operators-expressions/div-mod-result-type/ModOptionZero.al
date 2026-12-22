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
// This file: the same pairs with a right operand of 0 (variable or literal; a literal dividend with a literal 0 does not compile: must-not-compile case 5302). Every pair raises
// "Attempted to divide by zero." (code AL:DivideByZero), whatever the operand types; the Variant is never assigned.
codeunit 50448 "LT DMR Mod Option Zero"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure Mod_Option_IntegerZero()
    var
        Observer: Codeunit "Probe Observer";
        Kind: Codeunit "LT DMR Kind";
        a: Option A,B,C,D,E,F,G,H;
        b: Integer;
        V: Variant;
    begin
        a := 7;
        b := 0;
        asserterror V := a mod b;
        Observer.ObserveError('err');
        Observer.Expect('err|text', 'Attempted to divide by zero.');
        Observer.Expect('err|code', 'AL:DivideByZero');
        Observer.Verify();
    end;

    [Test]
    procedure Mod_Option_BigIntegerZero()
    var
        Observer: Codeunit "Probe Observer";
        Kind: Codeunit "LT DMR Kind";
        a: Option A,B,C,D,E,F,G,H;
        b: BigInteger;
        V: Variant;
    begin
        a := 7;
        b := 0;
        asserterror V := a mod b;
        Observer.ObserveError('err');
        Observer.Expect('err|text', 'Attempted to divide by zero.');
        Observer.Expect('err|code', 'AL:DivideByZero');
        Observer.Verify();
    end;

    [Test]
    procedure Mod_Option_DecimalZero()
    var
        Observer: Codeunit "Probe Observer";
        Kind: Codeunit "LT DMR Kind";
        a: Option A,B,C,D,E,F,G,H;
        b: Decimal;
        V: Variant;
    begin
        a := 7;
        b := 0;
        asserterror V := a mod b;
        Observer.ObserveError('err');
        Observer.Expect('err|text', 'Attempted to divide by zero.');
        Observer.Expect('err|code', 'AL:DivideByZero');
        Observer.Verify();
    end;

    [Test]
    procedure Mod_Option_CharZero()
    var
        Observer: Codeunit "Probe Observer";
        Kind: Codeunit "LT DMR Kind";
        a: Option A,B,C,D,E,F,G,H;
        b: Char;
        V: Variant;
    begin
        a := 7;
        b := 0;
        asserterror V := a mod b;
        Observer.ObserveError('err');
        Observer.Expect('err|text', 'Attempted to divide by zero.');
        Observer.Expect('err|code', 'AL:DivideByZero');
        Observer.Verify();
    end;

    [Test]
    procedure Mod_Option_ByteZero()
    var
        Observer: Codeunit "Probe Observer";
        Kind: Codeunit "LT DMR Kind";
        a: Option A,B,C,D,E,F,G,H;
        b: Byte;
        V: Variant;
    begin
        a := 7;
        b := 0;
        asserterror V := a mod b;
        Observer.ObserveError('err');
        Observer.Expect('err|text', 'Attempted to divide by zero.');
        Observer.Expect('err|code', 'AL:DivideByZero');
        Observer.Verify();
    end;

    [Test]
    procedure Mod_Option_OptionZero()
    var
        Observer: Codeunit "Probe Observer";
        Kind: Codeunit "LT DMR Kind";
        a: Option A,B,C,D,E,F,G,H;
        b: Option A,B,C,D,E,F,G,H;
        V: Variant;
    begin
        a := 7;
        b := 0;
        asserterror V := a mod b;
        Observer.ObserveError('err');
        Observer.Expect('err|text', 'Attempted to divide by zero.');
        Observer.Expect('err|code', 'AL:DivideByZero');
        Observer.Verify();
    end;

    [Test]
    procedure Mod_Option_EnumZero()
    var
        Observer: Codeunit "Probe Observer";
        Kind: Codeunit "LT DMR Kind";
        a: Option A,B,C,D,E,F,G,H;
        b: Enum "LT DMR Enum";
        V: Variant;
    begin
        a := 7;
        b := "LT DMR Enum".FromInteger(0);
        asserterror V := a mod b;
        Observer.ObserveError('err');
        Observer.Expect('err|text', 'Attempted to divide by zero.');
        Observer.Expect('err|code', 'AL:DivideByZero');
        Observer.Verify();
    end;

    [Test]
    procedure Mod_Option_DurationZero()
    var
        Observer: Codeunit "Probe Observer";
        Kind: Codeunit "LT DMR Kind";
        a: Option A,B,C,D,E,F,G,H;
        b: Duration;
        V: Variant;
    begin
        a := 7;
        b := 0;
        asserterror V := a mod b;
        Observer.ObserveError('err');
        Observer.Expect('err|text', 'Attempted to divide by zero.');
        Observer.Expect('err|code', 'AL:DivideByZero');
        Observer.Verify();
    end;

    [Test]
    procedure Mod_Option_LitIntZero()
    var
        Observer: Codeunit "Probe Observer";
        Kind: Codeunit "LT DMR Kind";
        a: Option A,B,C,D,E,F,G,H;
        V: Variant;
    begin
        a := 7;
        asserterror V := a mod 0;
        Observer.ObserveError('err');
        Observer.Expect('err|text', 'Attempted to divide by zero.');
        Observer.Expect('err|code', 'AL:DivideByZero');
        Observer.Verify();
    end;

    [Test]
    procedure Mod_Option_LitBigZero()
    var
        Observer: Codeunit "Probe Observer";
        Kind: Codeunit "LT DMR Kind";
        a: Option A,B,C,D,E,F,G,H;
        V: Variant;
    begin
        a := 7;
        asserterror V := a mod 0L;
        Observer.ObserveError('err');
        Observer.Expect('err|text', 'Attempted to divide by zero.');
        Observer.Expect('err|code', 'AL:DivideByZero');
        Observer.Verify();
    end;

    [Test]
    procedure Mod_Option_LitDecZero()
    var
        Observer: Codeunit "Probe Observer";
        Kind: Codeunit "LT DMR Kind";
        a: Option A,B,C,D,E,F,G,H;
        V: Variant;
    begin
        a := 7;
        asserterror V := a mod 0.0;
        Observer.ObserveError('err');
        Observer.Expect('err|text', 'Attempted to divide by zero.');
        Observer.Expect('err|code', 'AL:DivideByZero');
        Observer.Verify();
    end;
}
