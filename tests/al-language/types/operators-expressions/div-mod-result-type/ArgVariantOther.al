// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-operators-and-expressions
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); LT DMR Kind (codeunit 84953)
// Probe: written against local BC 27.5, 28.5 and 29.0 service tiers. The corpus CI matrix confirms.
// BC versions: 27, 28, 29
// Probe for al-runner issue 10643 (review of the result type of div and mod): a Variant (a Decimal 3.0, a Decimal 3.5, the quotient of a Decimal 6 div 2, an Integer 3, a BigInteger 3, a Decimal 3000000000.0) as the argument of an Integer parameter of RecordRef.Field, PadStr and List.Get; the result text in brackets, or the error text and code.
// Not compiled on BC 27: RecordRef.Field with a Variant is ambiguous there (Field(Integer) or Field(Text), AL0196, raised when the app is published), so the RecRefField tests are inside #if BC28PLUS.
codeunit 66265 "LT DMR Arg Variant Other"
{
    Subtype = Test;
    TestPermissions = Disabled;

#if BC28PLUS
    [Test]
    procedure RecRefField_VDec3()
    var
        Observer: Codeunit "Probe Observer";
        V: Variant;
        D: Decimal;
        RecRef: RecordRef;
        Res: Text;
    begin
        D := 3.0;
        V := D;
        RecRef.Open(Database::"LT DMR Src");
        Res := RecRef.Field(V).Name;
        Observer.Observe('r', '[' + Res + ']');
        Observer.Expect('r', '[Int]');
        Observer.Verify();
    end;

#endif

#if BC28PLUS
    [Test]
    procedure RecRefField_VDec3p5()
    var
        Observer: Codeunit "Probe Observer";
        V: Variant;
        D: Decimal;
        RecRef: RecordRef;
        Res: Text;
    begin
        D := 3.5;
        V := D;
        RecRef.Open(Database::"LT DMR Src");
        asserterror Res := RecRef.Field(V).Name;
        Observer.ObserveError('err');
        Observer.Expect('err|text', 'Overflow under conversion of Microsoft.Dynamics.Nav.Runtime.Decimal18 value 3.5 to System.Int32.');
        Observer.Expect('err|code', 'ConversionCast');
        Observer.Verify();
    end;

#endif

#if BC28PLUS
    [Test]
    procedure RecRefField_VQuot()
    var
        Observer: Codeunit "Probe Observer";
        V: Variant;
        D: Decimal;
        RecRef: RecordRef;
        Res: Text;
    begin
        D := 6;
        V := D div 2;
        RecRef.Open(Database::"LT DMR Src");
        Res := RecRef.Field(V).Name;
        Observer.Observe('r', '[' + Res + ']');
        Observer.Expect('r', '[Int]');
        Observer.Verify();
    end;

#endif

#if BC28PLUS
    [Test]
    procedure RecRefField_VInt3()
    var
        Observer: Codeunit "Probe Observer";
        V: Variant;
        I: Integer;
        RecRef: RecordRef;
        Res: Text;
    begin
        I := 3;
        V := I;
        RecRef.Open(Database::"LT DMR Src");
        Res := RecRef.Field(V).Name;
        Observer.Observe('r', '[' + Res + ']');
        Observer.Expect('r', '[Int]');
        Observer.Verify();
    end;

#endif

#if BC28PLUS
    [Test]
    procedure RecRefField_VBig3()
    var
        Observer: Codeunit "Probe Observer";
        V: Variant;
        B: BigInteger;
        RecRef: RecordRef;
        Res: Text;
    begin
        B := 3;
        V := B;
        RecRef.Open(Database::"LT DMR Src");
        Res := RecRef.Field(V).Name;
        Observer.Observe('r', '[' + Res + ']');
        Observer.Expect('r', '[Int]');
        Observer.Verify();
    end;

#endif

#if BC28PLUS
    [Test]
    procedure RecRefField_VDec3e9()
    var
        Observer: Codeunit "Probe Observer";
        V: Variant;
        D: Decimal;
        RecRef: RecordRef;
        Res: Text;
    begin
        D := 3000000000.0;
        V := D;
        RecRef.Open(Database::"LT DMR Src");
        asserterror Res := RecRef.Field(V).Name;
        Observer.ObserveError('err');
        Observer.Expect('err|text', 'Overflow under conversion of Microsoft.Dynamics.Nav.Runtime.Decimal18 value 3000000000.0 to System.Int32.');
        Observer.Expect('err|code', 'ConversionCast');
        Observer.Verify();
    end;

#endif

    [Test]
    procedure PadLen_VDec3()
    var
        Observer: Codeunit "Probe Observer";
        V: Variant;
        D: Decimal;
        Res: Text;
    begin
        D := 3.0;
        V := D;
        Res := PadStr('ab', V, '*');
        Observer.Observe('r', '[' + Res + ']');
        Observer.Expect('r', '[ab*]');
        Observer.Verify();
    end;

    [Test]
    procedure PadLen_VDec3p5()
    var
        Observer: Codeunit "Probe Observer";
        V: Variant;
        D: Decimal;
        Res: Text;
    begin
        D := 3.5;
        V := D;
        asserterror Res := PadStr('ab', V, '*');
        Observer.ObserveError('err');
        Observer.Expect('err|text', 'Overflow under conversion of Microsoft.Dynamics.Nav.Runtime.Decimal18 value 3.5 to System.Int32.');
        Observer.Expect('err|code', 'ConversionCast');
        Observer.Verify();
    end;

    [Test]
    procedure PadLen_VQuot()
    var
        Observer: Codeunit "Probe Observer";
        V: Variant;
        D: Decimal;
        Res: Text;
    begin
        D := 6;
        V := D div 2;
        Res := PadStr('ab', V, '*');
        Observer.Observe('r', '[' + Res + ']');
        Observer.Expect('r', '[ab*]');
        Observer.Verify();
    end;

    [Test]
    procedure PadLen_VInt3()
    var
        Observer: Codeunit "Probe Observer";
        V: Variant;
        I: Integer;
        Res: Text;
    begin
        I := 3;
        V := I;
        Res := PadStr('ab', V, '*');
        Observer.Observe('r', '[' + Res + ']');
        Observer.Expect('r', '[ab*]');
        Observer.Verify();
    end;

    [Test]
    procedure PadLen_VBig3()
    var
        Observer: Codeunit "Probe Observer";
        V: Variant;
        B: BigInteger;
        Res: Text;
    begin
        B := 3;
        V := B;
        Res := PadStr('ab', V, '*');
        Observer.Observe('r', '[' + Res + ']');
        Observer.Expect('r', '[ab*]');
        Observer.Verify();
    end;

    [Test]
    procedure PadLen_VDec3e9()
    var
        Observer: Codeunit "Probe Observer";
        V: Variant;
        D: Decimal;
        Res: Text;
    begin
        D := 3000000000.0;
        V := D;
        asserterror Res := PadStr('ab', V, '*');
        Observer.ObserveError('err');
        Observer.Expect('err|text', 'Overflow under conversion of Microsoft.Dynamics.Nav.Runtime.Decimal18 value 3000000000.0 to System.Int32.');
        Observer.Expect('err|code', 'ConversionCast');
        Observer.Verify();
    end;

    [Test]
    procedure ListGet_VDec3()
    var
        Observer: Codeunit "Probe Observer";
        V: Variant;
        D: Decimal;
        Lst: List of [Integer];
        Res: Text;
    begin
        D := 3.0;
        V := D;
        Lst.Add(10);
        Lst.Add(20);
        Lst.Add(30);
        Lst.Add(40);
        Lst.Add(50);
        Res := Format(Lst.Get(V));
        Observer.Observe('r', '[' + Res + ']');
        Observer.Expect('r', '[30]');
        Observer.Verify();
    end;

    [Test]
    procedure ListGet_VDec3p5()
    var
        Observer: Codeunit "Probe Observer";
        V: Variant;
        D: Decimal;
        Lst: List of [Integer];
        Res: Text;
    begin
        D := 3.5;
        V := D;
        Lst.Add(10);
        Lst.Add(20);
        Lst.Add(30);
        Lst.Add(40);
        Lst.Add(50);
        asserterror Res := Format(Lst.Get(V));
        Observer.ObserveError('err');
        Observer.Expect('err|text', 'Overflow under conversion of Microsoft.Dynamics.Nav.Runtime.Decimal18 value 3.5 to System.Int32.');
        Observer.Expect('err|code', 'ConversionCast');
        Observer.Verify();
    end;

    [Test]
    procedure ListGet_VQuot()
    var
        Observer: Codeunit "Probe Observer";
        V: Variant;
        D: Decimal;
        Lst: List of [Integer];
        Res: Text;
    begin
        D := 6;
        V := D div 2;
        Lst.Add(10);
        Lst.Add(20);
        Lst.Add(30);
        Lst.Add(40);
        Lst.Add(50);
        Res := Format(Lst.Get(V));
        Observer.Observe('r', '[' + Res + ']');
        Observer.Expect('r', '[30]');
        Observer.Verify();
    end;

    [Test]
    procedure ListGet_VInt3()
    var
        Observer: Codeunit "Probe Observer";
        V: Variant;
        I: Integer;
        Lst: List of [Integer];
        Res: Text;
    begin
        I := 3;
        V := I;
        Lst.Add(10);
        Lst.Add(20);
        Lst.Add(30);
        Lst.Add(40);
        Lst.Add(50);
        Res := Format(Lst.Get(V));
        Observer.Observe('r', '[' + Res + ']');
        Observer.Expect('r', '[30]');
        Observer.Verify();
    end;

    [Test]
    procedure ListGet_VBig3()
    var
        Observer: Codeunit "Probe Observer";
        V: Variant;
        B: BigInteger;
        Lst: List of [Integer];
        Res: Text;
    begin
        B := 3;
        V := B;
        Lst.Add(10);
        Lst.Add(20);
        Lst.Add(30);
        Lst.Add(40);
        Lst.Add(50);
        Res := Format(Lst.Get(V));
        Observer.Observe('r', '[' + Res + ']');
        Observer.Expect('r', '[30]');
        Observer.Verify();
    end;

    [Test]
    procedure ListGet_VDec3e9()
    var
        Observer: Codeunit "Probe Observer";
        V: Variant;
        D: Decimal;
        Lst: List of [Integer];
        Res: Text;
    begin
        D := 3000000000.0;
        V := D;
        Lst.Add(10);
        Lst.Add(20);
        Lst.Add(30);
        Lst.Add(40);
        Lst.Add(50);
        asserterror Res := Format(Lst.Get(V));
        Observer.ObserveError('err');
        Observer.Expect('err|text', 'Overflow under conversion of Microsoft.Dynamics.Nav.Runtime.Decimal18 value 3000000000.0 to System.Int32.');
        Observer.Expect('err|code', 'ConversionCast');
        Observer.Verify();
    end;
}
