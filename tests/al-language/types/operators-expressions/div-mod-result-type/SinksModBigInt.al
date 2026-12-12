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
// This file: where the mod result goes: a local Variant, a global Variant, a by-value Variant parameter, a var Variant parameter, a Variant return value (unnamed and named),
// and the two elements of an array of Variant (a List or Dictionary of Variant does not compile: must-not-compile case 5303). Every sink keeps the type of the matrix cell.
codeunit 50466 "LT DMR Sinks Mod BigInt"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        GlobalV: Variant;

    [Test]
    procedure Sinks_Mod_BigInt()
    var
        Observer: Codeunit "Probe Observer";
        Kind: Codeunit "LT DMR Kind";
        a: BigInteger;
        b: Integer;
        V: Variant;
        Out: Variant;
        Arr: array[2] of Variant;
    begin
        a := 7;
        b := 2;
        V := a mod b;
        Observer.Observe('local', Kind.Describe(V));
        GlobalV := a mod b;
        Observer.Observe('global', Kind.Describe(GlobalV));
        Observer.Observe('param_byvalue', ByValue(a mod b));
        Fill(Out, a, b);
        Observer.Observe('param_byvar', Kind.Describe(Out));
        Observer.Observe('return', Kind.Describe(Ret(a, b)));
        Observer.Observe('return_named', Kind.Describe(RetNamed(a, b)));
        Arr[1] := a mod b;
        Observer.Observe('array_direct', Kind.Describe(Arr[1]));
        Arr[2] := V;
        Observer.Observe('array_variant', Kind.Describe(Arr[2]));
        Observer.Expect('local', 'BigInteger,|1|1');
        Observer.Expect('global', 'BigInteger,|1|1');
        Observer.Expect('param_byvalue', 'BigInteger,|1|1');
        Observer.Expect('param_byvar', 'BigInteger,|1|1');
        Observer.Expect('return', 'BigInteger,|1|1');
        Observer.Expect('return_named', 'BigInteger,|1|1');
        Observer.Expect('array_direct', 'BigInteger,|1|1');
        Observer.Expect('array_variant', 'BigInteger,|1|1');
        Observer.Verify();
    end;

    local procedure ByValue(P: Variant): Text
    var
        Kind: Codeunit "LT DMR Kind";
    begin
        exit(Kind.Describe(P));
    end;

    local procedure Fill(var P: Variant; a: BigInteger; b: Integer)
    begin
        P := a mod b;
    end;

    local procedure Ret(a: BigInteger; b: Integer): Variant
    begin
        exit(a mod b);
    end;

    local procedure RetNamed(a: BigInteger; b: Integer) R: Variant
    begin
        R := a mod b;
    end;
}
