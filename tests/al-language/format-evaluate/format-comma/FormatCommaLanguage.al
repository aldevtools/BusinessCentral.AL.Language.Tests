// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-format-property
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160)
// Probe: written against BC 27.5, 28.5 and 29.0 (al-runner issues 10006 and 10007). The same <Comma,x> cells under GlobalLanguage 1031 (de-DE) and
// 1036 (fr-FR): the character after <Comma,> replaces the decimal separator of the language, so the output does not depend on the language.
// All three versions agree.

codeunit 74384 "FC Comma Language"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [TryFunction]
    local procedure TryFormat(Value: Variant; Fmt: Text; var Result: Text)
    begin
        Result := Format(Value, 0, Fmt);
    end;

    local procedure Run(var Observer: Codeunit "Probe Observer"; Value: Variant; Fmt: Text)
    var
        Result: Text;
    begin
        ClearLastError();
        if TryFormat(Value, Fmt, Result) then
            Observer.Observe(Fmt, Result)
        else
            Observer.Observe(Fmt, 'err:' + GetLastErrorCode());
    end;

    [Test]
    procedure Decimal_Pos_Lang1031()
    var
        Observer: Codeunit "Probe Observer";
        V: Variant;
        Lang: Integer;
        Dec: Decimal;
    begin
        Lang := GlobalLanguage();
        GlobalLanguage(1031);
        Dec := 1234.5678;
        V := Dec;
        Run(Observer, V, '<Precision,2:3><Sign><Integer><Decimals><Comma,.>');
        Run(Observer, V, '<Precision,2:3><Sign><Integer><Decimals><Comma,,>');
        Run(Observer, V, '<Precision,2:3><Sign><Integer><Decimals><Comma, >');
        Run(Observer, V, '<Precision,2:3><Sign><Integer><Decimals><Comma,x>');
        Run(Observer, V, '<Precision,2:3><Sign><Integer><Decimals><Comma,;>');
        Run(Observer, V, '<Precision,2:3><Sign><Integer><Decimals><Comma>');
        Run(Observer, V, '<Precision,2:3><Sign><Integer><Decimals>');
        GlobalLanguage(Lang);
        Observer.Expect('<Precision,2:3><Sign><Integer><Decimals><Comma,.>', '1234.568');
        Observer.Expect('<Precision,2:3><Sign><Integer><Decimals><Comma,,>', '1234,568');
        Observer.Expect('<Precision,2:3><Sign><Integer><Decimals><Comma, >', '1234 568');
        Observer.Expect('<Precision,2:3><Sign><Integer><Decimals><Comma,x>', '1234x568');
        Observer.Expect('<Precision,2:3><Sign><Integer><Decimals><Comma,;>', '1234;568');
        Observer.Expect('<Precision,2:3><Sign><Integer><Decimals><Comma>', 'err:InvalidFormatString');
        Observer.Expect('<Precision,2:3><Sign><Integer><Decimals>', '1234.568');
        Observer.Verify();
    end;

    [Test]
    procedure Decimal_Neg_Lang1031()
    var
        Observer: Codeunit "Probe Observer";
        V: Variant;
        Lang: Integer;
        Dec: Decimal;
    begin
        Lang := GlobalLanguage();
        GlobalLanguage(1031);
        Dec := -1234.5678;
        V := Dec;
        Run(Observer, V, '<Precision,2:3><Sign><Integer><Decimals><Comma,.>');
        Run(Observer, V, '<Precision,2:3><Sign><Integer><Decimals><Comma,,>');
        Run(Observer, V, '<Precision,2:3><Sign><Integer><Decimals><Comma, >');
        Run(Observer, V, '<Precision,2:3><Sign><Integer><Decimals><Comma,x>');
        Run(Observer, V, '<Precision,2:3><Sign><Integer><Decimals><Comma,;>');
        Run(Observer, V, '<Precision,2:3><Sign><Integer><Decimals><Comma>');
        Run(Observer, V, '<Precision,2:3><Sign><Integer><Decimals>');
        GlobalLanguage(Lang);
        Observer.Expect('<Precision,2:3><Sign><Integer><Decimals><Comma,.>', '-1234.568');
        Observer.Expect('<Precision,2:3><Sign><Integer><Decimals><Comma,,>', '-1234,568');
        Observer.Expect('<Precision,2:3><Sign><Integer><Decimals><Comma, >', '-1234 568');
        Observer.Expect('<Precision,2:3><Sign><Integer><Decimals><Comma,x>', '-1234x568');
        Observer.Expect('<Precision,2:3><Sign><Integer><Decimals><Comma,;>', '-1234;568');
        Observer.Expect('<Precision,2:3><Sign><Integer><Decimals><Comma>', 'err:InvalidFormatString');
        Observer.Expect('<Precision,2:3><Sign><Integer><Decimals>', '-1234.568');
        Observer.Verify();
    end;

    [Test]
    procedure Decimal_Whole_Lang1031()
    var
        Observer: Codeunit "Probe Observer";
        V: Variant;
        Lang: Integer;
        Dec: Decimal;
    begin
        Lang := GlobalLanguage();
        GlobalLanguage(1031);
        Dec := 5;
        V := Dec;
        Run(Observer, V, '<Precision,2:3><Sign><Integer><Decimals><Comma,.>');
        Run(Observer, V, '<Precision,2:3><Sign><Integer><Decimals><Comma,,>');
        Run(Observer, V, '<Precision,2:3><Sign><Integer><Decimals><Comma, >');
        Run(Observer, V, '<Precision,2:3><Sign><Integer><Decimals><Comma,x>');
        Run(Observer, V, '<Precision,2:3><Sign><Integer><Decimals><Comma,;>');
        Run(Observer, V, '<Precision,2:3><Sign><Integer><Decimals><Comma>');
        Run(Observer, V, '<Precision,2:3><Sign><Integer><Decimals>');
        GlobalLanguage(Lang);
        Observer.Expect('<Precision,2:3><Sign><Integer><Decimals><Comma,.>', '5.00');
        Observer.Expect('<Precision,2:3><Sign><Integer><Decimals><Comma,,>', '5,00');
        Observer.Expect('<Precision,2:3><Sign><Integer><Decimals><Comma, >', '5 00');
        Observer.Expect('<Precision,2:3><Sign><Integer><Decimals><Comma,x>', '5x00');
        Observer.Expect('<Precision,2:3><Sign><Integer><Decimals><Comma,;>', '5;00');
        Observer.Expect('<Precision,2:3><Sign><Integer><Decimals><Comma>', 'err:InvalidFormatString');
        Observer.Expect('<Precision,2:3><Sign><Integer><Decimals>', '5.00');
        Observer.Verify();
    end;

    [Test]
    procedure Integer_Lang1031()
    var
        Observer: Codeunit "Probe Observer";
        V: Variant;
        Lang: Integer;
        Int: Integer;
    begin
        Lang := GlobalLanguage();
        GlobalLanguage(1031);
        Int := -1234;
        V := Int;
        Run(Observer, V, '<Precision,2:3><Sign><Integer><Decimals><Comma,.>');
        Run(Observer, V, '<Precision,2:3><Sign><Integer><Decimals><Comma,,>');
        Run(Observer, V, '<Precision,2:3><Sign><Integer><Decimals><Comma, >');
        Run(Observer, V, '<Precision,2:3><Sign><Integer><Decimals><Comma,x>');
        Run(Observer, V, '<Precision,2:3><Sign><Integer><Decimals><Comma,;>');
        Run(Observer, V, '<Precision,2:3><Sign><Integer><Decimals><Comma>');
        Run(Observer, V, '<Precision,2:3><Sign><Integer><Decimals>');
        GlobalLanguage(Lang);
        Observer.Expect('<Precision,2:3><Sign><Integer><Decimals><Comma,.>', 'err:InvalidFormatString');
        Observer.Expect('<Precision,2:3><Sign><Integer><Decimals><Comma,,>', 'err:InvalidFormatString');
        Observer.Expect('<Precision,2:3><Sign><Integer><Decimals><Comma, >', 'err:InvalidFormatString');
        Observer.Expect('<Precision,2:3><Sign><Integer><Decimals><Comma,x>', 'err:InvalidFormatString');
        Observer.Expect('<Precision,2:3><Sign><Integer><Decimals><Comma,;>', 'err:InvalidFormatString');
        Observer.Expect('<Precision,2:3><Sign><Integer><Decimals><Comma>', 'err:InvalidFormatString');
        Observer.Expect('<Precision,2:3><Sign><Integer><Decimals>', 'err:InvalidFormatString');
        Observer.Verify();
    end;

    [Test]
    procedure BigInteger_Lang1031()
    var
        Observer: Codeunit "Probe Observer";
        V: Variant;
        Lang: Integer;
        Big: BigInteger;
    begin
        Lang := GlobalLanguage();
        GlobalLanguage(1031);
        Big := 1234;
        V := Big;
        Run(Observer, V, '<Precision,2:3><Sign><Integer><Decimals><Comma,.>');
        Run(Observer, V, '<Precision,2:3><Sign><Integer><Decimals><Comma,,>');
        Run(Observer, V, '<Precision,2:3><Sign><Integer><Decimals><Comma, >');
        Run(Observer, V, '<Precision,2:3><Sign><Integer><Decimals><Comma,x>');
        Run(Observer, V, '<Precision,2:3><Sign><Integer><Decimals><Comma,;>');
        Run(Observer, V, '<Precision,2:3><Sign><Integer><Decimals><Comma>');
        Run(Observer, V, '<Precision,2:3><Sign><Integer><Decimals>');
        GlobalLanguage(Lang);
        Observer.Expect('<Precision,2:3><Sign><Integer><Decimals><Comma,.>', 'err:InvalidFormatString');
        Observer.Expect('<Precision,2:3><Sign><Integer><Decimals><Comma,,>', 'err:InvalidFormatString');
        Observer.Expect('<Precision,2:3><Sign><Integer><Decimals><Comma, >', 'err:InvalidFormatString');
        Observer.Expect('<Precision,2:3><Sign><Integer><Decimals><Comma,x>', 'err:InvalidFormatString');
        Observer.Expect('<Precision,2:3><Sign><Integer><Decimals><Comma,;>', 'err:InvalidFormatString');
        Observer.Expect('<Precision,2:3><Sign><Integer><Decimals><Comma>', 'err:InvalidFormatString');
        Observer.Expect('<Precision,2:3><Sign><Integer><Decimals>', 'err:InvalidFormatString');
        Observer.Verify();
    end;

    [Test]
    procedure Date_Lang1031()
    var
        Observer: Codeunit "Probe Observer";
        V: Variant;
        Lang: Integer;
        Dat: Date;
    begin
        Lang := GlobalLanguage();
        GlobalLanguage(1031);
        Dat := DMY2Date(5, 3, 2024);
        V := Dat;
        Run(Observer, V, '<Year4>-<Month,2>-<Day,2><Comma,.>');
        Run(Observer, V, '<Year4>-<Month,2>-<Day,2><Comma,,>');
        Run(Observer, V, '<Year4>-<Month,2>-<Day,2><Comma, >');
        Run(Observer, V, '<Year4>-<Month,2>-<Day,2><Comma,x>');
        Run(Observer, V, '<Year4>-<Month,2>-<Day,2><Comma,;>');
        Run(Observer, V, '<Year4>-<Month,2>-<Day,2><Comma>');
        Run(Observer, V, '<Year4>-<Month,2>-<Day,2>');
        Run(Observer, V, '<Standard Format,0><Comma,.>');
        GlobalLanguage(Lang);
        Observer.Expect('<Year4>-<Month,2>-<Day,2><Comma,.>', '2024-03-05');
        Observer.Expect('<Year4>-<Month,2>-<Day,2><Comma,,>', '2024-03-05');
        Observer.Expect('<Year4>-<Month,2>-<Day,2><Comma, >', '2024-03-05');
        Observer.Expect('<Year4>-<Month,2>-<Day,2><Comma,x>', '2024-03-05');
        Observer.Expect('<Year4>-<Month,2>-<Day,2><Comma,;>', '2024-03-05');
        Observer.Expect('<Year4>-<Month,2>-<Day,2><Comma>', 'err:InvalidFormatString');
        Observer.Expect('<Year4>-<Month,2>-<Day,2>', '2024-03-05');
        Observer.Expect('<Standard Format,0><Comma,.>', '03/05/24');
        Observer.Verify();
    end;

    [Test]
    procedure Time_Lang1031()
    var
        Observer: Codeunit "Probe Observer";
        V: Variant;
        Lang: Integer;
        Tim: Time;
    begin
        Lang := GlobalLanguage();
        GlobalLanguage(1031);
        Tim := 143059.123T;
        V := Tim;
        Run(Observer, V, '<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Second dec.><Comma,.>');
        Run(Observer, V, '<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Second dec.><Comma,,>');
        Run(Observer, V, '<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Second dec.><Comma, >');
        Run(Observer, V, '<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Second dec.><Comma,x>');
        Run(Observer, V, '<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Second dec.><Comma,;>');
        Run(Observer, V, '<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Second dec.><Comma>');
        Run(Observer, V, '<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Second dec.>');
        GlobalLanguage(Lang);
        Observer.Expect('<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Second dec.><Comma,.>', '14:30:59.123');
        Observer.Expect('<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Second dec.><Comma,,>', '14:30:59,123');
        Observer.Expect('<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Second dec.><Comma, >', '14:30:59 123');
        Observer.Expect('<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Second dec.><Comma,x>', '14:30:59x123');
        Observer.Expect('<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Second dec.><Comma,;>', '14:30:59;123');
        Observer.Expect('<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Second dec.><Comma>', 'err:InvalidFormatString');
        Observer.Expect('<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Second dec.>', '14:30:59.123');
        Observer.Verify();
    end;

    [Test]
    procedure DateTime_Lang1031()
    var
        Observer: Codeunit "Probe Observer";
        V: Variant;
        Lang: Integer;
        Dtm: DateTime;
    begin
        Lang := GlobalLanguage();
        GlobalLanguage(1031);
        Dtm := CreateDateTime(DMY2Date(5, 3, 2024), 143059.123T);
        V := Dtm;
        Run(Observer, V, '<Year4>-<Month,2>-<Day,2>T<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Second dec.><Comma,.>');
        Run(Observer, V, '<Year4>-<Month,2>-<Day,2>T<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Second dec.><Comma,,>');
        Run(Observer, V, '<Year4>-<Month,2>-<Day,2>T<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Second dec.><Comma, >');
        Run(Observer, V, '<Year4>-<Month,2>-<Day,2>T<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Second dec.><Comma,x>');
        Run(Observer, V, '<Year4>-<Month,2>-<Day,2>T<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Second dec.><Comma,;>');
        Run(Observer, V, '<Year4>-<Month,2>-<Day,2>T<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Second dec.><Comma>');
        Run(Observer, V, '<Year4>-<Month,2>-<Day,2>T<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Second dec.><Comma,.>Z');
        Run(Observer, V, '<Year4>-<Month,2>-<Day,2>T<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Second dec.>');
        GlobalLanguage(Lang);
        Observer.Expect('<Year4>-<Month,2>-<Day,2>T<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Second dec.><Comma,.>', '2024-03-05T14:30:59.123');
        Observer.Expect('<Year4>-<Month,2>-<Day,2>T<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Second dec.><Comma,,>', '2024-03-05T14:30:59,123');
        Observer.Expect('<Year4>-<Month,2>-<Day,2>T<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Second dec.><Comma, >', '2024-03-05T14:30:59 123');
        Observer.Expect('<Year4>-<Month,2>-<Day,2>T<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Second dec.><Comma,x>', '2024-03-05T14:30:59x123');
        Observer.Expect('<Year4>-<Month,2>-<Day,2>T<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Second dec.><Comma,;>', '2024-03-05T14:30:59;123');
        Observer.Expect('<Year4>-<Month,2>-<Day,2>T<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Second dec.><Comma>', 'err:InvalidFormatString');
        Observer.Expect('<Year4>-<Month,2>-<Day,2>T<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Second dec.><Comma,.>Z', '2024-03-05T14:30:59.123Z');
        Observer.Expect('<Year4>-<Month,2>-<Day,2>T<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Second dec.>', '2024-03-05T14:30:59.123');
        Observer.Verify();
    end;

    [Test]
    procedure Decimal_Pos_Lang1036()
    var
        Observer: Codeunit "Probe Observer";
        V: Variant;
        Lang: Integer;
        Dec: Decimal;
    begin
        Lang := GlobalLanguage();
        GlobalLanguage(1036);
        Dec := 1234.5678;
        V := Dec;
        Run(Observer, V, '<Precision,2:3><Sign><Integer><Decimals><Comma,.>');
        Run(Observer, V, '<Precision,2:3><Sign><Integer><Decimals><Comma,,>');
        Run(Observer, V, '<Precision,2:3><Sign><Integer><Decimals><Comma, >');
        Run(Observer, V, '<Precision,2:3><Sign><Integer><Decimals><Comma,x>');
        Run(Observer, V, '<Precision,2:3><Sign><Integer><Decimals><Comma,;>');
        Run(Observer, V, '<Precision,2:3><Sign><Integer><Decimals><Comma>');
        Run(Observer, V, '<Precision,2:3><Sign><Integer><Decimals>');
        GlobalLanguage(Lang);
        Observer.Expect('<Precision,2:3><Sign><Integer><Decimals><Comma,.>', '1234.568');
        Observer.Expect('<Precision,2:3><Sign><Integer><Decimals><Comma,,>', '1234,568');
        Observer.Expect('<Precision,2:3><Sign><Integer><Decimals><Comma, >', '1234 568');
        Observer.Expect('<Precision,2:3><Sign><Integer><Decimals><Comma,x>', '1234x568');
        Observer.Expect('<Precision,2:3><Sign><Integer><Decimals><Comma,;>', '1234;568');
        Observer.Expect('<Precision,2:3><Sign><Integer><Decimals><Comma>', 'err:InvalidFormatString');
        Observer.Expect('<Precision,2:3><Sign><Integer><Decimals>', '1234.568');
        Observer.Verify();
    end;

    [Test]
    procedure Decimal_Neg_Lang1036()
    var
        Observer: Codeunit "Probe Observer";
        V: Variant;
        Lang: Integer;
        Dec: Decimal;
    begin
        Lang := GlobalLanguage();
        GlobalLanguage(1036);
        Dec := -1234.5678;
        V := Dec;
        Run(Observer, V, '<Precision,2:3><Sign><Integer><Decimals><Comma,.>');
        Run(Observer, V, '<Precision,2:3><Sign><Integer><Decimals><Comma,,>');
        Run(Observer, V, '<Precision,2:3><Sign><Integer><Decimals><Comma, >');
        Run(Observer, V, '<Precision,2:3><Sign><Integer><Decimals><Comma,x>');
        Run(Observer, V, '<Precision,2:3><Sign><Integer><Decimals><Comma,;>');
        Run(Observer, V, '<Precision,2:3><Sign><Integer><Decimals><Comma>');
        Run(Observer, V, '<Precision,2:3><Sign><Integer><Decimals>');
        GlobalLanguage(Lang);
        Observer.Expect('<Precision,2:3><Sign><Integer><Decimals><Comma,.>', '-1234.568');
        Observer.Expect('<Precision,2:3><Sign><Integer><Decimals><Comma,,>', '-1234,568');
        Observer.Expect('<Precision,2:3><Sign><Integer><Decimals><Comma, >', '-1234 568');
        Observer.Expect('<Precision,2:3><Sign><Integer><Decimals><Comma,x>', '-1234x568');
        Observer.Expect('<Precision,2:3><Sign><Integer><Decimals><Comma,;>', '-1234;568');
        Observer.Expect('<Precision,2:3><Sign><Integer><Decimals><Comma>', 'err:InvalidFormatString');
        Observer.Expect('<Precision,2:3><Sign><Integer><Decimals>', '-1234.568');
        Observer.Verify();
    end;

    [Test]
    procedure Decimal_Whole_Lang1036()
    var
        Observer: Codeunit "Probe Observer";
        V: Variant;
        Lang: Integer;
        Dec: Decimal;
    begin
        Lang := GlobalLanguage();
        GlobalLanguage(1036);
        Dec := 5;
        V := Dec;
        Run(Observer, V, '<Precision,2:3><Sign><Integer><Decimals><Comma,.>');
        Run(Observer, V, '<Precision,2:3><Sign><Integer><Decimals><Comma,,>');
        Run(Observer, V, '<Precision,2:3><Sign><Integer><Decimals><Comma, >');
        Run(Observer, V, '<Precision,2:3><Sign><Integer><Decimals><Comma,x>');
        Run(Observer, V, '<Precision,2:3><Sign><Integer><Decimals><Comma,;>');
        Run(Observer, V, '<Precision,2:3><Sign><Integer><Decimals><Comma>');
        Run(Observer, V, '<Precision,2:3><Sign><Integer><Decimals>');
        GlobalLanguage(Lang);
        Observer.Expect('<Precision,2:3><Sign><Integer><Decimals><Comma,.>', '5.00');
        Observer.Expect('<Precision,2:3><Sign><Integer><Decimals><Comma,,>', '5,00');
        Observer.Expect('<Precision,2:3><Sign><Integer><Decimals><Comma, >', '5 00');
        Observer.Expect('<Precision,2:3><Sign><Integer><Decimals><Comma,x>', '5x00');
        Observer.Expect('<Precision,2:3><Sign><Integer><Decimals><Comma,;>', '5;00');
        Observer.Expect('<Precision,2:3><Sign><Integer><Decimals><Comma>', 'err:InvalidFormatString');
        Observer.Expect('<Precision,2:3><Sign><Integer><Decimals>', '5.00');
        Observer.Verify();
    end;

    [Test]
    procedure Integer_Lang1036()
    var
        Observer: Codeunit "Probe Observer";
        V: Variant;
        Lang: Integer;
        Int: Integer;
    begin
        Lang := GlobalLanguage();
        GlobalLanguage(1036);
        Int := -1234;
        V := Int;
        Run(Observer, V, '<Precision,2:3><Sign><Integer><Decimals><Comma,.>');
        Run(Observer, V, '<Precision,2:3><Sign><Integer><Decimals><Comma,,>');
        Run(Observer, V, '<Precision,2:3><Sign><Integer><Decimals><Comma, >');
        Run(Observer, V, '<Precision,2:3><Sign><Integer><Decimals><Comma,x>');
        Run(Observer, V, '<Precision,2:3><Sign><Integer><Decimals><Comma,;>');
        Run(Observer, V, '<Precision,2:3><Sign><Integer><Decimals><Comma>');
        Run(Observer, V, '<Precision,2:3><Sign><Integer><Decimals>');
        GlobalLanguage(Lang);
        Observer.Expect('<Precision,2:3><Sign><Integer><Decimals><Comma,.>', 'err:InvalidFormatString');
        Observer.Expect('<Precision,2:3><Sign><Integer><Decimals><Comma,,>', 'err:InvalidFormatString');
        Observer.Expect('<Precision,2:3><Sign><Integer><Decimals><Comma, >', 'err:InvalidFormatString');
        Observer.Expect('<Precision,2:3><Sign><Integer><Decimals><Comma,x>', 'err:InvalidFormatString');
        Observer.Expect('<Precision,2:3><Sign><Integer><Decimals><Comma,;>', 'err:InvalidFormatString');
        Observer.Expect('<Precision,2:3><Sign><Integer><Decimals><Comma>', 'err:InvalidFormatString');
        Observer.Expect('<Precision,2:3><Sign><Integer><Decimals>', 'err:InvalidFormatString');
        Observer.Verify();
    end;

    [Test]
    procedure BigInteger_Lang1036()
    var
        Observer: Codeunit "Probe Observer";
        V: Variant;
        Lang: Integer;
        Big: BigInteger;
    begin
        Lang := GlobalLanguage();
        GlobalLanguage(1036);
        Big := 1234;
        V := Big;
        Run(Observer, V, '<Precision,2:3><Sign><Integer><Decimals><Comma,.>');
        Run(Observer, V, '<Precision,2:3><Sign><Integer><Decimals><Comma,,>');
        Run(Observer, V, '<Precision,2:3><Sign><Integer><Decimals><Comma, >');
        Run(Observer, V, '<Precision,2:3><Sign><Integer><Decimals><Comma,x>');
        Run(Observer, V, '<Precision,2:3><Sign><Integer><Decimals><Comma,;>');
        Run(Observer, V, '<Precision,2:3><Sign><Integer><Decimals><Comma>');
        Run(Observer, V, '<Precision,2:3><Sign><Integer><Decimals>');
        GlobalLanguage(Lang);
        Observer.Expect('<Precision,2:3><Sign><Integer><Decimals><Comma,.>', 'err:InvalidFormatString');
        Observer.Expect('<Precision,2:3><Sign><Integer><Decimals><Comma,,>', 'err:InvalidFormatString');
        Observer.Expect('<Precision,2:3><Sign><Integer><Decimals><Comma, >', 'err:InvalidFormatString');
        Observer.Expect('<Precision,2:3><Sign><Integer><Decimals><Comma,x>', 'err:InvalidFormatString');
        Observer.Expect('<Precision,2:3><Sign><Integer><Decimals><Comma,;>', 'err:InvalidFormatString');
        Observer.Expect('<Precision,2:3><Sign><Integer><Decimals><Comma>', 'err:InvalidFormatString');
        Observer.Expect('<Precision,2:3><Sign><Integer><Decimals>', 'err:InvalidFormatString');
        Observer.Verify();
    end;

    [Test]
    procedure Date_Lang1036()
    var
        Observer: Codeunit "Probe Observer";
        V: Variant;
        Lang: Integer;
        Dat: Date;
    begin
        Lang := GlobalLanguage();
        GlobalLanguage(1036);
        Dat := DMY2Date(5, 3, 2024);
        V := Dat;
        Run(Observer, V, '<Year4>-<Month,2>-<Day,2><Comma,.>');
        Run(Observer, V, '<Year4>-<Month,2>-<Day,2><Comma,,>');
        Run(Observer, V, '<Year4>-<Month,2>-<Day,2><Comma, >');
        Run(Observer, V, '<Year4>-<Month,2>-<Day,2><Comma,x>');
        Run(Observer, V, '<Year4>-<Month,2>-<Day,2><Comma,;>');
        Run(Observer, V, '<Year4>-<Month,2>-<Day,2><Comma>');
        Run(Observer, V, '<Year4>-<Month,2>-<Day,2>');
        Run(Observer, V, '<Standard Format,0><Comma,.>');
        GlobalLanguage(Lang);
        Observer.Expect('<Year4>-<Month,2>-<Day,2><Comma,.>', '2024-03-05');
        Observer.Expect('<Year4>-<Month,2>-<Day,2><Comma,,>', '2024-03-05');
        Observer.Expect('<Year4>-<Month,2>-<Day,2><Comma, >', '2024-03-05');
        Observer.Expect('<Year4>-<Month,2>-<Day,2><Comma,x>', '2024-03-05');
        Observer.Expect('<Year4>-<Month,2>-<Day,2><Comma,;>', '2024-03-05');
        Observer.Expect('<Year4>-<Month,2>-<Day,2><Comma>', 'err:InvalidFormatString');
        Observer.Expect('<Year4>-<Month,2>-<Day,2>', '2024-03-05');
        Observer.Expect('<Standard Format,0><Comma,.>', '03/05/24');
        Observer.Verify();
    end;

    [Test]
    procedure Time_Lang1036()
    var
        Observer: Codeunit "Probe Observer";
        V: Variant;
        Lang: Integer;
        Tim: Time;
    begin
        Lang := GlobalLanguage();
        GlobalLanguage(1036);
        Tim := 143059.123T;
        V := Tim;
        Run(Observer, V, '<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Second dec.><Comma,.>');
        Run(Observer, V, '<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Second dec.><Comma,,>');
        Run(Observer, V, '<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Second dec.><Comma, >');
        Run(Observer, V, '<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Second dec.><Comma,x>');
        Run(Observer, V, '<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Second dec.><Comma,;>');
        Run(Observer, V, '<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Second dec.><Comma>');
        Run(Observer, V, '<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Second dec.>');
        GlobalLanguage(Lang);
        Observer.Expect('<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Second dec.><Comma,.>', '14:30:59.123');
        Observer.Expect('<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Second dec.><Comma,,>', '14:30:59,123');
        Observer.Expect('<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Second dec.><Comma, >', '14:30:59 123');
        Observer.Expect('<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Second dec.><Comma,x>', '14:30:59x123');
        Observer.Expect('<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Second dec.><Comma,;>', '14:30:59;123');
        Observer.Expect('<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Second dec.><Comma>', 'err:InvalidFormatString');
        Observer.Expect('<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Second dec.>', '14:30:59.123');
        Observer.Verify();
    end;

    [Test]
    procedure DateTime_Lang1036()
    var
        Observer: Codeunit "Probe Observer";
        V: Variant;
        Lang: Integer;
        Dtm: DateTime;
    begin
        Lang := GlobalLanguage();
        GlobalLanguage(1036);
        Dtm := CreateDateTime(DMY2Date(5, 3, 2024), 143059.123T);
        V := Dtm;
        Run(Observer, V, '<Year4>-<Month,2>-<Day,2>T<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Second dec.><Comma,.>');
        Run(Observer, V, '<Year4>-<Month,2>-<Day,2>T<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Second dec.><Comma,,>');
        Run(Observer, V, '<Year4>-<Month,2>-<Day,2>T<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Second dec.><Comma, >');
        Run(Observer, V, '<Year4>-<Month,2>-<Day,2>T<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Second dec.><Comma,x>');
        Run(Observer, V, '<Year4>-<Month,2>-<Day,2>T<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Second dec.><Comma,;>');
        Run(Observer, V, '<Year4>-<Month,2>-<Day,2>T<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Second dec.><Comma>');
        Run(Observer, V, '<Year4>-<Month,2>-<Day,2>T<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Second dec.><Comma,.>Z');
        Run(Observer, V, '<Year4>-<Month,2>-<Day,2>T<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Second dec.>');
        GlobalLanguage(Lang);
        Observer.Expect('<Year4>-<Month,2>-<Day,2>T<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Second dec.><Comma,.>', '2024-03-05T14:30:59.123');
        Observer.Expect('<Year4>-<Month,2>-<Day,2>T<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Second dec.><Comma,,>', '2024-03-05T14:30:59,123');
        Observer.Expect('<Year4>-<Month,2>-<Day,2>T<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Second dec.><Comma, >', '2024-03-05T14:30:59 123');
        Observer.Expect('<Year4>-<Month,2>-<Day,2>T<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Second dec.><Comma,x>', '2024-03-05T14:30:59x123');
        Observer.Expect('<Year4>-<Month,2>-<Day,2>T<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Second dec.><Comma,;>', '2024-03-05T14:30:59;123');
        Observer.Expect('<Year4>-<Month,2>-<Day,2>T<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Second dec.><Comma>', 'err:InvalidFormatString');
        Observer.Expect('<Year4>-<Month,2>-<Day,2>T<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Second dec.><Comma,.>Z', '2024-03-05T14:30:59.123Z');
        Observer.Expect('<Year4>-<Month,2>-<Day,2>T<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Second dec.>', '2024-03-05T14:30:59.123');
        Observer.Verify();
    end;
}
