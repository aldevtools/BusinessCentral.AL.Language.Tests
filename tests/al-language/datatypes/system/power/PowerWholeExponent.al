// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/system/system-power-method
// Scope: in-scope
// Fixtures used: Probe Observer (69160); own helper codeunit 75014, test codeunits 75015 to 75019
// Probe (AL Runner issue 10444): Power(Number, Exponent) over 270 cells of Decimal bases and exponents, each run in a TryFunction (Power,
//   then Format(R, 0, 9)) and recorded as the formatted value or as "ERR <GetLastErrorCode> | <GetLastErrorText>". What the cells show:
//   - a positive WHOLE exponent from 1 to 2147483646 is computed by square and multiply, lowest bit of the exponent first, and every
//     product BC keeps has at most 18 significant digits, half away from zero: 1.0001^100 is 1.01004966209287656 (the exact value
//     ends in 657), 5^27 and the like round the same way. There is no limit of 18 decimals: 0.5^60 and 0.5^61 are shown as 1E-18 and
//     0, but the values are 8.67361738E-19 and 4.33680869E-19 (codeunit 75019, ResultsBelowOneDigit), and the last digit of 0.595^9
//     follows from products of 18 digits, not of 18 decimals (codeunit 75016, Small_1 and Small_2);
//   - a product is first a .NET Decimal (28 decimals at most, rounded) and only then kept to 18 digits: 1.00000047437854083^2 is
//     1.0000009487573067, the exact square 1.0000009487573066949999999999770889 rounded once would end in 669 (TwoRoundings). So
//     0.5^101 and -0.5^101 are 0 (PositiveUnderflow, NegativeUnderflow), and below 1 the cut at 28 decimals decides the last digits (ProductsPast28Decimals);
//   - there is no limit at 10000: 1.0001^10001 and 1.0000000001^2147483646 are 18-digit products too;
//   - from 2147483647 on, and for every negative or fractional exponent, BC answers a double of 15 significant digits
//     (1.0000000001^2147483647 is 1.23954996520806, 6^-2 is 0.0277777777777778);
//   - the limit of the Decimal range: a squaring whose exact product passes the largest .NET Decimal raises AL:Overflow
//     (281474976710656^2, 8^32); a last product just below it is kept to 18 digits like any other, so
//     2^32 * 18446744073709551600 is 79228162514264337500000000000 (2^96, 4^48, 16^24, 256^12, 65536^6, 4294967296^3, and
//     negative for -4294967296^3); one whose exact value passes it raises AL:Overflow (2^97, 3^61, 2^200);
//   - the reporter's chain (codeunit 75019): Power(10, Power(Power(6, d), -0.5)) with d = -2 gives 10^6, because Evaluate('-0,5') is -5
//     in an en-US session, not -0.5, so the formula of the report does not overflow in Power.
//   - Integer, BigInteger and Byte arguments, literals and variables give the values of Decimal variables; a base or an exponent of
//     more than 18 digits is kept to 18 first, so 100.00000000000000000001 is a whole exponent, and 2147483646.9999999999 is 2147483647 (codeunit 75019).
//     The source of the base decides how: a literal is rounded, a text read with Evaluate(B, BaseText, 9) is cut (EighteenDigitsBySource).
//   Measured on a local BC 27.5, 28.5 and 29.0 (Linux, W1, en-US session): the first 34 probe tests gave the same readings on the
//   three versions, so they hold on every version with no version guard; the 17 tests of AL Runner issue 11615 and
//   the last two tests, PositiveUnderflow and EighteenDigitsBySource, on a local BC 28.5.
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
codeunit 75015 "LT PW Small Bases"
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
codeunit 75016 "LT PW Steps And Range"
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

    // Results below 1 whose last digit tells 18 decimals after every product from 18 digits.
    [Test]
    procedure Small_1()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('0.595^9', H.Cell('0.595', '9'));
        Observer.Observe('0.562^17', H.Cell('0.562', '17'));
        Observer.Observe('0.533^11', H.Cell('0.533', '11'));
        Observer.Observe('0.232^9', H.Cell('0.232', '9'));
        Observer.Observe('0.5^35', H.Cell('0.5', '35'));
        Observer.Observe('0.344^17', H.Cell('0.344', '17'));
        Observer.Observe('0.723^12', H.Cell('0.723', '12'));
        Observer.Observe('0.6^33', H.Cell('0.6', '33'));
        Observer.Observe('0.82^36', H.Cell('0.82', '36'));
        Observer.Observe('0.901^37', H.Cell('0.901', '37'));
        Observer.Expect('0.595^9', '0.00934657922485249');
        Observer.Expect('0.562^17', '0.00005565668873832');
        Observer.Expect('0.533^11', '0.000986277894330592');
        Observer.Expect('0.232^9', '0.000001947116172645');
        Observer.Expect('0.5^35', '0.00000000002910383');
        Observer.Expect('0.344^17', '0.00000001322797982');
        Observer.Expect('0.723^12', '0.020401381050275994');
        Observer.Expect('0.6^33', '0.00000004775196666');
        Observer.Expect('0.82^36', '0.000789402842379817');
        Observer.Expect('0.901^37', '0.021125999551085149');
        Observer.Verify();
    end;

    // The same with a negative base and with longer bases.
    [Test]
    procedure Small_2()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('0.6987^35', H.Cell('0.6987', '35'));
        Observer.Observe('-0.595^9', H.Cell('-0.595', '9'));
        Observer.Observe('-0.533^11', H.Cell('-0.533', '11'));
        Observer.Observe('-0.88^35', H.Cell('-0.88', '35'));
        Observer.Observe('0.6196^11', H.Cell('0.6196', '11'));
        Observer.Observe('0.4821^6', H.Cell('0.4821', '6'));
        Observer.Observe('0.158409786^17', H.Cell('0.158409786', '17'));
        Observer.Observe('0.189755963^17', H.Cell('0.189755963', '17'));
        Observer.Observe('-0.5^35', H.Cell('-0.5', '35'));
        Observer.Observe('-0.5^61', H.Cell('-0.5', '61'));
        Observer.Expect('0.6987^35', '0.000003549572196273');
        Observer.Expect('-0.595^9', '-0.00934657922485249');
        Observer.Expect('-0.533^11', '-0.000986277894330592');
        Observer.Expect('-0.88^35', '-0.011399702700263858');
        Observer.Expect('0.6196^11', '0.005166845792377195');
        Observer.Expect('0.4821^6', '0.012555175532044582');
        Observer.Expect('0.158409786^17', '0.000000000000024905');
        Observer.Expect('0.189755963^17', '0.000000000000536194');
        Observer.Expect('-0.5^35', '-0.00000000002910383');
        Observer.Expect('-0.5^61', '-0');
        Observer.Verify();
    end;

    // The exact square is 1.0000009487573066949999999999770889: rounded once at 18 digits it ends in 669, rounded at 28 digits first in 670.
    [Test]
    procedure TwoRoundings()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('1.00000047437854083^2', H.Cell('1.00000047437854083', '2'));
        Observer.Observe('1.00000047437854083^3', H.Cell('1.00000047437854083', '3'));
        Observer.Observe('1.00000047437854083^4', H.Cell('1.00000047437854083', '4'));
        Observer.Observe('1.00000047437854083^5', H.Cell('1.00000047437854083', '5'));
        Observer.Observe('1.00000047437854083^6', H.Cell('1.00000047437854083', '6'));
        Observer.Observe('1.00000047437854083^7', H.Cell('1.00000047437854083', '7'));
        Observer.Observe('-1.00000047437854083^2', H.Cell('-1.00000047437854083', '2'));
        Observer.Observe('-1.00000047437854083^3', H.Cell('-1.00000047437854083', '3'));
        Observer.Expect('1.00000047437854083^2', '1.0000009487573067');
        Observer.Expect('1.00000047437854083^3', '1.0000014231362976');
        Observer.Expect('1.00000047437854083^4', '1.00000189751551354');
        Observer.Expect('1.00000047437854083^5', '1.00000237189495451');
        Observer.Expect('1.00000047437854083^6', '1.00000284627462052');
        Observer.Expect('1.00000047437854083^7', '1.00000332065451156');
        Observer.Expect('-1.00000047437854083^2', '1.0000009487573067');
        Observer.Expect('-1.00000047437854083^3', '-1.0000014231362976');
        Observer.Verify();
    end;

    // Whole bases whose digits tell a product kept after every step from a product kept once at the end.
    [Test]
    procedure WholeBases()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('4^33', H.Cell('4', '33'));
        Observer.Observe('4^37', H.Cell('4', '37'));
        Observer.Observe('5^33', H.Cell('5', '33'));
        Observer.Observe('5^34', H.Cell('5', '34'));
        Observer.Observe('6^37', H.Cell('6', '37'));
        Observer.Observe('-7^33', H.Cell('-7', '33'));
        Observer.Expect('4^33', 'ERR OutsidePermittedRange | The value of Decimal parameter  is outside of the permitted range. The current value is: 73,786,976,294,838,206,400. The permitted range is: from -999,999,999,999,999.99 to 999,999,999,999,999.99.');
        Observer.Expect('4^37', 'ERR OutsidePermittedRange | The value of Decimal parameter  is outside of the permitted range. The current value is: 18,889,465,931,478,580,800,000. The permitted range is: from -999,999,999,999,999.99 to 999,999,999,999,999.99.');
        Observer.Expect('5^33', 'ERR OutsidePermittedRange | The value of Decimal parameter  is outside of the permitted range. The current value is: 116,415,321,826,934,815,000,000. The permitted range is: from -999,999,999,999,999.99 to 999,999,999,999,999.99.');
        Observer.Expect('5^34', 'ERR OutsidePermittedRange | The value of Decimal parameter  is outside of the permitted range. The current value is: 582,076,609,134,674,073,000,000. The permitted range is: from -999,999,999,999,999.99 to 999,999,999,999,999.99.');
        Observer.Expect('6^37', 'ERR OutsidePermittedRange | The value of Decimal parameter  is outside of the permitted range. The current value is: 61,886,548,790,943,213,200,000,000,000. The permitted range is: from -999,999,999,999,999.99 to 999,999,999,999,999.99.');
        Observer.Expect('-7^33', 'ERR OutsidePermittedRange | The value of Decimal parameter  is outside of the permitted range. The current value is: -7,730,993,719,707,444,550,000,000,000. The permitted range is: from -999,999,999,999,999.99 to 999,999,999,999,999.99.');
        Observer.Verify();
    end;
}


// Limit of the Decimal range
codeunit 75017 "LT PW Decimal Limit"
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
codeunit 75018 "LT PW Not Whole Exponent"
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

    // Integer, BigInteger and Byte variables give the values of Decimal variables.
    [Test]
    procedure IntegerArguments()
    var
        Observer: Codeunit "Probe Observer";
        I: Integer;
        N: Integer;
        L: BigInteger;
        M: BigInteger;
        Y: Byte;
        Z: Byte;
        D: Decimal;
    begin
        I := 4;
        N := 33;
        Observer.Observe('Integer 4^33', Shown(Power(I, N)));
        I := -7;
        Observer.Observe('Integer -7^33', Shown(Power(I, N)));
        I := 5;
        Observer.Observe('Integer 5^33', Shown(Power(I, N)));
        D := 1.0001;
        N := 100;
        Observer.Observe('Decimal 1.0001^Integer 100', Shown(Power(D, N)));
        L := 5;
        M := 34;
        Observer.Observe('BigInteger 5^34', Shown(Power(L, M)));
        L := -7;
        M := 33;
        Observer.Observe('BigInteger -7^33', Shown(Power(L, M)));
        M := 100;
        Observer.Observe('Decimal 1.0001^BigInteger 100', Shown(Power(D, M)));
        Y := 5;
        Z := 33;
        Observer.Observe('Byte 5^33', Shown(Power(Y, Z)));
        Z := 100;
        Observer.Observe('Decimal 1.0001^Byte 100', Shown(Power(D, Z)));
        Observer.Expect('Integer 4^33', 'ERR OutsidePermittedRange | The value of Decimal parameter  is outside of the permitted range. The current value is: 73,786,976,294,838,206,400. The permitted range is: from -999,999,999,999,999.99 to 999,999,999,999,999.99.');
        Observer.Expect('Integer -7^33', 'ERR OutsidePermittedRange | The value of Decimal parameter  is outside of the permitted range. The current value is: -7,730,993,719,707,444,550,000,000,000. The permitted range is: from -999,999,999,999,999.99 to 999,999,999,999,999.99.');
        Observer.Expect('Integer 5^33', 'ERR OutsidePermittedRange | The value of Decimal parameter  is outside of the permitted range. The current value is: 116,415,321,826,934,815,000,000. The permitted range is: from -999,999,999,999,999.99 to 999,999,999,999,999.99.');
        Observer.Expect('Decimal 1.0001^Integer 100', '1.01004966209287656');
        Observer.Expect('BigInteger 5^34', 'ERR OutsidePermittedRange | The value of Decimal parameter  is outside of the permitted range. The current value is: 582,076,609,134,674,073,000,000. The permitted range is: from -999,999,999,999,999.99 to 999,999,999,999,999.99.');
        Observer.Expect('BigInteger -7^33', 'ERR OutsidePermittedRange | The value of Decimal parameter  is outside of the permitted range. The current value is: -7,730,993,719,707,444,550,000,000,000. The permitted range is: from -999,999,999,999,999.99 to 999,999,999,999,999.99.');
        Observer.Expect('Decimal 1.0001^BigInteger 100', '1.01004966209287656');
        Observer.Expect('Byte 5^33', 'ERR OutsidePermittedRange | The value of Decimal parameter  is outside of the permitted range. The current value is: 116,415,321,826,934,815,000,000. The permitted range is: from -999,999,999,999,999.99 to 999,999,999,999,999.99.');
        Observer.Expect('Decimal 1.0001^Byte 100', '1.01004966209287656');
        Observer.Verify();
    end;

    // A whole number type past the Decimal range.
    [Test]
    procedure IntegerArguments_Overflow()
    var
        Observer: Codeunit "Probe Observer";
        I: Integer;
        L: BigInteger;
        R: Decimal;
    begin
        I := 2;
        asserterror R := Power(I, 97);
        Observer.ObserveError('Integer 2^97');
        Observer.Observe('Integer 2^96', Shown(Power(I, 96)));
        L := 281474976710656L;
        asserterror R := Power(L, 2);
        Observer.ObserveError('BigInteger 281474976710656^2');
        Observer.Expect('Integer 2^97|text', 'Value was either too large or too small for a Decimal.');
        Observer.Expect('Integer 2^97|code', 'AL:Overflow');
        Observer.Expect('Integer 2^96', 'ERR OutsidePermittedRange | The value of Decimal parameter  is outside of the permitted range. The current value is: 79,228,162,514,264,337,500,000,000,000. The permitted range is: from -999,999,999,999,999.99 to 999,999,999,999,999.99.');
        Observer.Expect('BigInteger 281474976710656^2|text', 'Value was either too large or too small for a Decimal.');
        Observer.Expect('BigInteger 281474976710656^2|code', 'AL:Overflow');
        Observer.Verify();
    end;

    // A BigInteger of 19 digits is kept to 18.
    [Test]
    procedure LongBigIntegers()
    var
        Observer: Codeunit "Probe Observer";
        L: BigInteger;
        R: Decimal;
    begin
        L := 1234567890123456789L;
        Observer.Observe('1234567890123456789^1', Shown(Power(L, 1)));
        Observer.Observe('1234567890123456789^0', Shown(Power(L, 0)));
        asserterror R := Power(L, 2);
        Observer.ObserveError('1234567890123456789^2');
        L := 9223372036854775807L;
        Observer.Observe('9223372036854775807^1', Shown(Power(L, 1)));
        Observer.Expect('1234567890123456789^1', 'ERR OutsidePermittedRange | The value of Decimal parameter  is outside of the permitted range. The current value is: 1,234,567,890,123,456,790. The permitted range is: from -999,999,999,999,999.99 to 999,999,999,999,999.99.');
        Observer.Expect('1234567890123456789^0', '1');
        Observer.Expect('1234567890123456789^2|text', 'Value was either too large or too small for a Decimal.');
        Observer.Expect('1234567890123456789^2|code', 'AL:Overflow');
        Observer.Expect('9223372036854775807^1', 'ERR OutsidePermittedRange | The value of Decimal parameter  is outside of the permitted range. The current value is: 9,223,372,036,854,775,810. The permitted range is: from -999,999,999,999,999.99 to 999,999,999,999,999.99.');
        Observer.Verify();
    end;

    // Literals, whole and with a fraction.
    [Test]
    procedure Literals()
    var
        Observer: Codeunit "Probe Observer";
        D: Decimal;
    begin
        Observer.Observe('4^33', Shown(Power(4, 33)));
        Observer.Observe('-7^33', Shown(Power(-7, 33)));
        Observer.Observe('6^37', Shown(Power(6, 37)));
        Observer.Observe('1.0001^100', Shown(Power(1.0001, 100)));
        Observer.Observe('1.0001^100.0', Shown(Power(1.0001, 100.0)));
        Observer.Observe('0.595^9', Shown(Power(0.595, 9)));
        Observer.Observe('1.00000047437854083^2', Shown(Power(1.00000047437854083, 2)));
        D := 100;
        Observer.Observe('1.0001^D', Shown(Power(1.0001, D)));
        Observer.Expect('4^33', 'ERR OutsidePermittedRange | The value of Decimal parameter  is outside of the permitted range. The current value is: 73,786,976,294,838,206,400. The permitted range is: from -999,999,999,999,999.99 to 999,999,999,999,999.99.');
        Observer.Expect('-7^33', 'ERR OutsidePermittedRange | The value of Decimal parameter  is outside of the permitted range. The current value is: -7,730,993,719,707,444,550,000,000,000. The permitted range is: from -999,999,999,999,999.99 to 999,999,999,999,999.99.');
        Observer.Expect('6^37', 'ERR OutsidePermittedRange | The value of Decimal parameter  is outside of the permitted range. The current value is: 61,886,548,790,943,213,200,000,000,000. The permitted range is: from -999,999,999,999,999.99 to 999,999,999,999,999.99.');
        Observer.Expect('1.0001^100', '1.01004966209287656');
        Observer.Expect('1.0001^100.0', '1.01004966209287656');
        Observer.Expect('0.595^9', '0.00934657922485249');
        Observer.Expect('1.00000047437854083^2', '1.0000009487573067');
        Observer.Expect('1.0001^D', '1.01004966209287656');
        Observer.Verify();
    end;

    // A base literal of more than 18 digits or decimals.
    [Test]
    procedure LongLiterals()
    var
        Observer: Codeunit "Probe Observer";
        D: Decimal;
    begin
        Observer.Observe('1.2345678901234567891^1', Shown(Power(1.2345678901234567891, 1)));
        Observer.Observe('1.2345678901234567891^2', Shown(Power(1.2345678901234567891, 2)));
        Observer.Observe('1.2345678901234567891^3', Shown(Power(1.2345678901234567891, 3)));
        Observer.Observe('1234567.123456789012345678^1', Shown(Power(1234567.123456789012345678, 1)));
        Observer.Observe('1234567.123456789012345678^2', Shown(Power(1234567.123456789012345678, 2)));
        Observer.Observe('1234567.123456789012345678^3', Shown(Power(1234567.123456789012345678, 3)));
        Observer.Observe('0.1234567890123456789^1', Shown(Power(0.1234567890123456789, 1)));
        Observer.Observe('0.1234567890123456789^2', Shown(Power(0.1234567890123456789, 2)));
        Observer.Observe('0.1234567890123456789^3', Shown(Power(0.1234567890123456789, 3)));
        Observer.Observe('0.12345678901234567891^1', Shown(Power(0.12345678901234567891, 1)));
        Observer.Observe('0.12345678901234567891^2', Shown(Power(0.12345678901234567891, 2)));
        Observer.Observe('0.12345678901234567891^3', Shown(Power(0.12345678901234567891, 3)));
        Observer.Observe('1.99999999999999999949^1', Shown(Power(1.99999999999999999949, 1)));
        Observer.Observe('1.99999999999999999949^2', Shown(Power(1.99999999999999999949, 2)));
        Observer.Observe('1.99999999999999999949^3', Shown(Power(1.99999999999999999949, 3)));
        Observer.Expect('1.2345678901234567891^1', '1.23456789012345679');
        Observer.Expect('1.2345678901234567891^2', '1.52415787532388368');
        Observer.Expect('1.2345678901234567891^3', '1.88167637235365778');
        Observer.Expect('1234567.123456789012345678^1', '1234567.12345678901');
        Observer.Expect('1234567.123456789012345678^2', '1524155982320.37052');
        Observer.Expect('1234567.123456789012345678^3', 'ERR OutsidePermittedRange | The value of Decimal parameter  is outside of the permitted range. The current value is: 1,881,672,866,792,716,400. The permitted range is: from -999,999,999,999,999.99 to 999,999,999,999,999.99.');
        Observer.Expect('0.1234567890123456789^1', '0.123456789012345679');
        Observer.Expect('0.1234567890123456789^2', '0.015241578753238837');
        Observer.Expect('0.1234567890123456789^3', '0.001881676372353658');
        Observer.Expect('0.12345678901234567891^1', '0.123456789012345679');
        Observer.Expect('0.12345678901234567891^2', '0.015241578753238837');
        Observer.Expect('0.12345678901234567891^3', '0.001881676372353658');
        Observer.Expect('1.99999999999999999949^1', '2');
        Observer.Expect('1.99999999999999999949^2', '4');
        Observer.Expect('1.99999999999999999949^3', '8');
        Observer.Verify();
    end;

    // The same literals put into a variable first.
    [Test]
    procedure LongLiterals_Variable()
    var
        Observer: Codeunit "Probe Observer";
        D: Decimal;
    begin
        D := 1.2345678901234567891;
        Observer.Observe('1.2345678901234567891^1', Shown(Power(D, 1)));
        Observer.Observe('1.2345678901234567891^2', Shown(Power(D, 2)));
        Observer.Observe('1.2345678901234567891^3', Shown(Power(D, 3)));
        D := 1234567.123456789012345678;
        Observer.Observe('1234567.123456789012345678^1', Shown(Power(D, 1)));
        Observer.Observe('1234567.123456789012345678^2', Shown(Power(D, 2)));
        Observer.Observe('1234567.123456789012345678^3', Shown(Power(D, 3)));
        D := 0.1234567890123456789;
        Observer.Observe('0.1234567890123456789^1', Shown(Power(D, 1)));
        Observer.Observe('0.1234567890123456789^2', Shown(Power(D, 2)));
        Observer.Observe('0.1234567890123456789^3', Shown(Power(D, 3)));
        D := 0.12345678901234567891;
        Observer.Observe('0.12345678901234567891^1', Shown(Power(D, 1)));
        Observer.Observe('0.12345678901234567891^2', Shown(Power(D, 2)));
        Observer.Observe('0.12345678901234567891^3', Shown(Power(D, 3)));
        D := 1.99999999999999999949;
        Observer.Observe('1.99999999999999999949^1', Shown(Power(D, 1)));
        Observer.Observe('1.99999999999999999949^2', Shown(Power(D, 2)));
        Observer.Observe('1.99999999999999999949^3', Shown(Power(D, 3)));
        Observer.Expect('1.2345678901234567891^1', '1.23456789012345679');
        Observer.Expect('1.2345678901234567891^2', '1.52415787532388368');
        Observer.Expect('1.2345678901234567891^3', '1.88167637235365778');
        Observer.Expect('1234567.123456789012345678^1', '1234567.12345678901');
        Observer.Expect('1234567.123456789012345678^2', '1524155982320.37052');
        Observer.Expect('1234567.123456789012345678^3', 'ERR OutsidePermittedRange | The value of Decimal parameter  is outside of the permitted range. The current value is: 1,881,672,866,792,716,400. The permitted range is: from -999,999,999,999,999.99 to 999,999,999,999,999.99.');
        Observer.Expect('0.1234567890123456789^1', '0.123456789012345679');
        Observer.Expect('0.1234567890123456789^2', '0.015241578753238837');
        Observer.Expect('0.1234567890123456789^3', '0.001881676372353658');
        Observer.Expect('0.12345678901234567891^1', '0.123456789012345679');
        Observer.Expect('0.12345678901234567891^2', '0.015241578753238837');
        Observer.Expect('0.12345678901234567891^3', '0.001881676372353658');
        Observer.Expect('1.99999999999999999949^1', '2');
        Observer.Expect('1.99999999999999999949^2', '4');
        Observer.Expect('1.99999999999999999949^3', '8');
        Observer.Verify();
    end;

    // An exponent literal that is whole only after it is kept to 18 digits.
    [Test]
    procedure LongExponentLiterals()
    var
        Observer: Codeunit "Probe Observer";
        D: Decimal;
    begin
        Observer.Observe('1.0001^100.00000000000000000001', Shown(Power(1.0001, 100.00000000000000000001)));
        Observer.Observe('1.0001^99.99999999999999999999', Shown(Power(1.0001, 99.99999999999999999999)));
        D := 100.00000000000000000001;
        Observer.Observe('1.0001^variable', Shown(Power(1.0001, D)));
        Observer.Expect('1.0001^100.00000000000000000001', '1.01004966209287656');
        Observer.Expect('1.0001^99.99999999999999999999', '1.01004966209287656');
        Observer.Expect('1.0001^variable', '1.01004966209287656');
        Observer.Verify();
    end;

    // A base below 1E-18, made by a product or a quotient.
    [Test]
    procedure TinyArguments()
    var
        Observer: Codeunit "Probe Observer";
        A: Decimal;
        B: Decimal;
        S: Decimal;
    begin
        A := 0.000000001;
        B := 0.0000000002;
        S := A * B;
        Observer.Observe('S = 0', Format(S = 0, 0, 9));
        Observer.Observe('S times 1E10', Shown(S * 10000000000.0));
        Observer.Observe('S^1 = 0', Format(Power(S, 1) = 0, 0, 9));
        Observer.Observe('S^1 times 1E10', Shown(Power(S, 1) * 10000000000.0));
        Observer.Observe('product^1 times 1E10', Shown(Power(A * B, 1) * 10000000000.0));
        B := 0.0000000006;
        S := A * B;
        Observer.Observe('6E-19 = 0', Format(S = 0, 0, 9));
        Observer.Observe('6E-19^1 times 1E10', Shown(Power(S, 1) * 10000000000.0));
        Observer.Observe('6E-19 product^1 times 1E10', Shown(Power(A * B, 1) * 10000000000.0));
        Observer.Observe('S^0', Shown(Power(S, 0)));
        A := 2;
        B := 3;
        Observer.Observe('(2/3)^2', Shown(Power(A / B, 2)));
        Observer.Observe('(2/3)^5', Shown(Power(A / B, 5)));
        S := A / B;
        Observer.Observe('S 2/3^5', Shown(Power(S, 5)));
        Observer.Expect('S = 0', 'false');
        Observer.Expect('S times 1E10', '0.000000002');
        Observer.Expect('S^1 = 0', 'false');
        Observer.Expect('S^1 times 1E10', '0.000000002');
        Observer.Expect('product^1 times 1E10', '0.000000002');
        Observer.Expect('6E-19 = 0', 'false');
        Observer.Expect('6E-19^1 times 1E10', '0.000000006');
        Observer.Expect('6E-19 product^1 times 1E10', '0.000000006');
        Observer.Expect('S^0', '1');
        Observer.Expect('(2/3)^2', '0.444444444444444445');
        Observer.Expect('(2/3)^5', '0.13168724279835391');
        Observer.Expect('S 2/3^5', '0.13168724279835391');
        Observer.Verify();
    end;

    // What a result at the 18th decimal holds when a calculation goes on with it.
    [Test]
    procedure ResultsBelowOneDigit()
    var
        Observer: Codeunit "Probe Observer";
        D: Decimal;
        R: Decimal;
    begin
        D := 0.1;
        Observer.Observe('0.1^19 = 0', Format(Power(D, 19) = 0, 0, 9));
        Observer.Observe('0.1^19 times 1E10', Shown(Power(D, 19) * 10000000000.0));
        R := Power(D, 19);
        Observer.Observe('variable 0.1^19 = 0', Format(R = 0, 0, 9));
        Observer.Observe('variable 0.1^19 times 1E10', Shown(R * 10000000000.0));
        D := 0.5;
        Observer.Observe('0.5^60 times 1E10', Shown(Power(D, 60) * 10000000000.0));
        Observer.Observe('0.5^60 = 1E-18', Format(Power(D, 60) = 0.000000000000000001, 0, 9));
        Observer.Observe('0.5^59 times 1E10', Shown(Power(D, 59) * 10000000000.0));
        Observer.Observe('0.5^61 times 1E10', Shown(Power(D, 61) * 10000000000.0));
        D := -0.5;
        Observer.Observe('-0.5^59 times 1E10', Shown(Power(D, 59) * 10000000000.0));
        Observer.Observe('-0.5^61 = 0', Format(Power(D, 61) = 0, 0, 9));
        D := 0.595;
        Observer.Observe('0.595^9 times 1E10', Shown(Power(D, 9) * 10000000000.0));
        Observer.Expect('0.1^19 = 0', 'false');
        Observer.Expect('0.1^19 times 1E10', '0.000000001');
        Observer.Expect('variable 0.1^19 = 0', 'false');
        Observer.Expect('variable 0.1^19 times 1E10', '0.000000001');
        Observer.Expect('0.5^60 times 1E10', '0.00000000867361738');
        Observer.Expect('0.5^60 = 1E-18', 'false');
        Observer.Expect('0.5^59 times 1E10', '0.00000001734723476');
        Observer.Expect('0.5^61 times 1E10', '0.00000000433680869');
        Observer.Expect('-0.5^59 times 1E10', '-0.00000001734723476');
        Observer.Expect('-0.5^61 = 0', 'false');
        Observer.Expect('0.595^9 times 1E10', '93465792.2485248961');
        Observer.Verify();
    end;

    // The result as a BigInteger, as an operand and as the next base.
    [Test]
    procedure ResultUses()
    var
        Observer: Codeunit "Probe Observer";
        D: Decimal;
        R: Decimal;
        L: BigInteger;
        I: Integer;
    begin
        L := Power(4, 31);
        Observer.Observe('BigInteger 4^31', Format(L, 0, 9));
        L := Power(-7, 21);
        Observer.Observe('BigInteger -7^21', Format(L, 0, 9));
        I := Power(-7, 11);
        Observer.Observe('Integer -7^11', Format(I, 0, 9));
        D := 1.0001;
        Observer.Observe('equals its text', Format(Power(D, 100) = 1.01004966209287656, 0, 9));
        Observer.Observe('less one', Shown(Power(D, 100) - 1));
        Observer.Observe('of a power', Shown(Power(Power(D, 100), 100)));
        R := Power(D, 100);
        R := Power(R, 100);
        Observer.Observe('of a variable', Shown(R));
        Observer.Expect('BigInteger 4^31', '4611686018427387900');
        Observer.Expect('BigInteger -7^21', '-558545864083284007');
        Observer.Expect('Integer -7^11', '-1977326743');
        Observer.Expect('equals its text', 'true');
        Observer.Expect('less one', '0.01004966209287656');
        Observer.Expect('of a power', '2.71814592682522226');
        Observer.Expect('of a variable', '2.71814592682522226');
        Observer.Verify();
    end;

    // A negative base whose power is too small for a Decimal.
    [Test]
    procedure NegativeUnderflow()
    var
        Observer: Codeunit "Probe Observer";
        D: Decimal;
        R: Decimal;
    begin
        D := -0.5;
        Observer.Observe('-0.5^61', Shown(Power(D, 61)));
        Observer.Observe('-0.5^101', Shown(Power(D, 101)));
        Observer.Observe('-0.5^101 = 0', Format(Power(D, 101) = 0, 0, 9));
        Observer.Observe('-0.5^101 < 0', Format(Power(D, 101) < 0, 0, 9));
        Observer.Observe('-0.5^95 times 1E10', Shown(Power(D, 95) * 10000000000.0 * 10000000000.0));
        Observer.Observe('-0.5^10001', Shown(Power(D, 10001)));
        R := Power(D, 101);
        Observer.Observe('variable -0.5^101', Shown(R));
        Observer.Observe('-0.5^101 plus 1', Shown(R + 1));
        D := 0;
        Observer.Observe('0^3', Shown(Power(D, 3)));
        D := -0.0001;
        Observer.Observe('-0.0001^7', Shown(Power(D, 7)));
        Observer.Observe('-0.0001^7 = 0', Format(Power(D, 7) = 0, 0, 9));
        Observer.Observe('-0.0001^8', Shown(Power(D, 8)));
        Observer.Observe('0.0001^7 = 0', Format(Power(-D, 7) = 0, 0, 9));
        Observer.Observe('0.0001^8 = 0', Format(Power(-D, 8) = 0, 0, 9));
        Observer.Expect('-0.5^61', '-0');
        Observer.Expect('-0.5^101', '0');
        Observer.Expect('-0.5^101 = 0', 'true');
        Observer.Expect('-0.5^101 < 0', 'false');
        Observer.Expect('-0.5^95 times 1E10', '0');
        Observer.Expect('-0.5^10001', '0');
        Observer.Expect('variable -0.5^101', '0');
        Observer.Expect('-0.5^101 plus 1', '1');
        Observer.Expect('0^3', '0');
        Observer.Expect('-0.0001^7', '-0');
        Observer.Expect('-0.0001^7 = 0', 'false');
        Observer.Expect('-0.0001^8', '0');
        Observer.Expect('0.0001^7 = 0', 'false');
        Observer.Expect('0.0001^8 = 0', 'true');
        Observer.Verify();
    end;

    // Factors below 1 with fewer than 18 digits, cut at 28 decimals: the last digits tell the order and the rounding of the products.
    [Test]
    procedure ProductsPast28Decimals()
    var
        Observer: Codeunit "Probe Observer";
        D: Decimal;
    begin
        D := 0.0504;
        Observer.Observe('0.0504^10 times 1E10', Shown(Power(D, 10) * 10000000000.0));
        D := 0.02065;
        Observer.Observe('0.02065^10 times 1E20', Shown(Power(D, 10) * 10000000000.0 * 10000000000.0));
        D := 0.0325;
        Observer.Observe('0.0325^13 times 1E20', Shown(Power(D, 13) * 10000000000.0 * 10000000000.0));
        D := 0.062;
        Observer.Observe('0.062^15 times 1E20', Shown(Power(D, 15) * 10000000000.0 * 10000000000.0));
        D := 0.107;
        Observer.Observe('0.107^11 times 1E10', Shown(Power(D, 11) * 10000000000.0));
        D := 0.125;
        Observer.Observe('0.125^11 times 1E10', Shown(Power(D, 11) * 10000000000.0));
        D := 0.128;
        Observer.Observe('0.128^13 times 1E10', Shown(Power(D, 13) * 10000000000.0));
        D := -0.125;
        Observer.Observe('-0.125^11 times 1E10', Shown(Power(D, 11) * 10000000000.0));
        D := -0.0504;
        Observer.Observe('-0.0504^10 times 1E10', Shown(Power(D, 10) * 10000000000.0));
        D := -0.0325;
        Observer.Observe('-0.0325^13 times 1E20', Shown(Power(D, 13) * 10000000000.0 * 10000000000.0));
        Observer.Expect('0.0504^10 times 1E10', '0.001057560848118006');
        Observer.Expect('0.02065^10 times 1E20', '1409.93976715');
        Observer.Expect('0.0325^13 times 1E20', '4.51319078');
        Observer.Expect('0.062^15 times 1E20', '76.89097049');
        Observer.Expect('0.107^11 times 1E10', '0.21048519522998349');
        Observer.Expect('0.125^11 times 1E10', '1.16415321826934815');
        Observer.Expect('0.128^13 times 1E10', '0.024758800785707605');
        Observer.Expect('-0.125^11 times 1E10', '-1.16415321826934815');
        Observer.Expect('-0.0504^10 times 1E10', '0.001057560848118006');
        Observer.Expect('-0.0325^13 times 1E20', '-4.51319078');
        Observer.Verify();
    end;

    // The first and the last exponents of the rule, for a base whose square passes the Decimal range, and a Variant.
    [Test]
    procedure ExponentEdges()
    var
        Observer: Codeunit "Probe Observer";
        D: Decimal;
        E: Decimal;
        V: Variant;
    begin
        D := 281474976710656.0;
        Observer.Observe('281474976710656^1', Shown(Power(D, 1)));
        Observer.Observe('281474976710656^0', Shown(Power(D, 0)));
        D := 1.0000000001;
        E := 2147483646;
        Observer.Observe('1.0000000001^2147483646', Shown(Power(D, E)));
        E := 2147483646.9999999999;
        Observer.Observe('1.0000000001^2147483646.9999999999', Shown(Power(D, E)));
        Observer.Observe('literal exponent 2147483646.9999999999', Shown(Power(D, 2147483646.9999999999)));
        Observer.Observe('literal exponent 2147483646.0000000001', Shown(Power(D, 2147483646.0000000001)));
        D := 1.0001;
        V := D;
        Observer.Observe('Variant 1.0001^100', Shown(Power(V, 100)));
        V := 100;
        Observer.Observe('1.0001^Variant 100', Shown(Power(D, V)));
        Observer.Expect('281474976710656^1', '281474976710656');
        Observer.Expect('281474976710656^0', '1');
        Observer.Expect('1.0000000001^2147483646', '1.2395499426000118');
        Observer.Expect('1.0000000001^2147483646.9999999999', '1.23954996520806');
        Observer.Expect('literal exponent 2147483646.9999999999', '1.23954996520806');
        Observer.Expect('literal exponent 2147483646.0000000001', '1.2395499426000118');
        Observer.Expect('Variant 1.0001^100', '1.01004966209287656');
        Observer.Expect('1.0001^Variant 100', '1.01004966209287656');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure TryShow(Value: Decimal; var Result: Text)
    begin
        Result := Format(Value, 0, 9);
    end;

    // The value as Format writes it, or the range error of Format with the value in it.
    local procedure Shown(Value: Decimal): Text
    var
        Result: Text;
    begin
        if TryShow(Value, Result) then
            exit(Result);
        exit('ERR ' + GetLastErrorCode() + ' | ' + GetLastErrorText());
    end;

    // 0.5^94 still rounds up to the last of the 28 decimals of a .NET Decimal, 0.5^95 rounds to 0. Negative base: NegativeUnderflow.
    [Test]
    procedure PositiveUnderflow()
    var
        Observer: Codeunit "Probe Observer";
        D: Decimal;
        R: Decimal;
    begin
        D := 0.5;
        Observer.Observe('0.5^61', Shown(Power(D, 61)));
        Observer.Observe('0.5^61 = 0', Format(Power(D, 61) = 0, 0, 9));
        Observer.Observe('0.5^92 = 0', Format(Power(D, 92) = 0, 0, 9));
        Observer.Observe('0.5^93 = 0', Format(Power(D, 93) = 0, 0, 9));
        Observer.Observe('0.5^94 = 0', Format(Power(D, 94) = 0, 0, 9));
        Observer.Observe('0.5^95 = 0', Format(Power(D, 95) = 0, 0, 9));
        Observer.Observe('0.5^101', Shown(Power(D, 101)));
        Observer.Observe('0.5^101 = 0', Format(Power(D, 101) = 0, 0, 9));
        R := Power(D, 101);
        Observer.Observe('0.5^101 plus 1', Shown(R + 1));
        Observer.Expect('0.5^61', '0');
        Observer.Expect('0.5^61 = 0', 'false');
        Observer.Expect('0.5^92 = 0', 'false');
        Observer.Expect('0.5^93 = 0', 'false');
        Observer.Expect('0.5^94 = 0', 'false');
        Observer.Expect('0.5^95 = 0', 'true');
        Observer.Expect('0.5^101', '0');
        Observer.Expect('0.5^101 = 0', 'true');
        Observer.Expect('0.5^101 plus 1', '1');
        Observer.Verify();
    end;

    // The same digits as a base of Power(B, 1), by the way they reach it.
    [Test]
    procedure EighteenDigitsBySource()
    var
        Observer: Codeunit "Probe Observer";
        D: Decimal;
        E: Decimal;
    begin
        Observer.Observe('literal', Shown(Power(0.1234567890123456789, 1)));
        D := 0.1234567890123456789;
        Observer.Observe('variable from a literal', Shown(Power(D, 1)));
        Evaluate(E, '0.1234567890123456789', 9);
        Observer.Observe('variable from Evaluate', Shown(Power(E, 1)));
        Observer.Observe('negative literal', Shown(Power(-0.1234567890123456789, 1)));
        Evaluate(E, '-0.1234567890123456789', 9);
        Observer.Observe('negative from Evaluate', Shown(Power(E, 1)));
        Observer.Observe('literal below the half', Shown(Power(0.1234567890123456784, 1)));
        Observer.Observe('literal at the half', Shown(Power(0.1234567890123456785, 1)));
        Observer.Expect('literal', '0.123456789012345679');
        Observer.Expect('variable from a literal', '0.123456789012345679');
        Observer.Expect('variable from Evaluate', '0.123456789012345678');
        Observer.Expect('negative literal', '-0.123456789012345679');
        Observer.Expect('negative from Evaluate', '-0.123456789012345678');
        Observer.Expect('literal below the half', '0.123456789012345678');
        Observer.Expect('literal at the half', '0.123456789012345679');
        Observer.Verify();
    end;
}
