// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/system/system-power-method
// Scope: in-scope
// Fixtures used: Probe Observer (69160); own helper codeunit 75014, test codeunits 75015 to 75019
// Probe (AL Runner issue 10444): Power(Number, Exponent) over 270 cells of Decimal bases and exponents, each run in a TryFunction (Power,
//   then Format(R, 0, 9)) and recorded as the formatted value or as "ERR <GetLastErrorCode> | <GetLastErrorText>". What the cells show:
//   - a positive WHOLE exponent from 1 to 2147483646 is computed by square and multiply, lowest bit of the exponent first, and every
//     product BC keeps has at most 18 significant digits and at most 18 decimals, half away from zero: 1.0001^100 is
//     1.01004966209287656 (the exact value ends in 657), 0.9999^100000 has 18 decimals, 0.5^60 is 1E-18 and 0.5^61 is 0, 5^27 and
//     the like round the same way. There is no limit at 10000: 1.0001^10001 and 1.0000000001^2147483646 are 18-digit products too;
//   - from 2147483647 on, and for every negative or fractional exponent, BC answers a double of 15 significant digits
//     (1.0000000001^2147483647 is 1.23954996520806, 6^-2 is 0.0277777777777778);
//   - the limit of the Decimal range: a squaring whose exact product passes the largest .NET Decimal raises AL:Overflow
//     (281474976710656^2, 8^32); the last product of the running result and the base whose 18-digit round-up passes it holds
//     79228162514264337500000000000 (2^96, 4^48, 16^24, 256^12, 65536^6, 4294967296^3, and negative for -4294967296^3); one whose exact
//     value passes it raises AL:Overflow (2^97, 3^61, 2^200);
//   - the reporter's chain (codeunit 75019): Power(10, Power(Power(6, d), -0.5)) with d = -2 gives 10^6, because Evaluate('-0,5') is -5
//     in an en-US session, not -0.5, so the formula of the report does not overflow in Power.
//   Measured on a local BC 27.5, 28.5 and 29.0 (Linux, W1, en-US session): all 34 probe tests gave the same readings on the three
//   versions, so they hold on every version with no version guard.
// BC versions: 27, 28, 29
codeunit 75014 "LT PW Helper"
{
    var
        B: Decimal;
        E: Decimal;
        R: Decimal;
        T: Text;

    [TryFunction]
    local procedure Try(BaseText: Text; ExponentText: Text)
    begin
        Evaluate(B, BaseText, 9);
        Evaluate(E, ExponentText, 9);
        R := Power(B, E);
        T := Format(R, 0, 9);
    end;

    procedure Cell(BaseText: Text; ExponentText: Text): Text
    begin
        if Try(BaseText, ExponentText) then
            exit(T);
        exit('ERR ' + GetLastErrorCode() + ' | ' + GetLastErrorText());
    end;
}


// Whole exponent, small bases
codeunit 75015 "LT PW Wholeexponent"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        H: Codeunit "LT PW Helper";

    [Test]
    procedure Formula_1()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('843^3', H.Cell('843', '3'));
        Observer.Observe('599077107^1', H.Cell('599077107', '1'));
        Observer.Observe('6^-2', H.Cell('6', '-2'));
        Observer.Observe('6^-1.999999999999999998', H.Cell('6', '-1.999999999999999998'));
        Observer.Observe('6^-1.99998', H.Cell('6', '-1.99998'));
        Observer.Observe('6^-2.00001', H.Cell('6', '-2.00001'));
        Observer.Observe('0.027777777777777778^-0.5', H.Cell('0.027777777777777778', '-0.5'));
        Observer.Observe('0.0277777777777778^-0.5', H.Cell('0.0277777777777778', '-0.5'));
        Observer.Observe('0.02777777777777777^-0.5', H.Cell('0.02777777777777777', '-0.5'));
        Observer.Observe('0.0278^-0.5', H.Cell('0.0278', '-0.5'));
        Observer.Expect('843^3', '599077107');
        Observer.Expect('599077107^1', '599077107');
        Observer.Expect('6^-2', '0.0277777777777778');
        Observer.Expect('6^-1.999999999999999998', '0.0277777777777778');
        Observer.Expect('6^-1.99998', '0.0277787732175409');
        Observer.Expect('6^-2.00001', '0.027777280071273');
        Observer.Expect('0.027777777777777778^-0.5', '6');
        Observer.Expect('0.0277777777777778^-0.5', '6');
        Observer.Expect('0.02777777777777777^-0.5', '6');
        Observer.Expect('0.0278^-0.5', '5.99760143904067');
        Observer.Verify();
    end;

    [Test]
    procedure Formula_2()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('0.02778^-0.5', H.Cell('0.02778', '-0.5'));
        Observer.Observe('10^6', H.Cell('10', '6'));
        Observer.Observe('10^5.999999999999999', H.Cell('10', '5.999999999999999'));
        Observer.Observe('10^5.99996', H.Cell('10', '5.99996'));
        Observer.Observe('10^6.000000000000001', H.Cell('10', '6.000000000000001'));
        Observer.Observe('6^-5', H.Cell('6', '-5'));
        Observer.Observe('0.027777777777777778^-5', H.Cell('0.027777777777777778', '-5'));
        Observer.Observe('10^60466176', H.Cell('10', '60466176'));
        Observer.Observe('10^1000', H.Cell('10', '1000'));
        Observer.Observe('10^100', H.Cell('10', '100'));
        Observer.Expect('0.02778^-0.5', '5.99976001439904');
        Observer.Expect('10^6', '1000000');
        Observer.Expect('10^5.999999999999999', '999999.999999998');
        Observer.Expect('10^5.99996', '999907.900837668');
        Observer.Expect('10^6.000000000000001', '1000000');
        Observer.Expect('6^-5', '0.000128600823045268');
        Observer.Expect('0.027777777777777778^-5', '60466176');
        Observer.Expect('10^60466176', 'ERR AL:Overflow | Value was either too large or too small for a Decimal.');
        Observer.Expect('10^1000', 'ERR AL:Overflow | Value was either too large or too small for a Decimal.');
        Observer.Expect('10^100', 'ERR AL:Overflow | Value was either too large or too small for a Decimal.');
        Observer.Verify();
    end;

    [Test]
    procedure NearOne_1()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('1.0000001^0.5', H.Cell('1.0000001', '0.5'));
        Observer.Observe('1^0.5', H.Cell('1', '0.5'));
        Observer.Observe('0.9999999^-0.5', H.Cell('0.9999999', '-0.5'));
        Observer.Observe('1.5^0.5', H.Cell('1.5', '0.5'));
        Observer.Observe('1.0000000001^100000', H.Cell('1.0000000001', '100000'));
        Observer.Observe('1.0000000001^0.5', H.Cell('1.0000000001', '0.5'));
        Observer.Observe('0.999999999999999999^0.5', H.Cell('0.999999999999999999', '0.5'));
        Observer.Observe('1.000000000000000001^-0.5', H.Cell('1.000000000000000001', '-0.5'));
        Observer.Observe('1^10000.5', H.Cell('1', '10000.5'));
        Observer.Observe('1^-10000.5', H.Cell('1', '-10000.5'));
        Observer.Expect('1.0000001^0.5', '1.00000005');
        Observer.Expect('1^0.5', '1');
        Observer.Expect('0.9999999^-0.5', '1.00000005');
        Observer.Expect('1.5^0.5', '1.22474487139159');
        Observer.Expect('1.0000000001^100000', '1.00001000004998242');
        Observer.Expect('1.0000000001^0.5', '1.00000000005');
        Observer.Expect('0.999999999999999999^0.5', '1');
        Observer.Expect('1.000000000000000001^-0.5', '1');
        Observer.Expect('1^10000.5', '1');
        Observer.Expect('1^-10000.5', '1');
        Observer.Verify();
    end;

    [Test]
    procedure NearOne_2()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('1^1000000000', H.Cell('1', '1000000000'));
        Observer.Observe('1.0001^10000', H.Cell('1.0001', '10000'));
        Observer.Observe('1.0001^10001', H.Cell('1.0001', '10001'));
        Observer.Observe('1.0001^-10001', H.Cell('1.0001', '-10001'));
        Observer.Observe('1.0001^20000', H.Cell('1.0001', '20000'));
        Observer.Expect('1^1000000000', '1');
        Observer.Expect('1.0001^10000', '2.71814592682522138');
        Observer.Expect('1.0001^10001', '2.71841774141790389');
        Observer.Expect('1.0001^-10001', '0.367861048272337');
        Observer.Expect('1.0001^20000', '7.38831727951654179');
        Observer.Verify();
    end;

    [Test]
    procedure Shape_1()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('-1.0001^10001', H.Cell('-1.0001', '10001'));
        Observer.Observe('-1.0001^3', H.Cell('-1.0001', '3'));
        Observer.Observe('-0.9999^10000', H.Cell('-0.9999', '10000'));
        Observer.Observe('-0.9999^10001', H.Cell('-0.9999', '10001'));
        Observer.Observe('0.0001^4', H.Cell('0.0001', '4'));
        Observer.Observe('0.0001^5', H.Cell('0.0001', '5'));
        Observer.Observe('0.001^6', H.Cell('0.001', '6'));
        Observer.Observe('0.001^7', H.Cell('0.001', '7'));
        Observer.Observe('0.1^18', H.Cell('0.1', '18'));
        Observer.Observe('0.1^19', H.Cell('0.1', '19'));
        Observer.Expect('-1.0001^10001', '-2.71841774141790389');
        Observer.Expect('-1.0001^3', '-1.000300030001');
        Observer.Expect('-0.9999^10000', '0.367861046432929598');
        Observer.Expect('-0.9999^10001', '-0.367824260328286305');
        Observer.Expect('0.0001^4', '0.0000000000000001');
        Observer.Expect('0.0001^5', '0');
        Observer.Expect('0.001^6', '0.000000000000000001');
        Observer.Expect('0.001^7', '0');
        Observer.Expect('0.1^18', '0.000000000000000001');
        Observer.Expect('0.1^19', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Shape_2()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('0^100000', H.Cell('0', '100000'));
        Observer.Observe('0^2', H.Cell('0', '2'));
        Observer.Observe('0^1', H.Cell('0', '1'));
        Observer.Observe('0.1234567890123456789^1', H.Cell('0.1234567890123456789', '1'));
        Observer.Observe('1234567.123456789012345678^1', H.Cell('1234567.123456789012345678', '1'));
        Observer.Observe('1234567.123456789012345678^2', H.Cell('1234567.123456789012345678', '2'));
        Observer.Observe('5^0', H.Cell('5', '0'));
        Observer.Observe('0.1234567890123456789^0', H.Cell('0.1234567890123456789', '0'));
        Observer.Observe('99999999999999.999^2', H.Cell('99999999999999.999', '2'));
        Observer.Observe('0.999999999999999999^2', H.Cell('0.999999999999999999', '2'));
        Observer.Expect('0^100000', '0');
        Observer.Expect('0^2', '0');
        Observer.Expect('0^1', '0');
        Observer.Expect('0.1234567890123456789^1', '0.123456789012345678');
        Observer.Expect('1234567.123456789012345678^1', '1234567.12345678901');
        Observer.Expect('1234567.123456789012345678^2', '1524155982320.37052');
        Observer.Expect('5^0', '1');
        Observer.Expect('0.1234567890123456789^0', '1');
        Observer.Expect('99999999999999.999^2', 'ERR OutsidePermittedRange | The value of Decimal parameter  is outside of the permitted range. The current value is: 9,999,999,999,999,999,800,000,000,000. The permitted range is: from -999,999,999,999,999.99 to 999,999,999,999,999.99.');
        Observer.Expect('0.999999999999999999^2', '0.999999999999999998');
        Observer.Verify();
    end;

    [Test]
    procedure Shape_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('1.000000000000000001^2', H.Cell('1.000000000000000001', '2'));
        Observer.Observe('1.000000000000000001^3', H.Cell('1.000000000000000001', '3'));
        Observer.Observe('1.1^2', H.Cell('1.1', '2'));
        Observer.Observe('3.0000000000000000001^3', H.Cell('3.0000000000000000001', '3'));
        Observer.Expect('1.000000000000000001^2', '1');
        Observer.Expect('1.000000000000000001^3', '1');
        Observer.Expect('1.1^2', '1.21');
        Observer.Expect('3.0000000000000000001^3', '27');
        Observer.Verify();
    end;

    [Test]
    procedure Digits_1()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('2^0.5', H.Cell('2', '0.5'));
        Observer.Observe('2^0.333333333333333333', H.Cell('2', '0.333333333333333333'));
        Observer.Observe('1000000^0.5', H.Cell('1000000', '0.5'));
        Observer.Observe('123456789^0.5', H.Cell('123456789', '0.5'));
        Observer.Observe('12345.6789^2', H.Cell('12345.6789', '2'));
        Observer.Observe('3^-40', H.Cell('3', '-40'));
        Observer.Observe('3^40.5', H.Cell('3', '40.5'));
        Observer.Observe('2^1E-18', H.Cell('2', '1E-18'));
        Observer.Observe('2^-1E-18', H.Cell('2', '-1E-18'));
        Observer.Observe('2^10000', H.Cell('2', '10000'));
        Observer.Expect('2^0.5', '1.4142135623731');
        Observer.Expect('2^0.333333333333333333', '1.25992104989487');
        Observer.Expect('1000000^0.5', '1000');
        Observer.Expect('123456789^0.5', '11111.1110605556');
        Observer.Expect('12345.6789^2', '152415787.50190521');
        Observer.Expect('3^-40', '0');
        Observer.Expect('3^40.5', 'ERR OutsidePermittedRange | The value of Decimal parameter  is outside of the permitted range. The current value is: 21,057,694,276,511,800,000. The permitted range is: from -999,999,999,999,999.99 to 999,999,999,999,999.99.');
        Observer.Expect('2^1E-18', '1');
        Observer.Expect('2^-1E-18', '1');
        Observer.Expect('2^10000', 'ERR AL:Overflow | Value was either too large or too small for a Decimal.');
        Observer.Verify();
    end;

    [Test]
    procedure Digits_2()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('1.5^10000', H.Cell('1.5', '10000'));
        Observer.Observe('1.5^-10000', H.Cell('1.5', '-10000'));
        Observer.Observe('1.5^10000.0', H.Cell('1.5', '10000.0'));
        Observer.Observe('2^62', H.Cell('2', '62'));
        Observer.Observe('2^-62', H.Cell('2', '-62'));
        Observer.Observe('2^62.5', H.Cell('2', '62.5'));
        Observer.Observe('5^-0.5', H.Cell('5', '-0.5'));
        Observer.Observe('9^0.5', H.Cell('9', '0.5'));
        Observer.Observe('9^-0.5', H.Cell('9', '-0.5'));
        Observer.Observe('100^0.5', H.Cell('100', '0.5'));
        Observer.Expect('1.5^10000', 'ERR AL:Overflow | Value was either too large or too small for a Decimal.');
        Observer.Expect('1.5^-10000', '0');
        Observer.Expect('1.5^10000.0', 'ERR AL:Overflow | Value was either too large or too small for a Decimal.');
        Observer.Expect('2^62', 'ERR OutsidePermittedRange | The value of Decimal parameter  is outside of the permitted range. The current value is: 4,611,686,018,427,387,900. The permitted range is: from -999,999,999,999,999.99 to 999,999,999,999,999.99.');
        Observer.Expect('2^-62', '0');
        Observer.Expect('2^62.5', 'ERR OutsidePermittedRange | The value of Decimal parameter  is outside of the permitted range. The current value is: 6,521,908,912,666,390,000. The permitted range is: from -999,999,999,999,999.99 to 999,999,999,999,999.99.');
        Observer.Expect('5^-0.5', '0.447213595499958');
        Observer.Expect('9^0.5', '3');
        Observer.Expect('9^-0.5', '0.333333333333333');
        Observer.Expect('100^0.5', '10');
        Observer.Verify();
    end;

    [Test]
    procedure Digits_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('1E-10^0.5', H.Cell('1E-10', '0.5'));
        Observer.Observe('0.0001^-2', H.Cell('0.0001', '-2'));
        Observer.Observe('12345.678901234^-2.5', H.Cell('12345.678901234', '-2.5'));
        Observer.Expect('1E-10^0.5', '0.00001');
        Observer.Expect('0.0001^-2', '100000000');
        Observer.Expect('12345.678901234^-2.5', '0.000000000059049001');
        Observer.Verify();
    end;
}


// Exponent steps and range
codeunit 75016 "LT PW Exponentstepsandrange"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        H: Codeunit "LT PW Helper";

    [Test]
    procedure BigExp_1()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('1.0001^10', H.Cell('1.0001', '10'));
        Observer.Observe('1.0001^100', H.Cell('1.0001', '100'));
        Observer.Observe('1.0001^1000', H.Cell('1.0001', '1000'));
        Observer.Observe('1.0001^5000', H.Cell('1.0001', '5000'));
        Observer.Observe('1.0001^9999', H.Cell('1.0001', '9999'));
        Observer.Observe('1.0001^10000', H.Cell('1.0001', '10000'));
        Observer.Observe('1.0001^10001', H.Cell('1.0001', '10001'));
        Observer.Observe('1.0001^50000', H.Cell('1.0001', '50000'));
        Observer.Observe('1.0001^100000', H.Cell('1.0001', '100000'));
        Observer.Observe('1.0001^1000000', H.Cell('1.0001', '1000000'));
        Observer.Expect('1.0001^10', '1.001000450120021');
        Observer.Expect('1.0001^100', '1.01004966209287656');
        Observer.Expect('1.0001^1000', '1.10516539260323256');
        Observer.Expect('1.0001^5000', '1.64868005593117472');
        Observer.Expect('1.0001^9999', '2.71787413941128026');
        Observer.Expect('1.0001^10000', '2.71814592682522138');
        Observer.Expect('1.0001^10001', '2.71841774141790389');
        Observer.Expect('1.0001^50000', '148.376062923073669');
        Observer.Expect('1.0001^100000', '22015.4560485519172');
        Observer.Expect('1.0001^1000000', 'ERR AL:Overflow | Value was either too large or too small for a Decimal.');
        Observer.Verify();
    end;

    [Test]
    procedure BigExp_2()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('1.00001^100000', H.Cell('1.00001', '100000'));
        Observer.Observe('1.0000001^1000000', H.Cell('1.0000001', '1000000'));
        Observer.Observe('0.9999^10000', H.Cell('0.9999', '10000'));
        Observer.Observe('0.9999^10001', H.Cell('0.9999', '10001'));
        Observer.Observe('0.9999^100000', H.Cell('0.9999', '100000'));
        Observer.Observe('1.1^20', H.Cell('1.1', '20'));
        Observer.Observe('1.1^50', H.Cell('1.1', '50'));
        Observer.Observe('1.1^100', H.Cell('1.1', '100'));
        Observer.Observe('1.1^1000', H.Cell('1.1', '1000'));
        Observer.Observe('1.234567^30', H.Cell('1.234567', '30'));
        Observer.Expect('1.00001^100000', '2.71826823717451196');
        Observer.Expect('1.0000001^1000000', '1.10517091254960439');
        Observer.Expect('0.9999^10000', '0.367861046432929598');
        Observer.Expect('0.9999^10001', '0.367824260328286305');
        Observer.Expect('0.9999^100000', '0.000045377233958961');
        Observer.Expect('1.1^20', '6.72749994932560009');
        Observer.Expect('1.1^50', '117.390852879695317');
        Observer.Expect('1.1^100', '13780.6123398222703');
        Observer.Expect('1.1^1000', 'ERR AL:Overflow | Value was either too large or too small for a Decimal.');
        Observer.Expect('1.234567^30', '556.467650897396739');
        Observer.Verify();
    end;

    [Test]
    procedure BigExp_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('1.234567^300', H.Cell('1.234567', '300'));
        Observer.Observe('7^16', H.Cell('7', '16'));
        Observer.Observe('7^17', H.Cell('7', '17'));
        Observer.Observe('7^18', H.Cell('7', '18'));
        Observer.Observe('3^35', H.Cell('3', '35'));
        Observer.Observe('1.5^100', H.Cell('1.5', '100'));
        Observer.Observe('1.5^200', H.Cell('1.5', '200'));
        Observer.Observe('1.5^1000', H.Cell('1.5', '1000'));
        Observer.Observe('1.0001^-100', H.Cell('1.0001', '-100'));
        Observer.Observe('1.0001^-10000', H.Cell('1.0001', '-10000'));
        Observer.Expect('1.234567^300', 'ERR OutsidePermittedRange | The value of Decimal parameter  is outside of the permitted range. The current value is: 2,847,077,084,937,137,320,000,000,000. The permitted range is: from -999,999,999,999,999.99 to 999,999,999,999,999.99.');
        Observer.Expect('7^16', '33232930569601');
        Observer.Expect('7^17', '232630513987207');
        Observer.Expect('7^18', 'ERR OutsidePermittedRange | The value of Decimal parameter  is outside of the permitted range. The current value is: 1,628,413,597,910,449. The permitted range is: from -999,999,999,999,999.99 to 999,999,999,999,999.99.');
        Observer.Expect('3^35', 'ERR OutsidePermittedRange | The value of Decimal parameter  is outside of the permitted range. The current value is: 50,031,545,098,999,707. The permitted range is: from -999,999,999,999,999.99 to 999,999,999,999,999.99.');
        Observer.Expect('1.5^100', 'ERR OutsidePermittedRange | The value of Decimal parameter  is outside of the permitted range. The current value is: 406,561,177,535,215,238. The permitted range is: from -999,999,999,999,999.99 to 999,999,999,999,999.99.');
        Observer.Expect('1.5^200', 'ERR AL:Overflow | Value was either too large or too small for a Decimal.');
        Observer.Expect('1.5^1000', 'ERR AL:Overflow | Value was either too large or too small for a Decimal.');
        Observer.Expect('1.0001^-100', '0.990050328741211');
        Observer.Expect('1.0001^-10000', '0.367897834377164');
        Observer.Verify();
    end;

    [Test]
    procedure BigExp_4()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('1.0001^-10001', H.Cell('1.0001', '-10001'));
        Observer.Observe('1.0001^100.5', H.Cell('1.0001', '100.5'));
        Observer.Observe('1.0001^10000.5', H.Cell('1.0001', '10000.5'));
        Observer.Observe('1.0000000001^10000', H.Cell('1.0000000001', '10000'));
        Observer.Observe('1.0000000001^10001', H.Cell('1.0000000001', '10001'));
        Observer.Observe('1.0000000001^1000000', H.Cell('1.0000000001', '1000000'));
        Observer.Observe('1.0000000001^100000000', H.Cell('1.0000000001', '100000000'));
        Observer.Observe('2^-10001', H.Cell('2', '-10001'));
        Observer.Observe('0.5^10001', H.Cell('0.5', '10001'));
        Observer.Observe('0.5^1000000', H.Cell('0.5', '1000000'));
        Observer.Expect('1.0001^-10001', '0.367861048272337');
        Observer.Expect('1.0001^100.5', '1.01010016331348');
        Observer.Expect('1.0001^10000.5', '2.71828183072375');
        Observer.Expect('1.0000000001^10000', '1.00000100000049822');
        Observer.Expect('1.0000000001^10001', '1.00000100010049832');
        Observer.Expect('1.0000000001^1000000', '1.0001000049999891');
        Observer.Expect('1.0000000001^100000000', '1.01005016706623435');
        Observer.Expect('2^-10001', '0');
        Observer.Expect('0.5^10001', '0');
        Observer.Expect('0.5^1000000', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Thr_1()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('1.0000000001^1000000001', H.Cell('1.0000000001', '1000000001'));
        Observer.Observe('1.0000000001^1073741823', H.Cell('1.0000000001', '1073741823'));
        Observer.Observe('1.0000000001^1073741824', H.Cell('1.0000000001', '1073741824'));
        Observer.Observe('1.0000000001^1073741825', H.Cell('1.0000000001', '1073741825'));
        Observer.Observe('1.0000000001^1500000000', H.Cell('1.0000000001', '1500000000'));
        Observer.Observe('1.0000000001^2000000000', H.Cell('1.0000000001', '2000000000'));
        Observer.Observe('1.0000000001^2147483646', H.Cell('1.0000000001', '2147483646'));
        Observer.Observe('1.0000000001^999999999', H.Cell('1.0000000001', '999999999'));
        Observer.Observe('1.00000000001^1000000000', H.Cell('1.00000000001', '1000000000'));
        Observer.Observe('1.00000000001^1073741824', H.Cell('1.00000000001', '1073741824'));
        Observer.Expect('1.0000000001^1000000001', '1.10517091798993869');
        Observer.Expect('1.0000000001^1073741823', '1.11335077248817312');
        Observer.Expect('1.0000000001^1073741824', '1.11335077259950818');
        Observer.Expect('1.0000000001^1073741825', '1.11335077271084326');
        Observer.Expect('1.0000000001^1500000000', '1.161834242418853');
        Observer.Expect('1.0000000001^2000000000', '1.22140275772644327');
        Observer.Expect('1.0000000001^2147483646', '1.2395499426000118');
        Observer.Expect('1.0000000001^999999999', '1.10517091776890453');
        Observer.Expect('1.00000000001^1000000000', '1.01005016707959985');
        Observer.Expect('1.00000000001^1073741824', '1.01079527118869804');
        Observer.Verify();
    end;

    [Test]
    procedure Thr_2()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('1.00000000001^1073741825', H.Cell('1.00000000001', '1073741825'));
        Observer.Observe('0.9999999999^1073741824', H.Cell('0.9999999999', '1073741824'));
        Observer.Observe('0.9999999999^1073741825', H.Cell('0.9999999999', '1073741825'));
        Observer.Observe('1.0000000001^-1073741825', H.Cell('1.0000000001', '-1073741825'));
        Observer.Observe('1.0000000001^-1000', H.Cell('1.0000000001', '-1000'));
        Observer.Observe('1.0000000001^-1', H.Cell('1.0000000001', '-1'));
        Observer.Observe('1.0000000001^-2', H.Cell('1.0000000001', '-2'));
        Observer.Observe('1.0001^-3', H.Cell('1.0001', '-3'));
        Observer.Observe('1.0001^-10', H.Cell('1.0001', '-10'));
        Observer.Observe('1.0001^-100', H.Cell('1.0001', '-100'));
        Observer.Expect('1.00000000001^1073741825', '1.01079527119880599');
        Observer.Expect('0.9999999999^1073741824', '0.898189523384736477');
        Observer.Expect('0.9999999999^1073741825', '0.898189523294917525');
        Observer.Expect('1.0000000001^-1073741825', '0.898189515327404');
        Observer.Expect('1.0000000001^-1000', '0.999999899999997');
        Observer.Expect('1.0000000001^-1', '0.9999999999');
        Observer.Expect('1.0000000001^-2', '0.9999999998');
        Observer.Expect('1.0001^-3', '0.999700059990002');
        Observer.Expect('1.0001^-10', '0.999000549780072');
        Observer.Expect('1.0001^-100', '0.990050328741211');
        Observer.Verify();
    end;

    [Test]
    procedure Thr_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('1.0001^-1000', H.Cell('1.0001', '-1000'));
        Observer.Observe('2.5^-2', H.Cell('2.5', '-2'));
        Observer.Observe('2.5^-5', H.Cell('2.5', '-5'));
        Observer.Expect('1.0001^-1000', '0.904841941932779');
        Observer.Expect('2.5^-2', '0.16');
        Observer.Expect('2.5^-5', '0.01024');
        Observer.Verify();
    end;

    [Test]
    procedure Huge_1()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('1.000000000000000001^1000000000000', H.Cell('1.000000000000000001', '1000000000000'));
        Observer.Observe('1.0000000001^1000000000', H.Cell('1.0000000001', '1000000000'));
        Observer.Observe('1.0000000001^10000000000', H.Cell('1.0000000001', '10000000000'));
        Observer.Observe('1.00000001^1000000000', H.Cell('1.00000001', '1000000000'));
        Observer.Observe('-1^1000000001', H.Cell('-1', '1000000001'));
        Observer.Observe('1.0001^2147483647', H.Cell('1.0001', '2147483647'));
        Observer.Observe('1.0001^2147483648', H.Cell('1.0001', '2147483648'));
        Observer.Observe('1.0000000001^2147483647', H.Cell('1.0000000001', '2147483647'));
        Observer.Observe('1.0000000001^2147483648', H.Cell('1.0000000001', '2147483648'));
        Observer.Observe('1.0000000001^4294967296', H.Cell('1.0000000001', '4294967296'));
        Observer.Expect('1.000000000000000001^1000000000000', '1');
        Observer.Expect('1.0000000001^1000000000', '1.10517091787942163');
        Observer.Expect('1.0000000001^10000000000', '2.71828205323479');
        Observer.Expect('1.00000001^1000000000', '22026.4646932762731');
        Observer.Expect('-1^1000000001', '-1');
        Observer.Expect('1.0001^2147483647', 'ERR AL:Overflow | Value was either too large or too small for a Decimal.');
        Observer.Expect('1.0001^2147483648', 'ERR AL:Overflow | Value was either too large or too small for a Decimal.');
        Observer.Expect('1.0000000001^2147483647', '1.23954996520806');
        Observer.Expect('1.0000000001^2147483648', '1.23954996533201');
        Observer.Expect('1.0000000001^4294967296', '1.53648411655459');
        Observer.Verify();
    end;

    [Test]
    procedure Huge_2()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('1.0000000001^-1000000000', H.Cell('1.0000000001', '-1000000000'));
        Observer.Observe('1.0000000001^-100000', H.Cell('1.0000000001', '-100000'));
        Observer.Expect('1.0000000001^-1000000000', '0.904837410553825');
        Observer.Expect('1.0000000001^-100000', '0.999990000049173');
        Observer.Verify();
    end;
}


// Limit of the Decimal range
codeunit 75017 "LT PW LimitoftheDecimalrange"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        H: Codeunit "LT PW Helper";

    [Test]
    procedure Lim_1()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('5^27', H.Cell('5', '27'));
        Observer.Observe('-5^27', H.Cell('-5', '27'));
        Observer.Observe('4^48', H.Cell('4', '48'));
        Observer.Observe('16^24', H.Cell('16', '24'));
        Observer.Observe('256^12', H.Cell('256', '12'));
        Observer.Observe('65536^6', H.Cell('65536', '6'));
        Observer.Observe('4294967296^3', H.Cell('4294967296', '3'));
        Observer.Observe('281474976710656^2', H.Cell('281474976710656', '2'));
        Observer.Observe('-4294967296^3', H.Cell('-4294967296', '3'));
        Observer.Expect('5^27', 'ERR OutsidePermittedRange | The value of Decimal parameter  is outside of the permitted range. The current value is: 7,450,580,596,923,828,130. The permitted range is: from -999,999,999,999,999.99 to 999,999,999,999,999.99.');
        Observer.Expect('-5^27', 'ERR OutsidePermittedRange | The value of Decimal parameter  is outside of the permitted range. The current value is: -7,450,580,596,923,828,130. The permitted range is: from -999,999,999,999,999.99 to 999,999,999,999,999.99.');
        Observer.Expect('4^48', 'ERR OutsidePermittedRange | The value of Decimal parameter  is outside of the permitted range. The current value is: 79,228,162,514,264,337,500,000,000,000. The permitted range is: from -999,999,999,999,999.99 to 999,999,999,999,999.99.');
        Observer.Expect('16^24', 'ERR OutsidePermittedRange | The value of Decimal parameter  is outside of the permitted range. The current value is: 79,228,162,514,264,337,500,000,000,000. The permitted range is: from -999,999,999,999,999.99 to 999,999,999,999,999.99.');
        Observer.Expect('256^12', 'ERR OutsidePermittedRange | The value of Decimal parameter  is outside of the permitted range. The current value is: 79,228,162,514,264,337,500,000,000,000. The permitted range is: from -999,999,999,999,999.99 to 999,999,999,999,999.99.');
        Observer.Expect('65536^6', 'ERR OutsidePermittedRange | The value of Decimal parameter  is outside of the permitted range. The current value is: 79,228,162,514,264,337,500,000,000,000. The permitted range is: from -999,999,999,999,999.99 to 999,999,999,999,999.99.');
        Observer.Expect('4294967296^3', 'ERR OutsidePermittedRange | The value of Decimal parameter  is outside of the permitted range. The current value is: 79,228,162,514,264,337,500,000,000,000. The permitted range is: from -999,999,999,999,999.99 to 999,999,999,999,999.99.');
        Observer.Expect('281474976710656^2', 'ERR AL:Overflow | Value was either too large or too small for a Decimal.');
        Observer.Expect('-4294967296^3', 'ERR OutsidePermittedRange | The value of Decimal parameter  is outside of the permitted range. The current value is: -79,228,162,514,264,337,500,000,000,000. The permitted range is: from -999,999,999,999,999.99 to 999,999,999,999,999.99.');
        Observer.Verify();
    end;

    [Test]
    procedure Lim_2()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('8^32', H.Cell('8', '32'));
        Observer.Observe('2^95', H.Cell('2', '95'));
        Observer.Observe('281474976710656.1^2', H.Cell('281474976710656.1', '2'));
        Observer.Observe('281474976710656.2^2', H.Cell('281474976710656.2', '2'));
        Observer.Observe('281474976710656.5^2', H.Cell('281474976710656.5', '2'));
        Observer.Observe('281474976710655.9^2', H.Cell('281474976710655.9', '2'));
        Observer.Observe('-281474976710656.1^2', H.Cell('-281474976710656.1', '2'));
        Observer.Observe('-281474976710656^3', H.Cell('-281474976710656', '3'));
        Observer.Observe('3^60', H.Cell('3', '60'));
        Observer.Observe('3^61', H.Cell('3', '61'));
        Observer.Expect('8^32', 'ERR AL:Overflow | Value was either too large or too small for a Decimal.');
        Observer.Expect('2^95', 'ERR OutsidePermittedRange | The value of Decimal parameter  is outside of the permitted range. The current value is: 39,614,081,257,132,168,800,000,000,000. The permitted range is: from -999,999,999,999,999.99 to 999,999,999,999,999.99.');
        Observer.Expect('281474976710656.1^2', 'ERR AL:Overflow | Value was either too large or too small for a Decimal.');
        Observer.Expect('281474976710656.2^2', 'ERR AL:Overflow | Value was either too large or too small for a Decimal.');
        Observer.Expect('281474976710656.5^2', 'ERR AL:Overflow | Value was either too large or too small for a Decimal.');
        Observer.Expect('281474976710655.9^2', 'ERR OutsidePermittedRange | The value of Decimal parameter  is outside of the permitted range. The current value is: 79,228,162,514,264,281,300,000,000,000. The permitted range is: from -999,999,999,999,999.99 to 999,999,999,999,999.99.');
        Observer.Expect('-281474976710656.1^2', 'ERR AL:Overflow | Value was either too large or too small for a Decimal.');
        Observer.Expect('-281474976710656^3', 'ERR AL:Overflow | Value was either too large or too small for a Decimal.');
        Observer.Expect('3^60', 'ERR OutsidePermittedRange | The value of Decimal parameter  is outside of the permitted range. The current value is: 42,391,158,275,216,203,500,000,000,000. The permitted range is: from -999,999,999,999,999.99 to 999,999,999,999,999.99.');
        Observer.Expect('3^61', 'ERR AL:Overflow | Value was either too large or too small for a Decimal.');
        Observer.Verify();
    end;

    [Test]
    procedure Lim_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('2^-2147483646', H.Cell('2', '-2147483646'));
        Observer.Observe('2^2147483646', H.Cell('2', '2147483646'));
        Observer.Observe('1^2147483646', H.Cell('1', '2147483646'));
        Observer.Observe('1^2147483647', H.Cell('1', '2147483647'));
        Observer.Observe('-1^2147483646', H.Cell('-1', '2147483646'));
        Observer.Observe('-1^2147483645', H.Cell('-1', '2147483645'));
        Observer.Observe('0.5^60', H.Cell('0.5', '60'));
        Observer.Observe('0.5^59', H.Cell('0.5', '59'));
        Observer.Observe('0.5^61', H.Cell('0.5', '61'));
        Observer.Expect('2^-2147483646', '0');
        Observer.Expect('2^2147483646', 'ERR AL:Overflow | Value was either too large or too small for a Decimal.');
        Observer.Expect('1^2147483646', '1');
        Observer.Expect('1^2147483647', '1');
        Observer.Expect('-1^2147483646', '1');
        Observer.Expect('-1^2147483645', '-1');
        Observer.Expect('0.5^60', '0.000000000000000001');
        Observer.Expect('0.5^59', '0.000000000000000002');
        Observer.Expect('0.5^61', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Overflow_1()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('10^27', H.Cell('10', '27'));
        Observer.Observe('10^28', H.Cell('10', '28'));
        Observer.Observe('10^29', H.Cell('10', '29'));
        Observer.Observe('10^100', H.Cell('10', '100'));
        Observer.Observe('10^308', H.Cell('10', '308'));
        Observer.Observe('10^309', H.Cell('10', '309'));
        Observer.Observe('10^400', H.Cell('10', '400'));
        Observer.Observe('2^95', H.Cell('2', '95'));
        Observer.Observe('2^96', H.Cell('2', '96'));
        Observer.Observe('2^97', H.Cell('2', '97'));
        Observer.Expect('10^27', 'ERR OutsidePermittedRange | The value of Decimal parameter  is outside of the permitted range. The current value is: 1,000,000,000,000,000,000,000,000,000. The permitted range is: from -999,999,999,999,999.99 to 999,999,999,999,999.99.');
        Observer.Expect('10^28', 'ERR OutsidePermittedRange | The value of Decimal parameter  is outside of the permitted range. The current value is: 10,000,000,000,000,000,000,000,000,000. The permitted range is: from -999,999,999,999,999.99 to 999,999,999,999,999.99.');
        Observer.Expect('10^29', 'ERR AL:Overflow | Value was either too large or too small for a Decimal.');
        Observer.Expect('10^100', 'ERR AL:Overflow | Value was either too large or too small for a Decimal.');
        Observer.Expect('10^308', 'ERR AL:Overflow | Value was either too large or too small for a Decimal.');
        Observer.Expect('10^309', 'ERR AL:Overflow | Value was either too large or too small for a Decimal.');
        Observer.Expect('10^400', 'ERR AL:Overflow | Value was either too large or too small for a Decimal.');
        Observer.Expect('2^95', 'ERR OutsidePermittedRange | The value of Decimal parameter  is outside of the permitted range. The current value is: 39,614,081,257,132,168,800,000,000,000. The permitted range is: from -999,999,999,999,999.99 to 999,999,999,999,999.99.');
        Observer.Expect('2^96', 'ERR OutsidePermittedRange | The value of Decimal parameter  is outside of the permitted range. The current value is: 79,228,162,514,264,337,500,000,000,000. The permitted range is: from -999,999,999,999,999.99 to 999,999,999,999,999.99.');
        Observer.Expect('2^97', 'ERR AL:Overflow | Value was either too large or too small for a Decimal.');
        Observer.Verify();
    end;

    [Test]
    procedure Overflow_2()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('2^200', H.Cell('2', '200'));
        Observer.Observe('2^10000', H.Cell('2', '10000'));
        Observer.Observe('2^10001', H.Cell('2', '10001'));
        Observer.Observe('3^40', H.Cell('3', '40'));
        Observer.Observe('7^20', H.Cell('7', '20'));
        Observer.Observe('1.1^100', H.Cell('1.1', '100'));
        Observer.Observe('1.1^-100', H.Cell('1.1', '-100'));
        Observer.Observe('10^28.5', H.Cell('10', '28.5'));
        Observer.Observe('10^29.5', H.Cell('10', '29.5'));
        Observer.Observe('10^0.5', H.Cell('10', '0.5'));
        Observer.Expect('2^200', 'ERR AL:Overflow | Value was either too large or too small for a Decimal.');
        Observer.Expect('2^10000', 'ERR AL:Overflow | Value was either too large or too small for a Decimal.');
        Observer.Expect('2^10001', 'ERR AL:Overflow | Value was either too large or too small for a Decimal.');
        Observer.Expect('3^40', 'ERR OutsidePermittedRange | The value of Decimal parameter  is outside of the permitted range. The current value is: 12,157,665,459,056,928,800. The permitted range is: from -999,999,999,999,999.99 to 999,999,999,999,999.99.');
        Observer.Expect('7^20', 'ERR OutsidePermittedRange | The value of Decimal parameter  is outside of the permitted range. The current value is: 79,792,266,297,612,001. The permitted range is: from -999,999,999,999,999.99 to 999,999,999,999,999.99.');
        Observer.Expect('1.1^100', '13780.6123398222703');
        Observer.Expect('1.1^-100', '0.000072565715901481');
        Observer.Expect('10^28.5', 'ERR OutsidePermittedRange | The value of Decimal parameter  is outside of the permitted range. The current value is: 31,622,776,601,683,800,000,000,000,000. The permitted range is: from -999,999,999,999,999.99 to 999,999,999,999,999.99.');
        Observer.Expect('10^29.5', 'ERR AL:Overflow | Value was either too large or too small for a Decimal.');
        Observer.Expect('10^0.5', '3.16227766016838');
        Observer.Verify();
    end;

    [Test]
    procedure Overflow_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('79228162514264337593543950335^1', H.Cell('79228162514264337593543950335', '1'));
        Observer.Observe('79228162514264337593543950335^0.5', H.Cell('79228162514264337593543950335', '0.5'));
        Observer.Observe('79228162514264337593543950335^2', H.Cell('79228162514264337593543950335', '2'));
        Observer.Observe('100000000000000^2', H.Cell('100000000000000', '2'));
        Observer.Expect('79228162514264337593543950335^1', 'ERR Evaluate | The value "79228162514264337593543950335" can''t be evaluated into type Decimal.');
        Observer.Expect('79228162514264337593543950335^0.5', 'ERR Evaluate | The value "79228162514264337593543950335" can''t be evaluated into type Decimal.');
        Observer.Expect('79228162514264337593543950335^2', 'ERR Evaluate | The value "79228162514264337593543950335" can''t be evaluated into type Decimal.');
        Observer.Expect('100000000000000^2', 'ERR OutsidePermittedRange | The value of Decimal parameter  is outside of the permitted range. The current value is: 10,000,000,000,000,000,000,000,000,000. The permitted range is: from -999,999,999,999,999.99 to 999,999,999,999,999.99.');
        Observer.Verify();
    end;
}


// Negative, fractional, zero and underflow
codeunit 75018 "LT PW Negative"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        H: Codeunit "LT PW Helper";

    [Test]
    procedure NegFrac_1()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('4^-0.5', H.Cell('4', '-0.5'));
        Observer.Observe('2^-0.5', H.Cell('2', '-0.5'));
        Observer.Observe('10^-0.5', H.Cell('10', '-0.5'));
        Observer.Observe('0.5^-0.5', H.Cell('0.5', '-0.5'));
        Observer.Observe('100^-1.5', H.Cell('100', '-1.5'));
        Observer.Observe('3^-1', H.Cell('3', '-1'));
        Observer.Observe('7^-1', H.Cell('7', '-1'));
        Observer.Observe('5^-3', H.Cell('5', '-3'));
        Observer.Observe('2^-0.3333333333', H.Cell('2', '-0.3333333333'));
        Observer.Observe('10^-10', H.Cell('10', '-10'));
        Observer.Expect('4^-0.5', '0.5');
        Observer.Expect('2^-0.5', '0.707106781186548');
        Observer.Expect('10^-0.5', '0.316227766016838');
        Observer.Expect('0.5^-0.5', '1.4142135623731');
        Observer.Expect('100^-1.5', '0.001');
        Observer.Expect('3^-1', '0.333333333333333');
        Observer.Expect('7^-1', '0.142857142857143');
        Observer.Expect('5^-3', '0.008');
        Observer.Expect('2^-0.3333333333', '0.793700526002438');
        Observer.Expect('10^-10', '0.0000000001');
        Observer.Verify();
    end;

    [Test]
    procedure NegFrac_2()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('0.1^-0.5', H.Cell('0.1', '-0.5'));
        Observer.Observe('1000000^-0.5', H.Cell('1000000', '-0.5'));
        Observer.Expect('0.1^-0.5', '3.16227766016838');
        Observer.Expect('1000000^-0.5', '0.001');
        Observer.Verify();
    end;

    [Test]
    procedure Underflow_1()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('10^-28', H.Cell('10', '-28'));
        Observer.Observe('10^-29', H.Cell('10', '-29'));
        Observer.Observe('10^-30', H.Cell('10', '-30'));
        Observer.Observe('10^-31', H.Cell('10', '-31'));
        Observer.Observe('10^-100', H.Cell('10', '-100'));
        Observer.Observe('10^-320', H.Cell('10', '-320'));
        Observer.Observe('10^-400', H.Cell('10', '-400'));
        Observer.Observe('10^-1000', H.Cell('10', '-1000'));
        Observer.Observe('2^-100', H.Cell('2', '-100'));
        Observer.Observe('2^-94', H.Cell('2', '-94'));
        Observer.Expect('10^-28', '0');
        Observer.Expect('10^-29', '0');
        Observer.Expect('10^-30', '0');
        Observer.Expect('10^-31', '0');
        Observer.Expect('10^-100', '0');
        Observer.Expect('10^-320', '0');
        Observer.Expect('10^-400', '0');
        Observer.Expect('10^-1000', '0');
        Observer.Expect('2^-100', '0');
        Observer.Expect('2^-94', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Underflow_2()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('2^-95', H.Cell('2', '-95'));
        Observer.Observe('2^-96', H.Cell('2', '-96'));
        Observer.Observe('2^-1000', H.Cell('2', '-1000'));
        Observer.Observe('0.1^50', H.Cell('0.1', '50'));
        Observer.Observe('0.1^28', H.Cell('0.1', '28'));
        Observer.Observe('0.1^29', H.Cell('0.1', '29'));
        Observer.Observe('0.5^100', H.Cell('0.5', '100'));
        Observer.Observe('0.5^1000', H.Cell('0.5', '1000'));
        Observer.Observe('0.0001^10', H.Cell('0.0001', '10'));
        Observer.Observe('0.0000001^5', H.Cell('0.0000001', '5'));
        Observer.Expect('2^-95', '0');
        Observer.Expect('2^-96', '0');
        Observer.Expect('2^-1000', '0');
        Observer.Expect('0.1^50', '0');
        Observer.Expect('0.1^28', '0');
        Observer.Expect('0.1^29', '0');
        Observer.Expect('0.5^100', '0');
        Observer.Expect('0.5^1000', '0');
        Observer.Expect('0.0001^10', '0');
        Observer.Expect('0.0000001^5', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Underflow_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('1E-14^2', H.Cell('1E-14', '2'));
        Observer.Expect('1E-14^2', '0');
        Observer.Verify();
    end;

    [Test]
    procedure NegBase_1()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('-8^3', H.Cell('-8', '3'));
        Observer.Observe('-8^-3', H.Cell('-8', '-3'));
        Observer.Observe('-8^0.5', H.Cell('-8', '0.5'));
        Observer.Observe('-8^2.0', H.Cell('-8', '2.0'));
        Observer.Observe('-8^1.5', H.Cell('-8', '1.5'));
        Observer.Observe('-2^0.5', H.Cell('-2', '0.5'));
        Observer.Observe('-2^-0.5', H.Cell('-2', '-0.5'));
        Observer.Observe('-2^10', H.Cell('-2', '10'));
        Observer.Observe('-2^-10', H.Cell('-2', '-10'));
        Observer.Observe('-1^0.5', H.Cell('-1', '0.5'));
        Observer.Expect('-8^3', '-512');
        Observer.Expect('-8^-3', '-0.001953125');
        Observer.Expect('-8^0.5', 'ERR AL:Overflow | Value was either too large or too small for a Decimal.');
        Observer.Expect('-8^2.0', '64');
        Observer.Expect('-8^1.5', 'ERR AL:Overflow | Value was either too large or too small for a Decimal.');
        Observer.Expect('-2^0.5', 'ERR AL:Overflow | Value was either too large or too small for a Decimal.');
        Observer.Expect('-2^-0.5', 'ERR AL:Overflow | Value was either too large or too small for a Decimal.');
        Observer.Expect('-2^10', '1024');
        Observer.Expect('-2^-10', '0.0009765625');
        Observer.Expect('-1^0.5', 'ERR AL:Overflow | Value was either too large or too small for a Decimal.');
        Observer.Verify();
    end;

    [Test]
    procedure NegBase_2()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('-0.5^2', H.Cell('-0.5', '2'));
        Observer.Observe('-8^0.333333333333333333', H.Cell('-8', '0.333333333333333333'));
        Observer.Observe('-8^-0.333333333333333333', H.Cell('-8', '-0.333333333333333333'));
        Observer.Observe('-1^10001', H.Cell('-1', '10001'));
        Observer.Observe('-1^10000', H.Cell('-1', '10000'));
        Observer.Observe('-2^10001', H.Cell('-2', '10001'));
        Observer.Observe('-2^-10001', H.Cell('-2', '-10001'));
        Observer.Observe('-1^1000000', H.Cell('-1', '1000000'));
        Observer.Observe('-8^1E-18', H.Cell('-8', '1E-18'));
        Observer.Expect('-0.5^2', '0.25');
        Observer.Expect('-8^0.333333333333333333', 'ERR AL:Overflow | Value was either too large or too small for a Decimal.');
        Observer.Expect('-8^-0.333333333333333333', 'ERR AL:Overflow | Value was either too large or too small for a Decimal.');
        Observer.Expect('-1^10001', '-1');
        Observer.Expect('-1^10000', '1');
        Observer.Expect('-2^10001', 'ERR AL:Overflow | Value was either too large or too small for a Decimal.');
        Observer.Expect('-2^-10001', '0');
        Observer.Expect('-1^1000000', '1');
        Observer.Expect('-8^1E-18', 'ERR AL:Overflow | Value was either too large or too small for a Decimal.');
        Observer.Verify();
    end;

    [Test]
    procedure Zero_1()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('0^0', H.Cell('0', '0'));
        Observer.Observe('0^0.5', H.Cell('0', '0.5'));
        Observer.Observe('0^-0.5', H.Cell('0', '-0.5'));
        Observer.Observe('0^-1', H.Cell('0', '-1'));
        Observer.Observe('0^1.5', H.Cell('0', '1.5'));
        Observer.Observe('0^100.5', H.Cell('0', '100.5'));
        Observer.Observe('0^-100', H.Cell('0', '-100'));
        Observer.Observe('0^1E-18', H.Cell('0', '1E-18'));
        Observer.Observe('0^10001', H.Cell('0', '10001'));
        Observer.Observe('0^-10001', H.Cell('0', '-10001'));
        Observer.Expect('0^0', '1');
        Observer.Expect('0^0.5', '0');
        Observer.Expect('0^-0.5', 'ERR AL:Overflow | Value was either too large or too small for a Decimal.');
        Observer.Expect('0^-1', 'ERR AL:Overflow | Value was either too large or too small for a Decimal.');
        Observer.Expect('0^1.5', '0');
        Observer.Expect('0^100.5', '0');
        Observer.Expect('0^-100', 'ERR AL:Overflow | Value was either too large or too small for a Decimal.');
        Observer.Expect('0^1E-18', '0');
        Observer.Expect('0^10001', '0');
        Observer.Expect('0^-10001', 'ERR AL:Overflow | Value was either too large or too small for a Decimal.');
        Observer.Verify();
    end;
}


// The reporter's chain and Evaluate with a decimal comma in an en-US session
codeunit 75019 "LT PW Chain"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure Chain()
    var
        Observer: Codeunit "Probe Observer";
        a: Decimal;
        b: Decimal;
        c: Decimal;
        d: Decimal;
        e: Decimal;
        f: Decimal;
        g: Decimal;
        h: Decimal;
        x: Decimal;
    begin
        a := 27 - ((37 + 14) * -16);
        b := Power(a, 3);
        c := -199692369 / b;
        d := c * 6;
        e := Power(6, d);
        f := Power(e, -0.5);
        g := Power(10, f);
        h := 123 - (g + 45);
        Observer.Observe('a', Format(a, 0, 9));
        Observer.Observe('b', Format(b, 0, 9));
        Observer.Observe('c', Format(c, 0, 9));
        Observer.Observe('d', Format(d, 0, 9));
        Observer.Observe('e', Format(e, 0, 9));
        Observer.Observe('f', Format(f, 0, 9));
        Observer.Observe('g', Format(g, 0, 9));
        Observer.Observe('h', Format(h, 0, 9));
        Evaluate(x, '-0,5');
        Observer.Observe('evaluate comma', Format(x, 0, 9));
        Evaluate(x, '-0.5');
        Observer.Observe('evaluate dot', Format(x, 0, 9));

        Observer.Expect('a', '843');
        Observer.Expect('b', '599077107');
        Observer.Expect('c', '-0.333333333333333333');
        Observer.Expect('d', '-2');
        Observer.Expect('e', '0.0277777777777778');
        Observer.Expect('f', '6');
        Observer.Expect('g', '1000000');
        Observer.Expect('h', '-999922');
        Observer.Expect('evaluate comma', '-5');
        Observer.Expect('evaluate dot', '-0.5');
        Observer.Verify();
    end;
}
