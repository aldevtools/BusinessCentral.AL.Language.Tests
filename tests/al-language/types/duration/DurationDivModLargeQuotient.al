// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-operators-and-expressions
// Scope: in-scope
// Fixtures used: Probe Observer (69160, support app); own objects 83454
// Probe: written against local BC 28.5 on Linux (standalone app); every literal asserted is what that tier produced.
// Facts: div, mod and / with a Duration of 19 digits. With whole-number operands (Integer, BigInteger, Duration) div and mod are exact
// integer operations; a Decimal result then keeps 18 digits. A Decimal operand or "/" reduces the operands to 18 digits first.
// A small Duration: D := 90000; D /= 7 (12857.14...) raises the Int64 conversion overflow error; D /= 4 (22500) does not.
// Version differences: none measured (27 and 29 by the CI of the pull request).
// BC versions: 27+

codeunit 83454 "BV2 Duration Large"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Dur19, DurE18, DurH19, DurL17, Dur2, NegDur19, NegH19, D: Duration;
        B19, Big: BigInteger;
        Dec2: Decimal;
        Chr: Char;
        Byt: Byte;
        Cell: Integer;

    [Test]
    procedure Duration_DivInt_Large()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('V := Dur19 div 2', Run(1));
        Observer.Observe('V := Dur19 mod 2', Run(2));
        Observer.Observe('V := DurH19 div 7', Run(3));
        Observer.Observe('V := DurH19 mod 7', Run(4));
        Observer.Observe('V := DurH19 div 1', Run(5));
        Observer.Expect('V := Dur19 div 2', 'Decimal,|FMT The value of Decimal parameter  is outside of the permitted range. The current value is: 4,611,686,018,427,387,900. The permitted range is: from -999,999,999,999,999.99 to 999,999,999,999,999.99. | OutsidePermittedRange');
        Observer.Expect('V := Dur19 mod 2', 'BigInteger,|1');
        Observer.Expect('V := DurH19 div 7', 'Decimal,|FMT The value of Decimal parameter  is outside of the permitted range. The current value is: 658,812,288,346,769,700. The permitted range is: from -999,999,999,999,999.99 to 999,999,999,999,999.99. | OutsidePermittedRange');
        Observer.Expect('V := DurH19 mod 7', 'BigInteger,|5');
        Observer.Expect('V := DurH19 div 1', 'Decimal,|FMT The value of Decimal parameter  is outside of the permitted range. The current value is: 4,611,686,018,427,387,910. The permitted range is: from -999,999,999,999,999.99 to 999,999,999,999,999.99. | OutsidePermittedRange');
        Observer.Verify();
    end;

    [Test]
    procedure Duration_DivBigInt_Large()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('V := Dur19 div 2L', Run(6));
        Observer.Observe('V := Dur19 mod 2L', Run(7));
        Observer.Observe('V := B19 div Dur2', Run(8));
        Observer.Observe('V := B19 mod Dur2', Run(9));
        Observer.Expect('V := Dur19 div 2L', 'Decimal,|FMT The value of Decimal parameter  is outside of the permitted range. The current value is: 4,611,686,018,427,387,900. The permitted range is: from -999,999,999,999,999.99 to 999,999,999,999,999.99. | OutsidePermittedRange');
        Observer.Expect('V := Dur19 mod 2L', 'BigInteger,|1');
        Observer.Expect('V := B19 div Dur2', 'Decimal,|FMT The value of Decimal parameter  is outside of the permitted range. The current value is: 4,611,686,018,427,387,900. The permitted range is: from -999,999,999,999,999.99 to 999,999,999,999,999.99. | OutsidePermittedRange');
        Observer.Expect('V := B19 mod Dur2', 'BigInteger,|1');
        Observer.Verify();
    end;

    [Test]
    procedure Duration_DivDecimal_Large()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('V := Dur19 div 2.0', Run(10));
        Observer.Observe('V := Dur19 mod 2.0', Run(11));
        Observer.Observe('V := DurH19 mod 7.0', Run(12));
        Observer.Observe('V := DurH19 div 1.0', Run(13));
        Observer.Observe('V := Dur19 div 100000.0', Run(14));
        Observer.Observe('V := Dur19 mod 100000.0', Run(15));
        Observer.Expect('V := Dur19 div 2.0', 'Decimal,|FMT The value of Decimal parameter  is outside of the permitted range. The current value is: 4,611,686,018,427,387,910. The permitted range is: from -999,999,999,999,999.99 to 999,999,999,999,999.99. | OutsidePermittedRange');
        Observer.Expect('V := Dur19 mod 2.0', 'Decimal,|0');
        Observer.Expect('V := DurH19 mod 7.0', 'Decimal,|3');
        Observer.Expect('V := DurH19 div 1.0', 'Decimal,|FMT The value of Decimal parameter  is outside of the permitted range. The current value is: 4,611,686,018,427,387,910. The permitted range is: from -999,999,999,999,999.99 to 999,999,999,999,999.99. | OutsidePermittedRange');
        Observer.Expect('V := Dur19 div 100000.0', 'Decimal,|92233720368547');
        Observer.Expect('V := Dur19 mod 100000.0', 'Decimal,|75810');
        Observer.Verify();
    end;

    [Test]
    procedure Duration_DivDur_Large()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('V := Dur19 div Dur2', Run(16));
        Observer.Observe('V := Dur19 mod Dur2', Run(17));
        Observer.Observe('V := Dur19 div DurH19', Run(18));
        Observer.Observe('V := Dur19 mod DurH19', Run(19));
        Observer.Observe('V := DurH19 mod DurL17', Run(20));
        Observer.Expect('V := Dur19 div Dur2', 'BigInteger,|4611686018427387903');
        Observer.Expect('V := Dur19 mod Dur2', 'BigInteger,|1');
        Observer.Expect('V := Dur19 div DurH19', 'BigInteger,|1');
        Observer.Expect('V := Dur19 mod DurH19', 'BigInteger,|4611686018427387902');
        Observer.Expect('V := DurH19 mod DurL17', 'BigInteger,|11686018427387905');
        Observer.Verify();
    end;

    [Test]
    procedure Duration_DivLeft_Large()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('V := 2 div Dur19', Run(21));
        Observer.Observe('V := 2 mod Dur19', Run(22));
        Observer.Observe('V := Dec2 div Dur19', Run(23));
        Observer.Observe('V := Dec2 mod Dur19', Run(24));
        Observer.Expect('V := 2 div Dur19', 'Decimal,|0');
        Observer.Expect('V := 2 mod Dur19', 'BigInteger,|2');
        Observer.Expect('V := Dec2 div Dur19', 'Decimal,|0');
        Observer.Expect('V := Dec2 mod Dur19', 'Decimal,|2.5');
        Observer.Verify();
    end;

    [Test]
    procedure Duration_Div18_Controls()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('V := DurE18 div 7', Run(25));
        Observer.Observe('V := DurE18 mod 7', Run(26));
        Observer.Observe('V := DurE18 div 2.0', Run(27));
        Observer.Observe('V := DurE18 mod Dur2', Run(28));
        Observer.Observe('V := Dur19 div 100000', Run(29));
        Observer.Observe('V := Dur19 mod 100000', Run(30));
        Observer.Expect('V := DurE18 div 7', 'Decimal,|FMT The value of Decimal parameter  is outside of the permitted range. The current value is: 142,857,142,857,142,857. The permitted range is: from -999,999,999,999,999.99 to 999,999,999,999,999.99. | OutsidePermittedRange');
        Observer.Expect('V := DurE18 mod 7', 'BigInteger,|0');
        Observer.Expect('V := DurE18 div 2.0', 'Decimal,|FMT The value of Decimal parameter  is outside of the permitted range. The current value is: 500,000,000,000,000,000. The permitted range is: from -999,999,999,999,999.99 to 999,999,999,999,999.99. | OutsidePermittedRange');
        Observer.Expect('V := DurE18 mod Dur2', 'BigInteger,|1');
        Observer.Expect('V := Dur19 div 100000', 'Decimal,|92233720368547');
        Observer.Expect('V := Dur19 mod 100000', 'BigInteger,|75807');
        Observer.Verify();
    end;

    [Test]
    procedure Duration_DivNegative_Large()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('V := NegDur19 div 2', Run(31));
        Observer.Observe('V := NegDur19 mod 7', Run(32));
        Observer.Observe('V := NegDur19 mod 7.0', Run(33));
        Observer.Observe('V := NegDur19 div Dur2', Run(34));
        Observer.Expect('V := NegDur19 div 2', 'Decimal,|FMT The value of Decimal parameter  is outside of the permitted range. The current value is: -4,611,686,018,427,387,900. The permitted range is: from -999,999,999,999,999.99 to 999,999,999,999,999.99. | OutsidePermittedRange');
        Observer.Expect('V := NegDur19 mod 7', 'BigInteger,|0');
        Observer.Expect('V := NegDur19 mod 7.0', 'Decimal,|-3');
        Observer.Expect('V := NegDur19 div Dur2', 'BigInteger,|-4611686018427387903');
        Observer.Verify();
    end;

    [Test]
    procedure Duration_Slash_Negative_Large()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('V := NegDur19 / 2', Run(35));
        Observer.Observe('V := NegH19 / 1', Run(36));
        Observer.Observe('V := Dur19 / -2', Run(37));
        Observer.Observe('V := Dur19 / -2.0', Run(38));
        Observer.Expect('V := NegDur19 / 2', 'Decimal,|FMT The value of Decimal parameter  is outside of the permitted range. The current value is: -4,611,686,018,427,387,910. The permitted range is: from -999,999,999,999,999.99 to 999,999,999,999,999.99. | OutsidePermittedRange');
        Observer.Expect('V := NegH19 / 1', 'Decimal,|FMT The value of Decimal parameter  is outside of the permitted range. The current value is: -4,611,686,018,427,387,910. The permitted range is: from -999,999,999,999,999.99 to 999,999,999,999,999.99. | OutsidePermittedRange');
        Observer.Expect('V := Dur19 / -2', 'Decimal,|FMT The value of Decimal parameter  is outside of the permitted range. The current value is: -4,611,686,018,427,387,910. The permitted range is: from -999,999,999,999,999.99 to 999,999,999,999,999.99. | OutsidePermittedRange');
        Observer.Expect('V := Dur19 / -2.0', 'Decimal,|FMT The value of Decimal parameter  is outside of the permitted range. The current value is: -4,611,686,018,427,387,910. The permitted range is: from -999,999,999,999,999.99 to 999,999,999,999,999.99. | OutsidePermittedRange');
        Observer.Verify();
    end;

    [Test]
    procedure Duration_Slash_LargeDurationPairs()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('V := Dur19 / Dur19', Run(39));
        Observer.Observe('V := 90000 / DurH19', Run(40));
        Observer.Observe('V := DurH19 / Dur19', Run(41));
        Observer.Observe('V := Dec2 / DurH19', Run(42));
        Observer.Observe('V := DurH19 / 100000', Run(43));
        Observer.Observe('V := DurH19 / Chr', Run(44));
        Observer.Observe('V := DurH19 / Byt', Run(45));
        Observer.Expect('V := Dur19 / Dur19', 'Decimal,|1');
        Observer.Expect('V := 90000 / DurH19', 'Decimal,|0.000000000000019516');
        Observer.Expect('V := DurH19 / Dur19', 'Decimal,|0.500000000000000001');
        Observer.Expect('V := Dec2 / DurH19', 'Decimal,|0.000000000000000001');
        Observer.Expect('V := DurH19 / 100000', 'Decimal,|46116860184273.8791');
        Observer.Expect('V := DurH19 / Chr', 'Decimal,|FMT The value of Decimal parameter  is outside of the permitted range. The current value is: 2,305,843,009,213,693,960. The permitted range is: from -999,999,999,999,999.99 to 999,999,999,999,999.99. | OutsidePermittedRange');
        Observer.Expect('V := DurH19 / Byt', 'Decimal,|FMT The value of Decimal parameter  is outside of the permitted range. The current value is: 2,305,843,009,213,693,960. The permitted range is: from -999,999,999,999,999.99 to 999,999,999,999,999.99. | OutsidePermittedRange');
        Observer.Verify();
    end;

    [Test]
    procedure Duration_Compound_Small()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('D := 90000; D /= 4; V := D', Run(46));
        Observer.Observe('D := 90000; D /= 7; V := D', Run(47));
        Observer.Observe('D := 90000; D /= 2.0; V := D', Run(48));
        Observer.Observe('D := 90000; D /= Dur2; V := D', Run(49));
        Observer.Expect('D := 90000; D /= 4; V := D', 'Duration,|P0DT0H0M22.5S');
        Observer.Expect('D := 90000; D /= 7; V := D', 'ERR Overflow under conversion of Microsoft.Dynamics.Nav.Runtime.Decimal18 value 12857.1428571428571 to System.Int64. | ConversionCast');
        Observer.Expect('D := 90000; D /= 2.0; V := D', 'Duration,|P0DT0H0M45.0S');
        Observer.Expect('D := 90000; D /= Dur2; V := D', 'Duration,|P0DT0H0M45.0S');
        Observer.Verify();
    end;

    [Test]
    procedure Duration_Compound_Large()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('D := Dur19; D /= 2; V := D', Run(50));
        Observer.Observe('D := Dur19; D /= 100000; V := D', Run(51));
        Observer.Observe('D := DurE18; D /= 10000; V := D', Run(52));
        Observer.Expect('D := Dur19; D /= 2; V := D', 'Duration,|FMT Arithmetic operation resulted in an overflow. | AL:Overflow');
        Observer.Expect('D := Dur19; D /= 100000; V := D', 'ERR Overflow under conversion of Microsoft.Dynamics.Nav.Runtime.Decimal18 value 92233720368547.7581 to System.Int64. | ConversionCast');
        Observer.Expect('D := DurE18; D /= 10000; V := D', 'ERR Overflow under conversion of Microsoft.Dynamics.Nav.Runtime.Decimal18 value 99999999999999.9999 to System.Int64. | ConversionCast');
        Observer.Verify();
    end;

    [Test]
    procedure Duration_Assign_Large()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('D := Dur19 / 2; V := D', Run(53));
        Observer.Observe('D := Dur19 / 100000; V := D', Run(54));
        Observer.Observe('D := DurE18 / 10000; V := D', Run(55));
        Observer.Observe('D := Dur19 div 100000; V := D', Run(56));
        Observer.Observe('Big := Dur19 div 100000; V := Big', Run(57));
        Observer.Observe('Big := Dur19 mod 100000; V := Big', Run(58));
        Observer.Expect('D := Dur19 / 2; V := D', 'Duration,|FMT Arithmetic operation resulted in an overflow. | AL:Overflow');
        Observer.Expect('D := Dur19 / 100000; V := D', 'ERR Overflow under conversion of Microsoft.Dynamics.Nav.Runtime.Decimal18 value 92233720368547.7581 to System.Int64. | ConversionCast');
        Observer.Expect('D := DurE18 / 10000; V := D', 'ERR Overflow under conversion of Microsoft.Dynamics.Nav.Runtime.Decimal18 value 99999999999999.9999 to System.Int64. | ConversionCast');
        Observer.Expect('D := Dur19 div 100000; V := D', 'Duration,|P1067519DT21H52M48.547S');
        Observer.Expect('Big := Dur19 div 100000; V := Big', 'BigInteger,|92233720368547');
        Observer.Expect('Big := Dur19 mod 100000; V := Big', 'BigInteger,|75807');
        Observer.Verify();
    end;

    local procedure Run(N: Integer): Text
    var
        V: Variant;
    begin
        B19 := 9223372036854775807L;
        Big := 4611686018427387905L;
        Dur19 := B19;
        DurH19 := Big;
        DurE18 := 999999999999999999L;
        DurL17 := 100000000000000000L;
        Dur2 := 2;
        NegDur19 := -B19;
        NegH19 := -Big;
        Dec2 := 2.5;
        Chr := 2;
        Byt := 2;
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
                begin
                    V := Dur19 div 2;
                end;
            2:
                begin
                    V := Dur19 mod 2;
                end;
            3:
                begin
                    V := DurH19 div 7;
                end;
            4:
                begin
                    V := DurH19 mod 7;
                end;
            5:
                begin
                    V := DurH19 div 1;
                end;
            6:
                begin
                    V := Dur19 div 2L;
                end;
            7:
                begin
                    V := Dur19 mod 2L;
                end;
            8:
                begin
                    V := B19 div Dur2;
                end;
            9:
                begin
                    V := B19 mod Dur2;
                end;
            10:
                begin
                    V := Dur19 div 2.0;
                end;
            11:
                begin
                    V := Dur19 mod 2.0;
                end;
            12:
                begin
                    V := DurH19 mod 7.0;
                end;
            13:
                begin
                    V := DurH19 div 1.0;
                end;
            14:
                begin
                    V := Dur19 div 100000.0;
                end;
            15:
                begin
                    V := Dur19 mod 100000.0;
                end;
            16:
                begin
                    V := Dur19 div Dur2;
                end;
            17:
                begin
                    V := Dur19 mod Dur2;
                end;
            18:
                begin
                    V := Dur19 div DurH19;
                end;
            19:
                begin
                    V := Dur19 mod DurH19;
                end;
            20:
                begin
                    V := DurH19 mod DurL17;
                end;
            21:
                begin
                    V := 2 div Dur19;
                end;
            22:
                begin
                    V := 2 mod Dur19;
                end;
            23:
                begin
                    V := Dec2 div Dur19;
                end;
            24:
                begin
                    V := Dec2 mod Dur19;
                end;
            25:
                begin
                    V := DurE18 div 7;
                end;
            26:
                begin
                    V := DurE18 mod 7;
                end;
            27:
                begin
                    V := DurE18 div 2.0;
                end;
            28:
                begin
                    V := DurE18 mod Dur2;
                end;
            29:
                begin
                    V := Dur19 div 100000;
                end;
            30:
                begin
                    V := Dur19 mod 100000;
                end;
            31:
                begin
                    V := NegDur19 div 2;
                end;
            32:
                begin
                    V := NegDur19 mod 7;
                end;
            33:
                begin
                    V := NegDur19 mod 7.0;
                end;
            34:
                begin
                    V := NegDur19 div Dur2;
                end;
            35:
                begin
                    V := NegDur19 / 2;
                end;
            36:
                begin
                    V := NegH19 / 1;
                end;
            37:
                begin
                    V := Dur19 / -2;
                end;
            38:
                begin
                    V := Dur19 / -2.0;
                end;
            39:
                begin
                    V := Dur19 / Dur19;
                end;
            40:
                begin
                    V := 90000 / DurH19;
                end;
            41:
                begin
                    V := DurH19 / Dur19;
                end;
            42:
                begin
                    V := Dec2 / DurH19;
                end;
            43:
                begin
                    V := DurH19 / 100000;
                end;
            44:
                begin
                    V := DurH19 / Chr;
                end;
            45:
                begin
                    V := DurH19 / Byt;
                end;
            46:
                begin
                    D := 90000; D /= 4; V := D;
                end;
            47:
                begin
                    D := 90000; D /= 7; V := D;
                end;
            48:
                begin
                    D := 90000; D /= 2.0; V := D;
                end;
            49:
                begin
                    D := 90000; D /= Dur2; V := D;
                end;
            50:
                begin
                    D := Dur19; D /= 2; V := D;
                end;
            51:
                begin
                    D := Dur19; D /= 100000; V := D;
                end;
            52:
                begin
                    D := DurE18; D /= 10000; V := D;
                end;
            53:
                begin
                    D := Dur19 / 2; V := D;
                end;
            54:
                begin
                    D := Dur19 / 100000; V := D;
                end;
            55:
                begin
                    D := DurE18 / 10000; V := D;
                end;
            56:
                begin
                    D := Dur19 div 100000; V := D;
                end;
            57:
                begin
                    Big := Dur19 div 100000; V := Big;
                end;
            58:
                begin
                    Big := Dur19 mod 100000; V := Big;
                end;
        end;
    end;
}
