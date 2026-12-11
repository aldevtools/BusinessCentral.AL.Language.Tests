// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-operators-and-expressions
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); LT DMR Kind (codeunit 50400)
// Probe: written against local BC 27.5, 28.5 and 29.0 service tiers (Linux); every literal asserted below is what those tiers produced, identical on all three. The corpus CI matrix confirms.
// BC versions: 27, 28, 29
// Probe for al-runner issue 10643: the result type of div and mod. Corpus pull request 2099 measures `V := Dec div 1` only (Decimal, with the BC 27.5 conversion text);
// this folder measures the whole operator family.
// The result-type rule (div and mod, per operand pair) is measured in the matrix files of this folder; see the header of DivInteger.al.
// This file: where the mod result goes: a local Variant, a global Variant, a by-value Variant parameter, a var Variant parameter, a Variant return value (unnamed and named),
// and the two elements of an array of Variant (a List or Dictionary of Variant does not compile: must-not-compile case 5303). Every sink keeps the type of the matrix cell.
codeunit 50467 "LT DMR Sinks Mod DecInt"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        GlobalV: Variant;

    [Test]
    procedure Sinks_Mod_DecInt()
    var
        Observer: Codeunit "Probe Observer";
        Kind: Codeunit "LT DMR Kind";
        a: Decimal;
        b: Integer;
        V: Variant;
        Out: Variant;
        Arr: array[2] of Variant;
    begin
        a := 7.5;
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
        Observer.Expect('local', 'Decimal,|1.5|1.5');
        Observer.Expect('global', 'Decimal,|1.5|1.5');
        Observer.Expect('param_byvalue', 'Decimal,|1.5|1.5');
        Observer.Expect('param_byvar', 'Decimal,|1.5|1.5');
        Observer.Expect('return', 'Decimal,|1.5|1.5');
        Observer.Expect('return_named', 'Decimal,|1.5|1.5');
        Observer.Expect('array_direct', 'Decimal,|1.5|1.5');
        Observer.Expect('array_variant', 'Decimal,|1.5|1.5');
        Observer.Verify();
    end;

    local procedure ByValue(P: Variant): Text
    var
        Kind: Codeunit "LT DMR Kind";
    begin
        exit(Kind.Describe(P));
    end;

    local procedure Fill(var P: Variant; a: Decimal; b: Integer)
    begin
        P := a mod b;
    end;

    local procedure Ret(a: Decimal; b: Integer): Variant
    begin
        exit(a mod b);
    end;

    local procedure RetNamed(a: Decimal; b: Integer) R: Variant
    begin
        R := a mod b;
    end;
}
