// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-operators-and-expressions
// Scope: in-scope
// Fixtures used: Probe Observer (69160, support app); own objects 83459
// Probe: written against local BC 28.5 on Linux (standalone app); every literal asserted is what that tier produced.
// Facts: "/" with a BigInteger, Char, Byte or Option left of a Duration, "/" with a zero divisor next to a Duration, and div / mod of an 18-digit
// BigInteger or Decimal by a Decimal. Companion of DurationDivModLargeQuotient.al.
// Version differences: none measured (27 and 29 by the CI of the pull request).
// BC versions: 27+

codeunit 83459 "BV2 Duration Other Operands"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        DurH19, Dur2, ZDur: Duration;
        B19, B18, Big, ZBig: BigInteger;
        Dec2, Dec18, ZDec: Decimal;
        Chr, ZChr: Char;
        Byt, ZByt: Byte;
        ZInt: Integer;
        Opt, ZOpt: Option A,B,C;

    [Test]
    procedure Duration_Slash_OtherLeft_Large()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('V := B19 / DurH19', Run(1));
        Observer.Observe('V := Big / Dur2', Run(2));
        Observer.Observe('V := Chr / Dur2', Run(3));
        Observer.Observe('V := Byt / Dur2', Run(4));
        Observer.Observe('V := Chr / DurH19', Run(5));
        Observer.Observe('V := Byt / DurH19', Run(6));
        Observer.Observe('V := Opt / Dur2', Run(7));
        Observer.Observe('V := Opt / DurH19', Run(8));
        Observer.Observe('V := DurH19 / Opt', Run(9));
        Observer.Expect('V := B19 / DurH19', 'Decimal,|2');
        Observer.Expect('V := Big / Dur2', 'Decimal,|FMT The value of Decimal parameter  is outside of the permitted range. The current value is: 2,305,843,009,213,693,960. The permitted range is: from -999,999,999,999,999.99 to 999,999,999,999,999.99. | OutsidePermittedRange');
        Observer.Expect('V := Chr / Dur2', 'Decimal,|1');
        Observer.Expect('V := Byt / Dur2', 'Decimal,|1');
        Observer.Expect('V := Chr / DurH19', 'Decimal,|0');
        Observer.Expect('V := Byt / DurH19', 'Decimal,|0');
        Observer.Expect('V := Opt / Dur2', 'Decimal,|1');
        Observer.Expect('V := Opt / DurH19', 'Decimal,|0');
        Observer.Expect('V := DurH19 / Opt', 'Decimal,|FMT The value of Decimal parameter  is outside of the permitted range. The current value is: 2,305,843,009,213,693,960. The permitted range is: from -999,999,999,999,999.99 to 999,999,999,999,999.99. | OutsidePermittedRange');
        Observer.Verify();
    end;

    [Test]
    procedure Duration_Slash_ZeroDivisor()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('V := Dur2 / ZInt', Run(10));
        Observer.Observe('V := Dur2 / ZBig', Run(11));
        Observer.Observe('V := Dur2 / ZDec', Run(12));
        Observer.Observe('V := Dur2 / ZChr', Run(13));
        Observer.Observe('V := Dur2 / ZByt', Run(14));
        Observer.Observe('V := Dur2 / ZOpt', Run(15));
        Observer.Observe('V := Dur2 / ZDur', Run(16));
        Observer.Observe('V := 2 / ZDur', Run(17));
        Observer.Observe('V := Big / ZDur', Run(18));
        Observer.Observe('V := Dec2 / ZDur', Run(19));
        Observer.Observe('V := Chr / ZDur', Run(20));
        Observer.Observe('V := Byt / ZDur', Run(21));
        Observer.Observe('V := Opt / ZDur', Run(22));
        Observer.Expect('V := Dur2 / ZInt', 'ERR Attempted to divide by zero. | AL:DivideByZero');
        Observer.Expect('V := Dur2 / ZBig', 'ERR Attempted to divide by zero. | AL:DivideByZero');
        Observer.Expect('V := Dur2 / ZDec', 'ERR Attempted to divide by zero. | AL:DivideByZero');
        Observer.Expect('V := Dur2 / ZChr', 'ERR Attempted to divide by zero. | AL:DivideByZero');
        Observer.Expect('V := Dur2 / ZByt', 'ERR Attempted to divide by zero. | AL:DivideByZero');
        Observer.Expect('V := Dur2 / ZOpt', 'ERR Attempted to divide by zero. | AL:DivideByZero');
        Observer.Expect('V := Dur2 / ZDur', 'ERR Attempted to divide by zero. | AL:DivideByZero');
        Observer.Expect('V := 2 / ZDur', 'ERR Attempted to divide by zero. | AL:DivideByZero');
        Observer.Expect('V := Big / ZDur', 'ERR Attempted to divide by zero. | AL:DivideByZero');
        Observer.Expect('V := Dec2 / ZDur', 'ERR Attempted to divide by zero. | AL:DivideByZero');
        Observer.Expect('V := Chr / ZDur', 'ERR Attempted to divide by zero. | AL:DivideByZero');
        Observer.Expect('V := Byt / ZDur', 'ERR Attempted to divide by zero. | AL:DivideByZero');
        Observer.Expect('V := Opt / ZDur', 'ERR Attempted to divide by zero. | AL:DivideByZero');
        Observer.Verify();
    end;

    [Test]
    procedure Duration_Div18_Decimal()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('V := B18 div 2.0', Run(23));
        Observer.Observe('V := Dec18 div 2.0', Run(24));
        Observer.Observe('V := B18 div 2', Run(25));
        Observer.Observe('V := B19 div 2.0', Run(26));
        Observer.Observe('V := B19 mod 2.0', Run(27));
        Observer.Observe('V := Dec18 mod 2.0', Run(28));
        Observer.Expect('V := B18 div 2.0', 'Decimal,|FMT The value of Decimal parameter  is outside of the permitted range. The current value is: 500,000,000,000,000,000. The permitted range is: from -999,999,999,999,999.99 to 999,999,999,999,999.99. | OutsidePermittedRange');
        Observer.Expect('V := Dec18 div 2.0', 'Decimal,|FMT The value of Decimal parameter  is outside of the permitted range. The current value is: 500,000,000,000,000,000. The permitted range is: from -999,999,999,999,999.99 to 999,999,999,999,999.99. | OutsidePermittedRange');
        Observer.Expect('V := B18 div 2', 'BigInteger,|499999999999999999');
        Observer.Expect('V := B19 div 2.0', 'Decimal,|FMT The value of Decimal parameter  is outside of the permitted range. The current value is: 4,611,686,018,427,387,910. The permitted range is: from -999,999,999,999,999.99 to 999,999,999,999,999.99. | OutsidePermittedRange');
        Observer.Expect('V := B19 mod 2.0', 'Decimal,|0');
        Observer.Expect('V := Dec18 mod 2.0', 'Decimal,|1');
        Observer.Verify();
    end;

    local procedure Run(N: Integer): Text
    var
        V: Variant;
    begin
        B19 := 9223372036854775807L;
        B18 := 999999999999999999L;
        Big := 4611686018427387905L;
        DurH19 := Big;
        Dur2 := 2;
        Dec2 := 2.5;
        Dec18 := 999999999999999999L;
        Chr := 2;
        Byt := 2;
        Opt := Opt::C;
        ClearLastError();
        if not TryRun(N, V) then
            exit('ERR ' + GetLastErrorText() + ' | ' + GetLastErrorCode());
        exit(Kind(V));
    end;

    local procedure Kind(V: Variant) R: Text
    begin
        if V.IsInteger() then R += 'Integer,';
        if V.IsBigInteger() then R += 'BigInteger,';
        if V.IsDecimal() then R += 'Decimal,';
        if V.IsDuration() then R += 'Duration,';
        if not TryFormat(V, R) then
            R += '|FMT ' + GetLastErrorText() + ' | ' + GetLastErrorCode();
    end;

    [TryFunction]
    local procedure TryFormat(V: Variant; var R: Text)
    begin
        R += '|' + Format(V, 0, 9);
    end;

    [TryFunction]
    local procedure TryRun(N: Integer; var V: Variant)
    begin
        case N of
            1:
                V := B19 / DurH19;
            2:
                V := Big / Dur2;
            3:
                V := Chr / Dur2;
            4:
                V := Byt / Dur2;
            5:
                V := Chr / DurH19;
            6:
                V := Byt / DurH19;
            7:
                V := Opt / Dur2;
            8:
                V := Opt / DurH19;
            9:
                V := DurH19 / Opt;
            10:
                V := Dur2 / ZInt;
            11:
                V := Dur2 / ZBig;
            12:
                V := Dur2 / ZDec;
            13:
                V := Dur2 / ZChr;
            14:
                V := Dur2 / ZByt;
            15:
                V := Dur2 / ZOpt;
            16:
                V := Dur2 / ZDur;
            17:
                V := 2 / ZDur;
            18:
                V := Big / ZDur;
            19:
                V := Dec2 / ZDur;
            20:
                V := Chr / ZDur;
            21:
                V := Byt / ZDur;
            22:
                V := Opt / ZDur;
            23:
                V := B18 div 2.0;
            24:
                V := Dec18 div 2.0;
            25:
                V := B18 div 2;
            26:
                V := B19 div 2.0;
            27:
                V := B19 mod 2.0;
            28:
                V := Dec18 mod 2.0;
        end;
    end;
}
