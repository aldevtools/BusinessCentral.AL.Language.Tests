// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-operators-and-expressions
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); LT DMR Kind (codeunit 84953)
// Probe: written against local BC 27.5, 28.5 and 29.0 service tiers. The corpus CI matrix confirms.
// BC versions: 27, 28, 29
// Probe for al-runner issue 10643 (review of the result type of div and mod): a Decimal local variable (3.0, 0, 3.4, 3.5, 2.5, 3.6, -3.5 and 3000000000.0) as the argument of an Integer parameter of RecordRef.Field, PadStr and List.Get; the result text in brackets, or the error text and code.
codeunit 66260 "LT DMR Arg Dec Other"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure RecRefField_D3p0()
    var
        Observer: Codeunit "Probe Observer";
        D: Decimal;
        RecRef: RecordRef;
        Res: Text;
    begin
        D := 3.0;
        RecRef.Open(Database::"LT DMR Src");
        Res := RecRef.Field(D).Name;
        Observer.Observe('r', '[' + Res + ']');
        Observer.Expect('r', '[Int]');
        Observer.Verify();
    end;

    [Test]
    procedure RecRefField_D0()
    var
        Observer: Codeunit "Probe Observer";
        D: Decimal;
        RecRef: RecordRef;
        Res: Text;
    begin
        D := 0;
        RecRef.Open(Database::"LT DMR Src");
        Res := RecRef.Field(D).Name;
        Observer.Observe('r', '[' + Res + ']');
        Observer.Expect('r', '[timestamp]');
        Observer.Verify();
    end;

    [Test]
    procedure RecRefField_D3p4()
    var
        Observer: Codeunit "Probe Observer";
        D: Decimal;
        RecRef: RecordRef;
        Res: Text;
    begin
        D := 3.4;
        RecRef.Open(Database::"LT DMR Src");
        asserterror Res := RecRef.Field(D).Name;
        Observer.ObserveError('err');
        Observer.Expect('err|text', 'Overflow under conversion of Microsoft.Dynamics.Nav.Runtime.Decimal18 value 3.4 to System.Int32.');
        Observer.Expect('err|code', 'ConversionCast');
        Observer.Verify();
    end;

    [Test]
    procedure RecRefField_D3p5()
    var
        Observer: Codeunit "Probe Observer";
        D: Decimal;
        RecRef: RecordRef;
        Res: Text;
    begin
        D := 3.5;
        RecRef.Open(Database::"LT DMR Src");
        asserterror Res := RecRef.Field(D).Name;
        Observer.ObserveError('err');
        Observer.Expect('err|text', 'Overflow under conversion of Microsoft.Dynamics.Nav.Runtime.Decimal18 value 3.5 to System.Int32.');
        Observer.Expect('err|code', 'ConversionCast');
        Observer.Verify();
    end;

    [Test]
    procedure RecRefField_D2p5()
    var
        Observer: Codeunit "Probe Observer";
        D: Decimal;
        RecRef: RecordRef;
        Res: Text;
    begin
        D := 2.5;
        RecRef.Open(Database::"LT DMR Src");
        asserterror Res := RecRef.Field(D).Name;
        Observer.ObserveError('err');
        Observer.Expect('err|text', 'Overflow under conversion of Microsoft.Dynamics.Nav.Runtime.Decimal18 value 2.5 to System.Int32.');
        Observer.Expect('err|code', 'ConversionCast');
        Observer.Verify();
    end;

    [Test]
    procedure RecRefField_D3p6()
    var
        Observer: Codeunit "Probe Observer";
        D: Decimal;
        RecRef: RecordRef;
        Res: Text;
    begin
        D := 3.6;
        RecRef.Open(Database::"LT DMR Src");
        asserterror Res := RecRef.Field(D).Name;
        Observer.ObserveError('err');
        Observer.Expect('err|text', 'Overflow under conversion of Microsoft.Dynamics.Nav.Runtime.Decimal18 value 3.6 to System.Int32.');
        Observer.Expect('err|code', 'ConversionCast');
        Observer.Verify();
    end;

    [Test]
    procedure RecRefField_DNeg3p5()
    var
        Observer: Codeunit "Probe Observer";
        D: Decimal;
        RecRef: RecordRef;
        Res: Text;
    begin
        D := -3.5;
        RecRef.Open(Database::"LT DMR Src");
        asserterror Res := RecRef.Field(D).Name;
        Observer.ObserveError('err');
        Observer.Expect('err|text', 'Overflow under conversion of Microsoft.Dynamics.Nav.Runtime.Decimal18 value -3.5 to System.Int32.');
        Observer.Expect('err|code', 'ConversionCast');
        Observer.Verify();
    end;

    [Test]
    procedure RecRefField_D3e9()
    var
        Observer: Codeunit "Probe Observer";
        D: Decimal;
        RecRef: RecordRef;
        Res: Text;
    begin
        D := 3000000000.0;
        RecRef.Open(Database::"LT DMR Src");
        asserterror Res := RecRef.Field(D).Name;
        Observer.ObserveError('err');
        Observer.Expect('err|text', 'Overflow under conversion of Microsoft.Dynamics.Nav.Runtime.Decimal18 value 3000000000.0 to System.Int32.');
        Observer.Expect('err|code', 'ConversionCast');
        Observer.Verify();
    end;

    [Test]
    procedure PadLen_D3p0()
    var
        Observer: Codeunit "Probe Observer";
        D: Decimal;
        Res: Text;
    begin
        D := 3.0;
        Res := PadStr('ab', D, '*');
        Observer.Observe('r', '[' + Res + ']');
        Observer.Expect('r', '[ab*]');
        Observer.Verify();
    end;

    [Test]
    procedure PadLen_D0()
    var
        Observer: Codeunit "Probe Observer";
        D: Decimal;
        Res: Text;
    begin
        D := 0;
        Res := PadStr('ab', D, '*');
        Observer.Observe('r', '[' + Res + ']');
        Observer.Expect('r', '[]');
        Observer.Verify();
    end;

    [Test]
    procedure PadLen_D3p4()
    var
        Observer: Codeunit "Probe Observer";
        D: Decimal;
        Res: Text;
    begin
        D := 3.4;
        asserterror Res := PadStr('ab', D, '*');
        Observer.ObserveError('err');
        Observer.Expect('err|text', 'Overflow under conversion of Microsoft.Dynamics.Nav.Runtime.Decimal18 value 3.4 to System.Int32.');
        Observer.Expect('err|code', 'ConversionCast');
        Observer.Verify();
    end;

    [Test]
    procedure PadLen_D3p5()
    var
        Observer: Codeunit "Probe Observer";
        D: Decimal;
        Res: Text;
    begin
        D := 3.5;
        asserterror Res := PadStr('ab', D, '*');
        Observer.ObserveError('err');
        Observer.Expect('err|text', 'Overflow under conversion of Microsoft.Dynamics.Nav.Runtime.Decimal18 value 3.5 to System.Int32.');
        Observer.Expect('err|code', 'ConversionCast');
        Observer.Verify();
    end;

    [Test]
    procedure PadLen_D2p5()
    var
        Observer: Codeunit "Probe Observer";
        D: Decimal;
        Res: Text;
    begin
        D := 2.5;
        asserterror Res := PadStr('ab', D, '*');
        Observer.ObserveError('err');
        Observer.Expect('err|text', 'Overflow under conversion of Microsoft.Dynamics.Nav.Runtime.Decimal18 value 2.5 to System.Int32.');
        Observer.Expect('err|code', 'ConversionCast');
        Observer.Verify();
    end;

    [Test]
    procedure PadLen_D3p6()
    var
        Observer: Codeunit "Probe Observer";
        D: Decimal;
        Res: Text;
    begin
        D := 3.6;
        asserterror Res := PadStr('ab', D, '*');
        Observer.ObserveError('err');
        Observer.Expect('err|text', 'Overflow under conversion of Microsoft.Dynamics.Nav.Runtime.Decimal18 value 3.6 to System.Int32.');
        Observer.Expect('err|code', 'ConversionCast');
        Observer.Verify();
    end;

    [Test]
    procedure PadLen_DNeg3p5()
    var
        Observer: Codeunit "Probe Observer";
        D: Decimal;
        Res: Text;
    begin
        D := -3.5;
        asserterror Res := PadStr('ab', D, '*');
        Observer.ObserveError('err');
        Observer.Expect('err|text', 'Overflow under conversion of Microsoft.Dynamics.Nav.Runtime.Decimal18 value -3.5 to System.Int32.');
        Observer.Expect('err|code', 'ConversionCast');
        Observer.Verify();
    end;

    [Test]
    procedure PadLen_D3e9()
    var
        Observer: Codeunit "Probe Observer";
        D: Decimal;
        Res: Text;
    begin
        D := 3000000000.0;
        asserterror Res := PadStr('ab', D, '*');
        Observer.ObserveError('err');
        Observer.Expect('err|text', 'Overflow under conversion of Microsoft.Dynamics.Nav.Runtime.Decimal18 value 3000000000.0 to System.Int32.');
        Observer.Expect('err|code', 'ConversionCast');
        Observer.Verify();
    end;

    [Test]
    procedure ListGet_D3p0()
    var
        Observer: Codeunit "Probe Observer";
        D: Decimal;
        Lst: List of [Integer];
        Res: Text;
    begin
        D := 3.0;
        Lst.Add(10);
        Lst.Add(20);
        Lst.Add(30);
        Lst.Add(40);
        Lst.Add(50);
        Res := Format(Lst.Get(D));
        Observer.Observe('r', '[' + Res + ']');
        Observer.Expect('r', '[30]');
        Observer.Verify();
    end;

    [Test]
    procedure ListGet_D0()
    var
        Observer: Codeunit "Probe Observer";
        D: Decimal;
        Lst: List of [Integer];
        Res: Text;
    begin
        D := 0;
        Lst.Add(10);
        Lst.Add(20);
        Lst.Add(30);
        Lst.Add(40);
        Lst.Add(50);
        asserterror Res := Format(Lst.Get(D));
        Observer.ObserveError('err');
        Observer.Expect('err|text', 'An invalid argument was passed to a ''List'' data type method.');
        Observer.Expect('err|code', 'ArgumentOutOfRange');
        Observer.Verify();
    end;

    [Test]
    procedure ListGet_D3p4()
    var
        Observer: Codeunit "Probe Observer";
        D: Decimal;
        Lst: List of [Integer];
        Res: Text;
    begin
        D := 3.4;
        Lst.Add(10);
        Lst.Add(20);
        Lst.Add(30);
        Lst.Add(40);
        Lst.Add(50);
        asserterror Res := Format(Lst.Get(D));
        Observer.ObserveError('err');
        Observer.Expect('err|text', 'Overflow under conversion of Microsoft.Dynamics.Nav.Runtime.Decimal18 value 3.4 to System.Int32.');
        Observer.Expect('err|code', 'ConversionCast');
        Observer.Verify();
    end;

    [Test]
    procedure ListGet_D3p5()
    var
        Observer: Codeunit "Probe Observer";
        D: Decimal;
        Lst: List of [Integer];
        Res: Text;
    begin
        D := 3.5;
        Lst.Add(10);
        Lst.Add(20);
        Lst.Add(30);
        Lst.Add(40);
        Lst.Add(50);
        asserterror Res := Format(Lst.Get(D));
        Observer.ObserveError('err');
        Observer.Expect('err|text', 'Overflow under conversion of Microsoft.Dynamics.Nav.Runtime.Decimal18 value 3.5 to System.Int32.');
        Observer.Expect('err|code', 'ConversionCast');
        Observer.Verify();
    end;

    [Test]
    procedure ListGet_D2p5()
    var
        Observer: Codeunit "Probe Observer";
        D: Decimal;
        Lst: List of [Integer];
        Res: Text;
    begin
        D := 2.5;
        Lst.Add(10);
        Lst.Add(20);
        Lst.Add(30);
        Lst.Add(40);
        Lst.Add(50);
        asserterror Res := Format(Lst.Get(D));
        Observer.ObserveError('err');
        Observer.Expect('err|text', 'Overflow under conversion of Microsoft.Dynamics.Nav.Runtime.Decimal18 value 2.5 to System.Int32.');
        Observer.Expect('err|code', 'ConversionCast');
        Observer.Verify();
    end;

    [Test]
    procedure ListGet_D3p6()
    var
        Observer: Codeunit "Probe Observer";
        D: Decimal;
        Lst: List of [Integer];
        Res: Text;
    begin
        D := 3.6;
        Lst.Add(10);
        Lst.Add(20);
        Lst.Add(30);
        Lst.Add(40);
        Lst.Add(50);
        asserterror Res := Format(Lst.Get(D));
        Observer.ObserveError('err');
        Observer.Expect('err|text', 'Overflow under conversion of Microsoft.Dynamics.Nav.Runtime.Decimal18 value 3.6 to System.Int32.');
        Observer.Expect('err|code', 'ConversionCast');
        Observer.Verify();
    end;

    [Test]
    procedure ListGet_DNeg3p5()
    var
        Observer: Codeunit "Probe Observer";
        D: Decimal;
        Lst: List of [Integer];
        Res: Text;
    begin
        D := -3.5;
        Lst.Add(10);
        Lst.Add(20);
        Lst.Add(30);
        Lst.Add(40);
        Lst.Add(50);
        asserterror Res := Format(Lst.Get(D));
        Observer.ObserveError('err');
        Observer.Expect('err|text', 'Overflow under conversion of Microsoft.Dynamics.Nav.Runtime.Decimal18 value -3.5 to System.Int32.');
        Observer.Expect('err|code', 'ConversionCast');
        Observer.Verify();
    end;

    [Test]
    procedure ListGet_D3e9()
    var
        Observer: Codeunit "Probe Observer";
        D: Decimal;
        Lst: List of [Integer];
        Res: Text;
    begin
        D := 3000000000.0;
        Lst.Add(10);
        Lst.Add(20);
        Lst.Add(30);
        Lst.Add(40);
        Lst.Add(50);
        asserterror Res := Format(Lst.Get(D));
        Observer.ObserveError('err');
        Observer.Expect('err|text', 'Overflow under conversion of Microsoft.Dynamics.Nav.Runtime.Decimal18 value 3000000000.0 to System.Int32.');
        Observer.Expect('err|code', 'ConversionCast');
        Observer.Verify();
    end;
}
