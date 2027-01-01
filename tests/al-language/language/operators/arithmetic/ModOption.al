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
// This file: one test per pair (left operand kind fixed by the file, right operand kind by the test name); the Variant V receives `a mod b` (the test sets a = 7, b = 2).
// Pairs that do not compile (an Enum with a BigInteger, Decimal or Duration operand: AL0175) are must-not-compile cases 5300 and 5301.
codeunit 50426 "LT DMR Mod Option"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure Mod_Option_Integer()
    var
        Observer: Codeunit "Probe Observer";
        Kind: Codeunit "LT DMR Kind";
        a: Option A,B,C,D,E,F,G,H;
        b: Integer;
        V: Variant;
    begin
        a := 7;
        b := 2;
        V := a mod b;
        Observer.Observe('kind', Kind.Describe(V));
        Observer.Expect('kind', 'Integer,|1|1');
        Observer.Verify();
    end;

    [Test]
    procedure Mod_Option_BigInteger()
    var
        Observer: Codeunit "Probe Observer";
        Kind: Codeunit "LT DMR Kind";
        a: Option A,B,C,D,E,F,G,H;
        b: BigInteger;
        V: Variant;
    begin
        a := 7;
        b := 2;
        V := a mod b;
        Observer.Observe('kind', Kind.Describe(V));
        Observer.Expect('kind', 'BigInteger,|1|1');
        Observer.Verify();
    end;

    [Test]
    procedure Mod_Option_Decimal()
    var
        Observer: Codeunit "Probe Observer";
        Kind: Codeunit "LT DMR Kind";
        a: Option A,B,C,D,E,F,G,H;
        b: Decimal;
        V: Variant;
    begin
        a := 7;
        b := 2;
        V := a mod b;
        Observer.Observe('kind', Kind.Describe(V));
        Observer.Expect('kind', 'Decimal,|1|1');
        Observer.Verify();
    end;

    [Test]
    procedure Mod_Option_Char()
    var
        Observer: Codeunit "Probe Observer";
        Kind: Codeunit "LT DMR Kind";
        a: Option A,B,C,D,E,F,G,H;
        b: Char;
        V: Variant;
    begin
        a := 7;
        b := 2;
        V := a mod b;
        Observer.Observe('kind', Kind.Describe(V));
        Observer.Expect('kind', 'Integer,|1|1');
        Observer.Verify();
    end;

    [Test]
    procedure Mod_Option_Byte()
    var
        Observer: Codeunit "Probe Observer";
        Kind: Codeunit "LT DMR Kind";
        a: Option A,B,C,D,E,F,G,H;
        b: Byte;
        V: Variant;
    begin
        a := 7;
        b := 2;
        V := a mod b;
        Observer.Observe('kind', Kind.Describe(V));
        Observer.Expect('kind', 'Integer,|1|1');
        Observer.Verify();
    end;

    [Test]
    procedure Mod_Option_Option()
    var
        Observer: Codeunit "Probe Observer";
        Kind: Codeunit "LT DMR Kind";
        a: Option A,B,C,D,E,F,G,H;
        b: Option A,B,C,D,E,F,G,H;
        V: Variant;
    begin
        a := 7;
        b := 2;
        V := a mod b;
        Observer.Observe('kind', Kind.Describe(V));
        Observer.Expect('kind', 'Integer,|1|1');
        Observer.Verify();
    end;

    [Test]
    procedure Mod_Option_Enum()
    var
        Observer: Codeunit "Probe Observer";
        Kind: Codeunit "LT DMR Kind";
        a: Option A,B,C,D,E,F,G,H;
        b: Enum "LT DMR Enum";
        V: Variant;
    begin
        a := 7;
        b := "LT DMR Enum".FromInteger(2);
        V := a mod b;
        Observer.Observe('kind', Kind.Describe(V));
        Observer.Expect('kind', 'Integer,|1|1');
        Observer.Verify();
    end;

    [Test]
    procedure Mod_Option_Duration()
    var
        Observer: Codeunit "Probe Observer";
        Kind: Codeunit "LT DMR Kind";
        a: Option A,B,C,D,E,F,G,H;
        b: Duration;
        V: Variant;
    begin
        a := 7;
        b := 2;
        V := a mod b;
        Observer.Observe('kind', Kind.Describe(V));
        Observer.Expect('kind', 'BigInteger,|1|1');
        Observer.Verify();
    end;

    [Test]
    procedure Mod_Option_LitInt()
    var
        Observer: Codeunit "Probe Observer";
        Kind: Codeunit "LT DMR Kind";
        a: Option A,B,C,D,E,F,G,H;
        V: Variant;
    begin
        a := 7;
        V := a mod 2;
        Observer.Observe('kind', Kind.Describe(V));
        Observer.Expect('kind', 'Integer,|1|1');
        Observer.Verify();
    end;

    [Test]
    procedure Mod_Option_LitBig()
    var
        Observer: Codeunit "Probe Observer";
        Kind: Codeunit "LT DMR Kind";
        a: Option A,B,C,D,E,F,G,H;
        V: Variant;
    begin
        a := 7;
        V := a mod 2L;
        Observer.Observe('kind', Kind.Describe(V));
        Observer.Expect('kind', 'BigInteger,|1|1');
        Observer.Verify();
    end;

    [Test]
    procedure Mod_Option_LitDec()
    var
        Observer: Codeunit "Probe Observer";
        Kind: Codeunit "LT DMR Kind";
        a: Option A,B,C,D,E,F,G,H;
        V: Variant;
    begin
        a := 7;
        V := a mod 2.0;
        Observer.Observe('kind', Kind.Describe(V));
        Observer.Expect('kind', 'Decimal,|1|1');
        Observer.Verify();
    end;
}
