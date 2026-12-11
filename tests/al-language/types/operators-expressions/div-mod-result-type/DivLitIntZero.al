// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-operators-and-expressions
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); LT DMR Kind (codeunit 50400)
// Probe: written against local BC 27.5, 28.5 and 29.0 service tiers (Linux); every literal asserted below is what those tiers produced, identical on all three. The corpus CI matrix confirms.
// BC versions: 27, 28, 29
// Probe for al-runner issue 10643: the result type of div and mod. Corpus pull request 2099 measures `V := Dec div 1` only (Decimal, with the BC 27.5 conversion text);
// this folder measures the whole operator family.
// The result-type rule (div and mod, per operand pair) is measured in the matrix files of this folder; see the header of DivInteger.al.
// This file: the same pairs with a right operand of 0 (variable or literal; a literal dividend with a literal 0 does not compile: must-not-compile case 5302). Every pair raises
// "Attempted to divide by zero." (code AL:DivideByZero), whatever the operand types; the Variant is never assigned.
codeunit 50440 "LT DMR Div LitInt Zero"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure Div_LitInt_IntegerZero()
    var
        Observer: Codeunit "Probe Observer";
        Kind: Codeunit "LT DMR Kind";
        b: Integer;
        V: Variant;
    begin
        b := 0;
        asserterror V := 7 div b;
        Observer.ObserveError('err');
        Observer.Expect('err|text', 'Attempted to divide by zero.');
        Observer.Expect('err|code', 'AL:DivideByZero');
        Observer.Verify();
    end;

    [Test]
    procedure Div_LitInt_BigIntegerZero()
    var
        Observer: Codeunit "Probe Observer";
        Kind: Codeunit "LT DMR Kind";
        b: BigInteger;
        V: Variant;
    begin
        b := 0;
        asserterror V := 7 div b;
        Observer.ObserveError('err');
        Observer.Expect('err|text', 'Attempted to divide by zero.');
        Observer.Expect('err|code', 'AL:DivideByZero');
        Observer.Verify();
    end;

    [Test]
    procedure Div_LitInt_DecimalZero()
    var
        Observer: Codeunit "Probe Observer";
        Kind: Codeunit "LT DMR Kind";
        b: Decimal;
        V: Variant;
    begin
        b := 0;
        asserterror V := 7 div b;
        Observer.ObserveError('err');
        Observer.Expect('err|text', 'Attempted to divide by zero.');
        Observer.Expect('err|code', 'AL:DivideByZero');
        Observer.Verify();
    end;

    [Test]
    procedure Div_LitInt_CharZero()
    var
        Observer: Codeunit "Probe Observer";
        Kind: Codeunit "LT DMR Kind";
        b: Char;
        V: Variant;
    begin
        b := 0;
        asserterror V := 7 div b;
        Observer.ObserveError('err');
        Observer.Expect('err|text', 'Attempted to divide by zero.');
        Observer.Expect('err|code', 'AL:DivideByZero');
        Observer.Verify();
    end;

    [Test]
    procedure Div_LitInt_ByteZero()
    var
        Observer: Codeunit "Probe Observer";
        Kind: Codeunit "LT DMR Kind";
        b: Byte;
        V: Variant;
    begin
        b := 0;
        asserterror V := 7 div b;
        Observer.ObserveError('err');
        Observer.Expect('err|text', 'Attempted to divide by zero.');
        Observer.Expect('err|code', 'AL:DivideByZero');
        Observer.Verify();
    end;

    [Test]
    procedure Div_LitInt_OptionZero()
    var
        Observer: Codeunit "Probe Observer";
        Kind: Codeunit "LT DMR Kind";
        b: Option A,B,C,D,E,F,G,H;
        V: Variant;
    begin
        b := 0;
        asserterror V := 7 div b;
        Observer.ObserveError('err');
        Observer.Expect('err|text', 'Attempted to divide by zero.');
        Observer.Expect('err|code', 'AL:DivideByZero');
        Observer.Verify();
    end;

    [Test]
    procedure Div_LitInt_EnumZero()
    var
        Observer: Codeunit "Probe Observer";
        Kind: Codeunit "LT DMR Kind";
        b: Enum "LT DMR Enum";
        V: Variant;
    begin
        b := "LT DMR Enum".FromInteger(0);
        asserterror V := 7 div b;
        Observer.ObserveError('err');
        Observer.Expect('err|text', 'Attempted to divide by zero.');
        Observer.Expect('err|code', 'AL:DivideByZero');
        Observer.Verify();
    end;

    [Test]
    procedure Div_LitInt_DurationZero()
    var
        Observer: Codeunit "Probe Observer";
        Kind: Codeunit "LT DMR Kind";
        b: Duration;
        V: Variant;
    begin
        b := 0;
        asserterror V := 7 div b;
        Observer.ObserveError('err');
        Observer.Expect('err|text', 'Attempted to divide by zero.');
        Observer.Expect('err|code', 'AL:DivideByZero');
        Observer.Verify();
    end;
}
