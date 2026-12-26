// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-format-property
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160)
// Probe: written against BC 27.5, 28.5 and 29.0 (al-runner issue 10007). Format(Decimal, 0, '...<Comma,x>') for 1234.5678, a negative, zero,
// a whole number, 0.5, a value that rounds up, a tiny value and a large one. <Comma,x> puts the character x where the decimal point is:
// '.', ',', a space, a letter and ';' are all accepted, anywhere in the string (before, between and after other elements). A <Comma> without
// an argument, <Comma,..> and <Comma,> raise InvalidFormatString; two <Comma,..> elements: the last one wins. Also <Precision,A:B>,
// <Standard Format,0>, <Integer Thousand> and <Decimals,3> with <Comma,.>. All three versions agree.

codeunit 74380 "FC Comma Decimal"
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
    procedure Decimal_1234_5678_CommaA()
    var
        Observer: Codeunit "Probe Observer";
        V: Variant;
        Lang: Integer;
        Dec: Decimal;
    begin
        Lang := GlobalLanguage();
        GlobalLanguage(1033);
        Dec := 1234.5678;
        V := Dec;
        Run(Observer, V, '<Precision,2:3><Sign><Integer><Decimals><Comma,.>');
        Run(Observer, V, '<Precision,2:3><Sign><Integer><Decimals><Comma,,>');
        Run(Observer, V, '<Precision,2:3><Sign><Integer><Decimals><Comma, >');
        Run(Observer, V, '<Precision,2:3><Sign><Integer><Decimals><Comma,x>');
        Run(Observer, V, '<Precision,2:3><Sign><Integer><Decimals><Comma,;>');
        Run(Observer, V, '<Precision,2:3><Sign><Integer><Decimals><Comma>');
        Run(Observer, V, '<Comma,.><Precision,2:3><Sign><Integer><Decimals>');
        GlobalLanguage(Lang);
        Observer.Expect('<Precision,2:3><Sign><Integer><Decimals><Comma,.>', '1234.568');
        Observer.Expect('<Precision,2:3><Sign><Integer><Decimals><Comma,,>', '1234,568');
        Observer.Expect('<Precision,2:3><Sign><Integer><Decimals><Comma, >', '1234 568');
        Observer.Expect('<Precision,2:3><Sign><Integer><Decimals><Comma,x>', '1234x568');
        Observer.Expect('<Precision,2:3><Sign><Integer><Decimals><Comma,;>', '1234;568');
        Observer.Expect('<Precision,2:3><Sign><Integer><Decimals><Comma>', 'err:InvalidFormatString');
        Observer.Expect('<Comma,.><Precision,2:3><Sign><Integer><Decimals>', '1234.568');
        Observer.Verify();
    end;

    [Test]
    procedure Decimal_1234_5678_CommaB()
    var
        Observer: Codeunit "Probe Observer";
        V: Variant;
        Lang: Integer;
        Dec: Decimal;
    begin
        Lang := GlobalLanguage();
        GlobalLanguage(1033);
        Dec := 1234.5678;
        V := Dec;
        Run(Observer, V, '<Precision,2:3><Sign><Integer><Decimals><Comma,.>X');
        Run(Observer, V, '<Precision,2:3><Sign><Integer><Decimals><Comma,.><Comma,,>');
        Run(Observer, V, '<Precision,2:3><Sign><Integer><Decimals><Comma,..>');
        Run(Observer, V, '<Precision,2:3><Sign><Integer><Decimals><Comma,>');
        GlobalLanguage(Lang);
        Observer.Expect('<Precision,2:3><Sign><Integer><Decimals><Comma,.>X', '1234.568X');
        Observer.Expect('<Precision,2:3><Sign><Integer><Decimals><Comma,.><Comma,,>', '1234,568');
        Observer.Expect('<Precision,2:3><Sign><Integer><Decimals><Comma,..>', 'err:InvalidFormatString');
        Observer.Expect('<Precision,2:3><Sign><Integer><Decimals><Comma,>', 'err:InvalidFormatString');
        Observer.Verify();
    end;

    [Test]
    procedure Decimal_1234_5678_Pos1()
    var
        Observer: Codeunit "Probe Observer";
        V: Variant;
        Lang: Integer;
        Dec: Decimal;
    begin
        Lang := GlobalLanguage();
        GlobalLanguage(1033);
        Dec := 1234.5678;
        V := Dec;
        Run(Observer, V, '<Precision,2:3><Comma,.><Sign><Integer><Decimals>');
        Run(Observer, V, '<Precision,2:3><Sign><Comma,.><Integer><Decimals>');
        Run(Observer, V, '<Precision,2:3><Sign><Integer><Comma,.><Decimals>');
        Run(Observer, V, '<Precision,2:3><Sign><Integer><Comma,.>');
        Run(Observer, V, '<Precision,2:3><Comma,.>');
        Run(Observer, V, '<Precision,2:3><Standard Format,0><Comma,.>');
        Run(Observer, V, '<Precision,2:3><Sign><Integer Thousand><Decimals><Comma,.>');
        GlobalLanguage(Lang);
        Observer.Expect('<Precision,2:3><Comma,.><Sign><Integer><Decimals>', '1234.568');
        Observer.Expect('<Precision,2:3><Sign><Comma,.><Integer><Decimals>', '1234.568');
        Observer.Expect('<Precision,2:3><Sign><Integer><Comma,.><Decimals>', '1234.568');
        Observer.Expect('<Precision,2:3><Sign><Integer><Comma,.>', '1234');
        Observer.Expect('<Precision,2:3><Comma,.>', '');
        Observer.Expect('<Precision,2:3><Standard Format,0><Comma,.>', '1,234.568');
        Observer.Expect('<Precision,2:3><Sign><Integer Thousand><Decimals><Comma,.>', '1,234.568');
        Observer.Verify();
    end;

    [Test]
    procedure Decimal_1234_5678_Pos2()
    var
        Observer: Codeunit "Probe Observer";
        V: Variant;
        Lang: Integer;
        Dec: Decimal;
    begin
        Lang := GlobalLanguage();
        GlobalLanguage(1033);
        Dec := 1234.5678;
        V := Dec;
        Run(Observer, V, '<Precision,1:4><Sign><Integer><Decimals><Comma,.>');
        Run(Observer, V, '<Precision,0:0><Sign><Integer><Decimals><Comma,.>');
        Run(Observer, V, '<Sign><Integer><Decimals><Comma,.>');
        Run(Observer, V, '<Integer><Comma,.>');
        Run(Observer, V, '<Comma,.>');
        Run(Observer, V, '<Decimals><Comma,.>');
        Run(Observer, V, '<Sign><Integer><Decimals,3><Comma,.>');
        GlobalLanguage(Lang);
        Observer.Expect('<Precision,1:4><Sign><Integer><Decimals><Comma,.>', '1234.5678');
        Observer.Expect('<Precision,0:0><Sign><Integer><Decimals><Comma,.>', '1235');
        Observer.Expect('<Sign><Integer><Decimals><Comma,.>', '1234.5678');
        Observer.Expect('<Integer><Comma,.>', '1234');
        Observer.Expect('<Comma,.>', '');
        Observer.Expect('<Decimals><Comma,.>', '.5678');
        Observer.Expect('<Sign><Integer><Decimals,3><Comma,.>', '1234***');
        Observer.Verify();
    end;

    [Test]
    procedure Decimal_Neg1234_5678_CommaA()
    var
        Observer: Codeunit "Probe Observer";
        V: Variant;
        Lang: Integer;
        Dec: Decimal;
    begin
        Lang := GlobalLanguage();
        GlobalLanguage(1033);
        Dec := -1234.5678;
        V := Dec;
        Run(Observer, V, '<Precision,2:3><Sign><Integer><Decimals><Comma,.>');
        Run(Observer, V, '<Precision,2:3><Sign><Integer><Decimals><Comma,,>');
        Run(Observer, V, '<Precision,2:3><Sign><Integer><Decimals><Comma, >');
        Run(Observer, V, '<Precision,2:3><Sign><Integer><Decimals><Comma,x>');
        Run(Observer, V, '<Precision,2:3><Sign><Integer><Decimals><Comma,;>');
        Run(Observer, V, '<Precision,2:3><Sign><Integer><Decimals><Comma>');
        Run(Observer, V, '<Comma,.><Precision,2:3><Sign><Integer><Decimals>');
        GlobalLanguage(Lang);
        Observer.Expect('<Precision,2:3><Sign><Integer><Decimals><Comma,.>', '-1234.568');
        Observer.Expect('<Precision,2:3><Sign><Integer><Decimals><Comma,,>', '-1234,568');
        Observer.Expect('<Precision,2:3><Sign><Integer><Decimals><Comma, >', '-1234 568');
        Observer.Expect('<Precision,2:3><Sign><Integer><Decimals><Comma,x>', '-1234x568');
        Observer.Expect('<Precision,2:3><Sign><Integer><Decimals><Comma,;>', '-1234;568');
        Observer.Expect('<Precision,2:3><Sign><Integer><Decimals><Comma>', 'err:InvalidFormatString');
        Observer.Expect('<Comma,.><Precision,2:3><Sign><Integer><Decimals>', '-1234.568');
        Observer.Verify();
    end;

    [Test]
    procedure Decimal_Neg1234_5678_CommaB()
    var
        Observer: Codeunit "Probe Observer";
        V: Variant;
        Lang: Integer;
        Dec: Decimal;
    begin
        Lang := GlobalLanguage();
        GlobalLanguage(1033);
        Dec := -1234.5678;
        V := Dec;
        Run(Observer, V, '<Precision,2:3><Sign><Integer><Decimals><Comma,.>X');
        Run(Observer, V, '<Precision,2:3><Sign><Integer><Decimals><Comma,.><Comma,,>');
        Run(Observer, V, '<Precision,2:3><Sign><Integer><Decimals><Comma,..>');
        Run(Observer, V, '<Precision,2:3><Sign><Integer><Decimals><Comma,>');
        GlobalLanguage(Lang);
        Observer.Expect('<Precision,2:3><Sign><Integer><Decimals><Comma,.>X', '-1234.568X');
        Observer.Expect('<Precision,2:3><Sign><Integer><Decimals><Comma,.><Comma,,>', '-1234,568');
        Observer.Expect('<Precision,2:3><Sign><Integer><Decimals><Comma,..>', 'err:InvalidFormatString');
        Observer.Expect('<Precision,2:3><Sign><Integer><Decimals><Comma,>', 'err:InvalidFormatString');
        Observer.Verify();
    end;

    [Test]
    procedure Decimal_Neg1234_5678_Pos1()
    var
        Observer: Codeunit "Probe Observer";
        V: Variant;
        Lang: Integer;
        Dec: Decimal;
    begin
        Lang := GlobalLanguage();
        GlobalLanguage(1033);
        Dec := -1234.5678;
        V := Dec;
        Run(Observer, V, '<Precision,2:3><Comma,.><Sign><Integer><Decimals>');
        Run(Observer, V, '<Precision,2:3><Sign><Comma,.><Integer><Decimals>');
        Run(Observer, V, '<Precision,2:3><Sign><Integer><Comma,.><Decimals>');
        Run(Observer, V, '<Precision,2:3><Sign><Integer><Comma,.>');
        Run(Observer, V, '<Precision,2:3><Comma,.>');
        Run(Observer, V, '<Precision,2:3><Standard Format,0><Comma,.>');
        Run(Observer, V, '<Precision,2:3><Sign><Integer Thousand><Decimals><Comma,.>');
        GlobalLanguage(Lang);
        Observer.Expect('<Precision,2:3><Comma,.><Sign><Integer><Decimals>', '-1234.568');
        Observer.Expect('<Precision,2:3><Sign><Comma,.><Integer><Decimals>', '-1234.568');
        Observer.Expect('<Precision,2:3><Sign><Integer><Comma,.><Decimals>', '-1234.568');
        Observer.Expect('<Precision,2:3><Sign><Integer><Comma,.>', '-1234');
        Observer.Expect('<Precision,2:3><Comma,.>', '');
        Observer.Expect('<Precision,2:3><Standard Format,0><Comma,.>', '-1,234.568');
        Observer.Expect('<Precision,2:3><Sign><Integer Thousand><Decimals><Comma,.>', '-1,234.568');
        Observer.Verify();
    end;

    [Test]
    procedure Decimal_Neg1234_5678_Pos2()
    var
        Observer: Codeunit "Probe Observer";
        V: Variant;
        Lang: Integer;
        Dec: Decimal;
    begin
        Lang := GlobalLanguage();
        GlobalLanguage(1033);
        Dec := -1234.5678;
        V := Dec;
        Run(Observer, V, '<Precision,1:4><Sign><Integer><Decimals><Comma,.>');
        Run(Observer, V, '<Precision,0:0><Sign><Integer><Decimals><Comma,.>');
        Run(Observer, V, '<Sign><Integer><Decimals><Comma,.>');
        Run(Observer, V, '<Integer><Comma,.>');
        Run(Observer, V, '<Comma,.>');
        Run(Observer, V, '<Decimals><Comma,.>');
        Run(Observer, V, '<Sign><Integer><Decimals,3><Comma,.>');
        GlobalLanguage(Lang);
        Observer.Expect('<Precision,1:4><Sign><Integer><Decimals><Comma,.>', '-1234.5678');
        Observer.Expect('<Precision,0:0><Sign><Integer><Decimals><Comma,.>', '-1235');
        Observer.Expect('<Sign><Integer><Decimals><Comma,.>', '-1234.5678');
        Observer.Expect('<Integer><Comma,.>', '1234');
        Observer.Expect('<Comma,.>', '');
        Observer.Expect('<Decimals><Comma,.>', '.5678');
        Observer.Expect('<Sign><Integer><Decimals,3><Comma,.>', '-1234***');
        Observer.Verify();
    end;

    [Test]
    procedure Decimal_Zero_CommaA()
    var
        Observer: Codeunit "Probe Observer";
        V: Variant;
        Lang: Integer;
        Dec: Decimal;
    begin
        Lang := GlobalLanguage();
        GlobalLanguage(1033);
        Dec := 0;
        V := Dec;
        Run(Observer, V, '<Precision,2:3><Sign><Integer><Decimals><Comma,.>');
        Run(Observer, V, '<Precision,2:3><Sign><Integer><Decimals><Comma,,>');
        Run(Observer, V, '<Precision,2:3><Sign><Integer><Decimals><Comma, >');
        Run(Observer, V, '<Precision,2:3><Sign><Integer><Decimals><Comma,x>');
        Run(Observer, V, '<Precision,2:3><Sign><Integer><Decimals><Comma,;>');
        Run(Observer, V, '<Precision,2:3><Sign><Integer><Decimals><Comma>');
        Run(Observer, V, '<Comma,.><Precision,2:3><Sign><Integer><Decimals>');
        GlobalLanguage(Lang);
        Observer.Expect('<Precision,2:3><Sign><Integer><Decimals><Comma,.>', '0.00');
        Observer.Expect('<Precision,2:3><Sign><Integer><Decimals><Comma,,>', '0,00');
        Observer.Expect('<Precision,2:3><Sign><Integer><Decimals><Comma, >', '0 00');
        Observer.Expect('<Precision,2:3><Sign><Integer><Decimals><Comma,x>', '0x00');
        Observer.Expect('<Precision,2:3><Sign><Integer><Decimals><Comma,;>', '0;00');
        Observer.Expect('<Precision,2:3><Sign><Integer><Decimals><Comma>', 'err:InvalidFormatString');
        Observer.Expect('<Comma,.><Precision,2:3><Sign><Integer><Decimals>', '0.00');
        Observer.Verify();
    end;

    [Test]
    procedure Decimal_Zero_CommaB()
    var
        Observer: Codeunit "Probe Observer";
        V: Variant;
        Lang: Integer;
        Dec: Decimal;
    begin
        Lang := GlobalLanguage();
        GlobalLanguage(1033);
        Dec := 0;
        V := Dec;
        Run(Observer, V, '<Precision,2:3><Sign><Integer><Decimals><Comma,.>X');
        Run(Observer, V, '<Precision,2:3><Sign><Integer><Decimals><Comma,.><Comma,,>');
        Run(Observer, V, '<Precision,2:3><Sign><Integer><Decimals><Comma,..>');
        Run(Observer, V, '<Precision,2:3><Sign><Integer><Decimals><Comma,>');
        GlobalLanguage(Lang);
        Observer.Expect('<Precision,2:3><Sign><Integer><Decimals><Comma,.>X', '0.00X');
        Observer.Expect('<Precision,2:3><Sign><Integer><Decimals><Comma,.><Comma,,>', '0,00');
        Observer.Expect('<Precision,2:3><Sign><Integer><Decimals><Comma,..>', 'err:InvalidFormatString');
        Observer.Expect('<Precision,2:3><Sign><Integer><Decimals><Comma,>', 'err:InvalidFormatString');
        Observer.Verify();
    end;

    [Test]
    procedure Decimal_Zero_Pos1()
    var
        Observer: Codeunit "Probe Observer";
        V: Variant;
        Lang: Integer;
        Dec: Decimal;
    begin
        Lang := GlobalLanguage();
        GlobalLanguage(1033);
        Dec := 0;
        V := Dec;
        Run(Observer, V, '<Precision,2:3><Comma,.><Sign><Integer><Decimals>');
        Run(Observer, V, '<Precision,2:3><Sign><Comma,.><Integer><Decimals>');
        Run(Observer, V, '<Precision,2:3><Sign><Integer><Comma,.><Decimals>');
        Run(Observer, V, '<Precision,2:3><Sign><Integer><Comma,.>');
        Run(Observer, V, '<Precision,2:3><Comma,.>');
        Run(Observer, V, '<Precision,2:3><Standard Format,0><Comma,.>');
        Run(Observer, V, '<Precision,2:3><Sign><Integer Thousand><Decimals><Comma,.>');
        GlobalLanguage(Lang);
        Observer.Expect('<Precision,2:3><Comma,.><Sign><Integer><Decimals>', '0.00');
        Observer.Expect('<Precision,2:3><Sign><Comma,.><Integer><Decimals>', '0.00');
        Observer.Expect('<Precision,2:3><Sign><Integer><Comma,.><Decimals>', '0.00');
        Observer.Expect('<Precision,2:3><Sign><Integer><Comma,.>', '0');
        Observer.Expect('<Precision,2:3><Comma,.>', '');
        Observer.Expect('<Precision,2:3><Standard Format,0><Comma,.>', '0.00');
        Observer.Expect('<Precision,2:3><Sign><Integer Thousand><Decimals><Comma,.>', '0.00');
        Observer.Verify();
    end;

    [Test]
    procedure Decimal_Zero_Pos2()
    var
        Observer: Codeunit "Probe Observer";
        V: Variant;
        Lang: Integer;
        Dec: Decimal;
    begin
        Lang := GlobalLanguage();
        GlobalLanguage(1033);
        Dec := 0;
        V := Dec;
        Run(Observer, V, '<Precision,1:4><Sign><Integer><Decimals><Comma,.>');
        Run(Observer, V, '<Precision,0:0><Sign><Integer><Decimals><Comma,.>');
        Run(Observer, V, '<Sign><Integer><Decimals><Comma,.>');
        Run(Observer, V, '<Integer><Comma,.>');
        Run(Observer, V, '<Comma,.>');
        Run(Observer, V, '<Decimals><Comma,.>');
        Run(Observer, V, '<Sign><Integer><Decimals,3><Comma,.>');
        GlobalLanguage(Lang);
        Observer.Expect('<Precision,1:4><Sign><Integer><Decimals><Comma,.>', '0.0');
        Observer.Expect('<Precision,0:0><Sign><Integer><Decimals><Comma,.>', '0');
        Observer.Expect('<Sign><Integer><Decimals><Comma,.>', '0');
        Observer.Expect('<Integer><Comma,.>', '0');
        Observer.Expect('<Comma,.>', '');
        Observer.Expect('<Decimals><Comma,.>', '');
        Observer.Expect('<Sign><Integer><Decimals,3><Comma,.>', '0.00');
        Observer.Verify();
    end;

    [Test]
    procedure Decimal_Whole5_CommaA()
    var
        Observer: Codeunit "Probe Observer";
        V: Variant;
        Lang: Integer;
        Dec: Decimal;
    begin
        Lang := GlobalLanguage();
        GlobalLanguage(1033);
        Dec := 5;
        V := Dec;
        Run(Observer, V, '<Precision,2:3><Sign><Integer><Decimals><Comma,.>');
        Run(Observer, V, '<Precision,2:3><Sign><Integer><Decimals><Comma,,>');
        Run(Observer, V, '<Precision,2:3><Sign><Integer><Decimals><Comma, >');
        Run(Observer, V, '<Precision,2:3><Sign><Integer><Decimals><Comma,x>');
        Run(Observer, V, '<Precision,2:3><Sign><Integer><Decimals><Comma,;>');
        Run(Observer, V, '<Precision,2:3><Sign><Integer><Decimals><Comma>');
        Run(Observer, V, '<Comma,.><Precision,2:3><Sign><Integer><Decimals>');
        GlobalLanguage(Lang);
        Observer.Expect('<Precision,2:3><Sign><Integer><Decimals><Comma,.>', '5.00');
        Observer.Expect('<Precision,2:3><Sign><Integer><Decimals><Comma,,>', '5,00');
        Observer.Expect('<Precision,2:3><Sign><Integer><Decimals><Comma, >', '5 00');
        Observer.Expect('<Precision,2:3><Sign><Integer><Decimals><Comma,x>', '5x00');
        Observer.Expect('<Precision,2:3><Sign><Integer><Decimals><Comma,;>', '5;00');
        Observer.Expect('<Precision,2:3><Sign><Integer><Decimals><Comma>', 'err:InvalidFormatString');
        Observer.Expect('<Comma,.><Precision,2:3><Sign><Integer><Decimals>', '5.00');
        Observer.Verify();
    end;

    [Test]
    procedure Decimal_Whole5_CommaB()
    var
        Observer: Codeunit "Probe Observer";
        V: Variant;
        Lang: Integer;
        Dec: Decimal;
    begin
        Lang := GlobalLanguage();
        GlobalLanguage(1033);
        Dec := 5;
        V := Dec;
        Run(Observer, V, '<Precision,2:3><Sign><Integer><Decimals><Comma,.>X');
        Run(Observer, V, '<Precision,2:3><Sign><Integer><Decimals><Comma,.><Comma,,>');
        Run(Observer, V, '<Precision,2:3><Sign><Integer><Decimals><Comma,..>');
        Run(Observer, V, '<Precision,2:3><Sign><Integer><Decimals><Comma,>');
        GlobalLanguage(Lang);
        Observer.Expect('<Precision,2:3><Sign><Integer><Decimals><Comma,.>X', '5.00X');
        Observer.Expect('<Precision,2:3><Sign><Integer><Decimals><Comma,.><Comma,,>', '5,00');
        Observer.Expect('<Precision,2:3><Sign><Integer><Decimals><Comma,..>', 'err:InvalidFormatString');
        Observer.Expect('<Precision,2:3><Sign><Integer><Decimals><Comma,>', 'err:InvalidFormatString');
        Observer.Verify();
    end;

    [Test]
    procedure Decimal_Whole5_Pos1()
    var
        Observer: Codeunit "Probe Observer";
        V: Variant;
        Lang: Integer;
        Dec: Decimal;
    begin
        Lang := GlobalLanguage();
        GlobalLanguage(1033);
        Dec := 5;
        V := Dec;
        Run(Observer, V, '<Precision,2:3><Comma,.><Sign><Integer><Decimals>');
        Run(Observer, V, '<Precision,2:3><Sign><Comma,.><Integer><Decimals>');
        Run(Observer, V, '<Precision,2:3><Sign><Integer><Comma,.><Decimals>');
        Run(Observer, V, '<Precision,2:3><Sign><Integer><Comma,.>');
        Run(Observer, V, '<Precision,2:3><Comma,.>');
        Run(Observer, V, '<Precision,2:3><Standard Format,0><Comma,.>');
        Run(Observer, V, '<Precision,2:3><Sign><Integer Thousand><Decimals><Comma,.>');
        GlobalLanguage(Lang);
        Observer.Expect('<Precision,2:3><Comma,.><Sign><Integer><Decimals>', '5.00');
        Observer.Expect('<Precision,2:3><Sign><Comma,.><Integer><Decimals>', '5.00');
        Observer.Expect('<Precision,2:3><Sign><Integer><Comma,.><Decimals>', '5.00');
        Observer.Expect('<Precision,2:3><Sign><Integer><Comma,.>', '5');
        Observer.Expect('<Precision,2:3><Comma,.>', '');
        Observer.Expect('<Precision,2:3><Standard Format,0><Comma,.>', '5.00');
        Observer.Expect('<Precision,2:3><Sign><Integer Thousand><Decimals><Comma,.>', '5.00');
        Observer.Verify();
    end;

    [Test]
    procedure Decimal_Whole5_Pos2()
    var
        Observer: Codeunit "Probe Observer";
        V: Variant;
        Lang: Integer;
        Dec: Decimal;
    begin
        Lang := GlobalLanguage();
        GlobalLanguage(1033);
        Dec := 5;
        V := Dec;
        Run(Observer, V, '<Precision,1:4><Sign><Integer><Decimals><Comma,.>');
        Run(Observer, V, '<Precision,0:0><Sign><Integer><Decimals><Comma,.>');
        Run(Observer, V, '<Sign><Integer><Decimals><Comma,.>');
        Run(Observer, V, '<Integer><Comma,.>');
        Run(Observer, V, '<Comma,.>');
        Run(Observer, V, '<Decimals><Comma,.>');
        Run(Observer, V, '<Sign><Integer><Decimals,3><Comma,.>');
        GlobalLanguage(Lang);
        Observer.Expect('<Precision,1:4><Sign><Integer><Decimals><Comma,.>', '5.0');
        Observer.Expect('<Precision,0:0><Sign><Integer><Decimals><Comma,.>', '5');
        Observer.Expect('<Sign><Integer><Decimals><Comma,.>', '5');
        Observer.Expect('<Integer><Comma,.>', '5');
        Observer.Expect('<Comma,.>', '');
        Observer.Expect('<Decimals><Comma,.>', '');
        Observer.Expect('<Sign><Integer><Decimals,3><Comma,.>', '5.00');
        Observer.Verify();
    end;

    [Test]
    procedure Decimal_Half_CommaA()
    var
        Observer: Codeunit "Probe Observer";
        V: Variant;
        Lang: Integer;
        Dec: Decimal;
    begin
        Lang := GlobalLanguage();
        GlobalLanguage(1033);
        Dec := 0.5;
        V := Dec;
        Run(Observer, V, '<Precision,2:3><Sign><Integer><Decimals><Comma,.>');
        Run(Observer, V, '<Precision,2:3><Sign><Integer><Decimals><Comma,,>');
        Run(Observer, V, '<Precision,2:3><Sign><Integer><Decimals><Comma, >');
        Run(Observer, V, '<Precision,2:3><Sign><Integer><Decimals><Comma,x>');
        Run(Observer, V, '<Precision,2:3><Sign><Integer><Decimals><Comma,;>');
        Run(Observer, V, '<Precision,2:3><Sign><Integer><Decimals><Comma>');
        Run(Observer, V, '<Comma,.><Precision,2:3><Sign><Integer><Decimals>');
        GlobalLanguage(Lang);
        Observer.Expect('<Precision,2:3><Sign><Integer><Decimals><Comma,.>', '0.50');
        Observer.Expect('<Precision,2:3><Sign><Integer><Decimals><Comma,,>', '0,50');
        Observer.Expect('<Precision,2:3><Sign><Integer><Decimals><Comma, >', '0 50');
        Observer.Expect('<Precision,2:3><Sign><Integer><Decimals><Comma,x>', '0x50');
        Observer.Expect('<Precision,2:3><Sign><Integer><Decimals><Comma,;>', '0;50');
        Observer.Expect('<Precision,2:3><Sign><Integer><Decimals><Comma>', 'err:InvalidFormatString');
        Observer.Expect('<Comma,.><Precision,2:3><Sign><Integer><Decimals>', '0.50');
        Observer.Verify();
    end;

    [Test]
    procedure Decimal_Half_CommaB()
    var
        Observer: Codeunit "Probe Observer";
        V: Variant;
        Lang: Integer;
        Dec: Decimal;
    begin
        Lang := GlobalLanguage();
        GlobalLanguage(1033);
        Dec := 0.5;
        V := Dec;
        Run(Observer, V, '<Precision,2:3><Sign><Integer><Decimals><Comma,.>X');
        Run(Observer, V, '<Precision,2:3><Sign><Integer><Decimals><Comma,.><Comma,,>');
        Run(Observer, V, '<Precision,2:3><Sign><Integer><Decimals><Comma,..>');
        Run(Observer, V, '<Precision,2:3><Sign><Integer><Decimals><Comma,>');
        GlobalLanguage(Lang);
        Observer.Expect('<Precision,2:3><Sign><Integer><Decimals><Comma,.>X', '0.50X');
        Observer.Expect('<Precision,2:3><Sign><Integer><Decimals><Comma,.><Comma,,>', '0,50');
        Observer.Expect('<Precision,2:3><Sign><Integer><Decimals><Comma,..>', 'err:InvalidFormatString');
        Observer.Expect('<Precision,2:3><Sign><Integer><Decimals><Comma,>', 'err:InvalidFormatString');
        Observer.Verify();
    end;

    [Test]
    procedure Decimal_Half_Pos1()
    var
        Observer: Codeunit "Probe Observer";
        V: Variant;
        Lang: Integer;
        Dec: Decimal;
    begin
        Lang := GlobalLanguage();
        GlobalLanguage(1033);
        Dec := 0.5;
        V := Dec;
        Run(Observer, V, '<Precision,2:3><Comma,.><Sign><Integer><Decimals>');
        Run(Observer, V, '<Precision,2:3><Sign><Comma,.><Integer><Decimals>');
        Run(Observer, V, '<Precision,2:3><Sign><Integer><Comma,.><Decimals>');
        Run(Observer, V, '<Precision,2:3><Sign><Integer><Comma,.>');
        Run(Observer, V, '<Precision,2:3><Comma,.>');
        Run(Observer, V, '<Precision,2:3><Standard Format,0><Comma,.>');
        Run(Observer, V, '<Precision,2:3><Sign><Integer Thousand><Decimals><Comma,.>');
        GlobalLanguage(Lang);
        Observer.Expect('<Precision,2:3><Comma,.><Sign><Integer><Decimals>', '0.50');
        Observer.Expect('<Precision,2:3><Sign><Comma,.><Integer><Decimals>', '0.50');
        Observer.Expect('<Precision,2:3><Sign><Integer><Comma,.><Decimals>', '0.50');
        Observer.Expect('<Precision,2:3><Sign><Integer><Comma,.>', '0');
        Observer.Expect('<Precision,2:3><Comma,.>', '');
        Observer.Expect('<Precision,2:3><Standard Format,0><Comma,.>', '0.50');
        Observer.Expect('<Precision,2:3><Sign><Integer Thousand><Decimals><Comma,.>', '0.50');
        Observer.Verify();
    end;

    [Test]
    procedure Decimal_Half_Pos2()
    var
        Observer: Codeunit "Probe Observer";
        V: Variant;
        Lang: Integer;
        Dec: Decimal;
    begin
        Lang := GlobalLanguage();
        GlobalLanguage(1033);
        Dec := 0.5;
        V := Dec;
        Run(Observer, V, '<Precision,1:4><Sign><Integer><Decimals><Comma,.>');
        Run(Observer, V, '<Precision,0:0><Sign><Integer><Decimals><Comma,.>');
        Run(Observer, V, '<Sign><Integer><Decimals><Comma,.>');
        Run(Observer, V, '<Integer><Comma,.>');
        Run(Observer, V, '<Comma,.>');
        Run(Observer, V, '<Decimals><Comma,.>');
        Run(Observer, V, '<Sign><Integer><Decimals,3><Comma,.>');
        GlobalLanguage(Lang);
        Observer.Expect('<Precision,1:4><Sign><Integer><Decimals><Comma,.>', '0.5');
        Observer.Expect('<Precision,0:0><Sign><Integer><Decimals><Comma,.>', '1');
        Observer.Expect('<Sign><Integer><Decimals><Comma,.>', '0.5');
        Observer.Expect('<Integer><Comma,.>', '0');
        Observer.Expect('<Comma,.>', '');
        Observer.Expect('<Decimals><Comma,.>', '.5');
        Observer.Expect('<Sign><Integer><Decimals,3><Comma,.>', '0.50');
        Observer.Verify();
    end;

    [Test]
    procedure Decimal_NegHalf_CommaA()
    var
        Observer: Codeunit "Probe Observer";
        V: Variant;
        Lang: Integer;
        Dec: Decimal;
    begin
        Lang := GlobalLanguage();
        GlobalLanguage(1033);
        Dec := -0.5;
        V := Dec;
        Run(Observer, V, '<Precision,2:3><Sign><Integer><Decimals><Comma,.>');
        Run(Observer, V, '<Precision,2:3><Sign><Integer><Decimals><Comma,,>');
        Run(Observer, V, '<Precision,2:3><Sign><Integer><Decimals><Comma, >');
        Run(Observer, V, '<Precision,2:3><Sign><Integer><Decimals><Comma,x>');
        Run(Observer, V, '<Precision,2:3><Sign><Integer><Decimals><Comma,;>');
        Run(Observer, V, '<Precision,2:3><Sign><Integer><Decimals><Comma>');
        Run(Observer, V, '<Comma,.><Precision,2:3><Sign><Integer><Decimals>');
        GlobalLanguage(Lang);
        Observer.Expect('<Precision,2:3><Sign><Integer><Decimals><Comma,.>', '-0.50');
        Observer.Expect('<Precision,2:3><Sign><Integer><Decimals><Comma,,>', '-0,50');
        Observer.Expect('<Precision,2:3><Sign><Integer><Decimals><Comma, >', '-0 50');
        Observer.Expect('<Precision,2:3><Sign><Integer><Decimals><Comma,x>', '-0x50');
        Observer.Expect('<Precision,2:3><Sign><Integer><Decimals><Comma,;>', '-0;50');
        Observer.Expect('<Precision,2:3><Sign><Integer><Decimals><Comma>', 'err:InvalidFormatString');
        Observer.Expect('<Comma,.><Precision,2:3><Sign><Integer><Decimals>', '-0.50');
        Observer.Verify();
    end;

    [Test]
    procedure Decimal_NegHalf_CommaB()
    var
        Observer: Codeunit "Probe Observer";
        V: Variant;
        Lang: Integer;
        Dec: Decimal;
    begin
        Lang := GlobalLanguage();
        GlobalLanguage(1033);
        Dec := -0.5;
        V := Dec;
        Run(Observer, V, '<Precision,2:3><Sign><Integer><Decimals><Comma,.>X');
        Run(Observer, V, '<Precision,2:3><Sign><Integer><Decimals><Comma,.><Comma,,>');
        Run(Observer, V, '<Precision,2:3><Sign><Integer><Decimals><Comma,..>');
        Run(Observer, V, '<Precision,2:3><Sign><Integer><Decimals><Comma,>');
        GlobalLanguage(Lang);
        Observer.Expect('<Precision,2:3><Sign><Integer><Decimals><Comma,.>X', '-0.50X');
        Observer.Expect('<Precision,2:3><Sign><Integer><Decimals><Comma,.><Comma,,>', '-0,50');
        Observer.Expect('<Precision,2:3><Sign><Integer><Decimals><Comma,..>', 'err:InvalidFormatString');
        Observer.Expect('<Precision,2:3><Sign><Integer><Decimals><Comma,>', 'err:InvalidFormatString');
        Observer.Verify();
    end;

    [Test]
    procedure Decimal_NegHalf_Pos1()
    var
        Observer: Codeunit "Probe Observer";
        V: Variant;
        Lang: Integer;
        Dec: Decimal;
    begin
        Lang := GlobalLanguage();
        GlobalLanguage(1033);
        Dec := -0.5;
        V := Dec;
        Run(Observer, V, '<Precision,2:3><Comma,.><Sign><Integer><Decimals>');
        Run(Observer, V, '<Precision,2:3><Sign><Comma,.><Integer><Decimals>');
        Run(Observer, V, '<Precision,2:3><Sign><Integer><Comma,.><Decimals>');
        Run(Observer, V, '<Precision,2:3><Sign><Integer><Comma,.>');
        Run(Observer, V, '<Precision,2:3><Comma,.>');
        Run(Observer, V, '<Precision,2:3><Standard Format,0><Comma,.>');
        Run(Observer, V, '<Precision,2:3><Sign><Integer Thousand><Decimals><Comma,.>');
        GlobalLanguage(Lang);
        Observer.Expect('<Precision,2:3><Comma,.><Sign><Integer><Decimals>', '-0.50');
        Observer.Expect('<Precision,2:3><Sign><Comma,.><Integer><Decimals>', '-0.50');
        Observer.Expect('<Precision,2:3><Sign><Integer><Comma,.><Decimals>', '-0.50');
        Observer.Expect('<Precision,2:3><Sign><Integer><Comma,.>', '-0');
        Observer.Expect('<Precision,2:3><Comma,.>', '');
        Observer.Expect('<Precision,2:3><Standard Format,0><Comma,.>', '-0.50');
        Observer.Expect('<Precision,2:3><Sign><Integer Thousand><Decimals><Comma,.>', '-0.50');
        Observer.Verify();
    end;

    [Test]
    procedure Decimal_NegHalf_Pos2()
    var
        Observer: Codeunit "Probe Observer";
        V: Variant;
        Lang: Integer;
        Dec: Decimal;
    begin
        Lang := GlobalLanguage();
        GlobalLanguage(1033);
        Dec := -0.5;
        V := Dec;
        Run(Observer, V, '<Precision,1:4><Sign><Integer><Decimals><Comma,.>');
        Run(Observer, V, '<Precision,0:0><Sign><Integer><Decimals><Comma,.>');
        Run(Observer, V, '<Sign><Integer><Decimals><Comma,.>');
        Run(Observer, V, '<Integer><Comma,.>');
        Run(Observer, V, '<Comma,.>');
        Run(Observer, V, '<Decimals><Comma,.>');
        Run(Observer, V, '<Sign><Integer><Decimals,3><Comma,.>');
        GlobalLanguage(Lang);
        Observer.Expect('<Precision,1:4><Sign><Integer><Decimals><Comma,.>', '-0.5');
        Observer.Expect('<Precision,0:0><Sign><Integer><Decimals><Comma,.>', '-1');
        Observer.Expect('<Sign><Integer><Decimals><Comma,.>', '-0.5');
        Observer.Expect('<Integer><Comma,.>', '0');
        Observer.Expect('<Comma,.>', '');
        Observer.Expect('<Decimals><Comma,.>', '.5');
        Observer.Expect('<Sign><Integer><Decimals,3><Comma,.>', '-0.50');
        Observer.Verify();
    end;

    [Test]
    procedure Decimal_Frac1234_5_CommaA()
    var
        Observer: Codeunit "Probe Observer";
        V: Variant;
        Lang: Integer;
        Dec: Decimal;
    begin
        Lang := GlobalLanguage();
        GlobalLanguage(1033);
        Dec := 1234.5;
        V := Dec;
        Run(Observer, V, '<Precision,2:3><Sign><Integer><Decimals><Comma,.>');
        Run(Observer, V, '<Precision,2:3><Sign><Integer><Decimals><Comma,,>');
        Run(Observer, V, '<Precision,2:3><Sign><Integer><Decimals><Comma, >');
        Run(Observer, V, '<Precision,2:3><Sign><Integer><Decimals><Comma,x>');
        Run(Observer, V, '<Precision,2:3><Sign><Integer><Decimals><Comma,;>');
        Run(Observer, V, '<Precision,2:3><Sign><Integer><Decimals><Comma>');
        Run(Observer, V, '<Comma,.><Precision,2:3><Sign><Integer><Decimals>');
        GlobalLanguage(Lang);
        Observer.Expect('<Precision,2:3><Sign><Integer><Decimals><Comma,.>', '1234.50');
        Observer.Expect('<Precision,2:3><Sign><Integer><Decimals><Comma,,>', '1234,50');
        Observer.Expect('<Precision,2:3><Sign><Integer><Decimals><Comma, >', '1234 50');
        Observer.Expect('<Precision,2:3><Sign><Integer><Decimals><Comma,x>', '1234x50');
        Observer.Expect('<Precision,2:3><Sign><Integer><Decimals><Comma,;>', '1234;50');
        Observer.Expect('<Precision,2:3><Sign><Integer><Decimals><Comma>', 'err:InvalidFormatString');
        Observer.Expect('<Comma,.><Precision,2:3><Sign><Integer><Decimals>', '1234.50');
        Observer.Verify();
    end;

    [Test]
    procedure Decimal_Frac1234_5_CommaB()
    var
        Observer: Codeunit "Probe Observer";
        V: Variant;
        Lang: Integer;
        Dec: Decimal;
    begin
        Lang := GlobalLanguage();
        GlobalLanguage(1033);
        Dec := 1234.5;
        V := Dec;
        Run(Observer, V, '<Precision,2:3><Sign><Integer><Decimals><Comma,.>X');
        Run(Observer, V, '<Precision,2:3><Sign><Integer><Decimals><Comma,.><Comma,,>');
        Run(Observer, V, '<Precision,2:3><Sign><Integer><Decimals><Comma,..>');
        Run(Observer, V, '<Precision,2:3><Sign><Integer><Decimals><Comma,>');
        GlobalLanguage(Lang);
        Observer.Expect('<Precision,2:3><Sign><Integer><Decimals><Comma,.>X', '1234.50X');
        Observer.Expect('<Precision,2:3><Sign><Integer><Decimals><Comma,.><Comma,,>', '1234,50');
        Observer.Expect('<Precision,2:3><Sign><Integer><Decimals><Comma,..>', 'err:InvalidFormatString');
        Observer.Expect('<Precision,2:3><Sign><Integer><Decimals><Comma,>', 'err:InvalidFormatString');
        Observer.Verify();
    end;

    [Test]
    procedure Decimal_Frac1234_5_Pos1()
    var
        Observer: Codeunit "Probe Observer";
        V: Variant;
        Lang: Integer;
        Dec: Decimal;
    begin
        Lang := GlobalLanguage();
        GlobalLanguage(1033);
        Dec := 1234.5;
        V := Dec;
        Run(Observer, V, '<Precision,2:3><Comma,.><Sign><Integer><Decimals>');
        Run(Observer, V, '<Precision,2:3><Sign><Comma,.><Integer><Decimals>');
        Run(Observer, V, '<Precision,2:3><Sign><Integer><Comma,.><Decimals>');
        Run(Observer, V, '<Precision,2:3><Sign><Integer><Comma,.>');
        Run(Observer, V, '<Precision,2:3><Comma,.>');
        Run(Observer, V, '<Precision,2:3><Standard Format,0><Comma,.>');
        Run(Observer, V, '<Precision,2:3><Sign><Integer Thousand><Decimals><Comma,.>');
        GlobalLanguage(Lang);
        Observer.Expect('<Precision,2:3><Comma,.><Sign><Integer><Decimals>', '1234.50');
        Observer.Expect('<Precision,2:3><Sign><Comma,.><Integer><Decimals>', '1234.50');
        Observer.Expect('<Precision,2:3><Sign><Integer><Comma,.><Decimals>', '1234.50');
        Observer.Expect('<Precision,2:3><Sign><Integer><Comma,.>', '1234');
        Observer.Expect('<Precision,2:3><Comma,.>', '');
        Observer.Expect('<Precision,2:3><Standard Format,0><Comma,.>', '1,234.50');
        Observer.Expect('<Precision,2:3><Sign><Integer Thousand><Decimals><Comma,.>', '1,234.50');
        Observer.Verify();
    end;

    [Test]
    procedure Decimal_Frac1234_5_Pos2()
    var
        Observer: Codeunit "Probe Observer";
        V: Variant;
        Lang: Integer;
        Dec: Decimal;
    begin
        Lang := GlobalLanguage();
        GlobalLanguage(1033);
        Dec := 1234.5;
        V := Dec;
        Run(Observer, V, '<Precision,1:4><Sign><Integer><Decimals><Comma,.>');
        Run(Observer, V, '<Precision,0:0><Sign><Integer><Decimals><Comma,.>');
        Run(Observer, V, '<Sign><Integer><Decimals><Comma,.>');
        Run(Observer, V, '<Integer><Comma,.>');
        Run(Observer, V, '<Comma,.>');
        Run(Observer, V, '<Decimals><Comma,.>');
        Run(Observer, V, '<Sign><Integer><Decimals,3><Comma,.>');
        GlobalLanguage(Lang);
        Observer.Expect('<Precision,1:4><Sign><Integer><Decimals><Comma,.>', '1234.5');
        Observer.Expect('<Precision,0:0><Sign><Integer><Decimals><Comma,.>', '1235');
        Observer.Expect('<Sign><Integer><Decimals><Comma,.>', '1234.5');
        Observer.Expect('<Integer><Comma,.>', '1234');
        Observer.Expect('<Comma,.>', '');
        Observer.Expect('<Decimals><Comma,.>', '.5');
        Observer.Expect('<Sign><Integer><Decimals,3><Comma,.>', '1234.50');
        Observer.Verify();
    end;

    [Test]
    procedure Decimal_Tiny0_0005_CommaA()
    var
        Observer: Codeunit "Probe Observer";
        V: Variant;
        Lang: Integer;
        Dec: Decimal;
    begin
        Lang := GlobalLanguage();
        GlobalLanguage(1033);
        Dec := 0.0005;
        V := Dec;
        Run(Observer, V, '<Precision,2:3><Sign><Integer><Decimals><Comma,.>');
        Run(Observer, V, '<Precision,2:3><Sign><Integer><Decimals><Comma,,>');
        Run(Observer, V, '<Precision,2:3><Sign><Integer><Decimals><Comma, >');
        Run(Observer, V, '<Precision,2:3><Sign><Integer><Decimals><Comma,x>');
        Run(Observer, V, '<Precision,2:3><Sign><Integer><Decimals><Comma,;>');
        Run(Observer, V, '<Precision,2:3><Sign><Integer><Decimals><Comma>');
        Run(Observer, V, '<Comma,.><Precision,2:3><Sign><Integer><Decimals>');
        GlobalLanguage(Lang);
        Observer.Expect('<Precision,2:3><Sign><Integer><Decimals><Comma,.>', '0.001');
        Observer.Expect('<Precision,2:3><Sign><Integer><Decimals><Comma,,>', '0,001');
        Observer.Expect('<Precision,2:3><Sign><Integer><Decimals><Comma, >', '0 001');
        Observer.Expect('<Precision,2:3><Sign><Integer><Decimals><Comma,x>', '0x001');
        Observer.Expect('<Precision,2:3><Sign><Integer><Decimals><Comma,;>', '0;001');
        Observer.Expect('<Precision,2:3><Sign><Integer><Decimals><Comma>', 'err:InvalidFormatString');
        Observer.Expect('<Comma,.><Precision,2:3><Sign><Integer><Decimals>', '0.001');
        Observer.Verify();
    end;

    [Test]
    procedure Decimal_Tiny0_0005_CommaB()
    var
        Observer: Codeunit "Probe Observer";
        V: Variant;
        Lang: Integer;
        Dec: Decimal;
    begin
        Lang := GlobalLanguage();
        GlobalLanguage(1033);
        Dec := 0.0005;
        V := Dec;
        Run(Observer, V, '<Precision,2:3><Sign><Integer><Decimals><Comma,.>X');
        Run(Observer, V, '<Precision,2:3><Sign><Integer><Decimals><Comma,.><Comma,,>');
        Run(Observer, V, '<Precision,2:3><Sign><Integer><Decimals><Comma,..>');
        Run(Observer, V, '<Precision,2:3><Sign><Integer><Decimals><Comma,>');
        GlobalLanguage(Lang);
        Observer.Expect('<Precision,2:3><Sign><Integer><Decimals><Comma,.>X', '0.001X');
        Observer.Expect('<Precision,2:3><Sign><Integer><Decimals><Comma,.><Comma,,>', '0,001');
        Observer.Expect('<Precision,2:3><Sign><Integer><Decimals><Comma,..>', 'err:InvalidFormatString');
        Observer.Expect('<Precision,2:3><Sign><Integer><Decimals><Comma,>', 'err:InvalidFormatString');
        Observer.Verify();
    end;

    [Test]
    procedure Decimal_Tiny0_0005_Pos1()
    var
        Observer: Codeunit "Probe Observer";
        V: Variant;
        Lang: Integer;
        Dec: Decimal;
    begin
        Lang := GlobalLanguage();
        GlobalLanguage(1033);
        Dec := 0.0005;
        V := Dec;
        Run(Observer, V, '<Precision,2:3><Comma,.><Sign><Integer><Decimals>');
        Run(Observer, V, '<Precision,2:3><Sign><Comma,.><Integer><Decimals>');
        Run(Observer, V, '<Precision,2:3><Sign><Integer><Comma,.><Decimals>');
        Run(Observer, V, '<Precision,2:3><Sign><Integer><Comma,.>');
        Run(Observer, V, '<Precision,2:3><Comma,.>');
        Run(Observer, V, '<Precision,2:3><Standard Format,0><Comma,.>');
        Run(Observer, V, '<Precision,2:3><Sign><Integer Thousand><Decimals><Comma,.>');
        GlobalLanguage(Lang);
        Observer.Expect('<Precision,2:3><Comma,.><Sign><Integer><Decimals>', '0.001');
        Observer.Expect('<Precision,2:3><Sign><Comma,.><Integer><Decimals>', '0.001');
        Observer.Expect('<Precision,2:3><Sign><Integer><Comma,.><Decimals>', '0.001');
        Observer.Expect('<Precision,2:3><Sign><Integer><Comma,.>', '0');
        Observer.Expect('<Precision,2:3><Comma,.>', '');
        Observer.Expect('<Precision,2:3><Standard Format,0><Comma,.>', '0.001');
        Observer.Expect('<Precision,2:3><Sign><Integer Thousand><Decimals><Comma,.>', '0.001');
        Observer.Verify();
    end;

    [Test]
    procedure Decimal_Tiny0_0005_Pos2()
    var
        Observer: Codeunit "Probe Observer";
        V: Variant;
        Lang: Integer;
        Dec: Decimal;
    begin
        Lang := GlobalLanguage();
        GlobalLanguage(1033);
        Dec := 0.0005;
        V := Dec;
        Run(Observer, V, '<Precision,1:4><Sign><Integer><Decimals><Comma,.>');
        Run(Observer, V, '<Precision,0:0><Sign><Integer><Decimals><Comma,.>');
        Run(Observer, V, '<Sign><Integer><Decimals><Comma,.>');
        Run(Observer, V, '<Integer><Comma,.>');
        Run(Observer, V, '<Comma,.>');
        Run(Observer, V, '<Decimals><Comma,.>');
        Run(Observer, V, '<Sign><Integer><Decimals,3><Comma,.>');
        GlobalLanguage(Lang);
        Observer.Expect('<Precision,1:4><Sign><Integer><Decimals><Comma,.>', '0.0005');
        Observer.Expect('<Precision,0:0><Sign><Integer><Decimals><Comma,.>', '0');
        Observer.Expect('<Sign><Integer><Decimals><Comma,.>', '0.0005');
        Observer.Expect('<Integer><Comma,.>', '0');
        Observer.Expect('<Comma,.>', '');
        Observer.Expect('<Decimals><Comma,.>', '.0005');
        Observer.Expect('<Sign><Integer><Decimals,3><Comma,.>', '0***');
        Observer.Verify();
    end;

    [Test]
    procedure Decimal_Round99999_9996_CommaA()
    var
        Observer: Codeunit "Probe Observer";
        V: Variant;
        Lang: Integer;
        Dec: Decimal;
    begin
        Lang := GlobalLanguage();
        GlobalLanguage(1033);
        Dec := 99999.9996;
        V := Dec;
        Run(Observer, V, '<Precision,2:3><Sign><Integer><Decimals><Comma,.>');
        Run(Observer, V, '<Precision,2:3><Sign><Integer><Decimals><Comma,,>');
        Run(Observer, V, '<Precision,2:3><Sign><Integer><Decimals><Comma, >');
        Run(Observer, V, '<Precision,2:3><Sign><Integer><Decimals><Comma,x>');
        Run(Observer, V, '<Precision,2:3><Sign><Integer><Decimals><Comma,;>');
        Run(Observer, V, '<Precision,2:3><Sign><Integer><Decimals><Comma>');
        Run(Observer, V, '<Comma,.><Precision,2:3><Sign><Integer><Decimals>');
        GlobalLanguage(Lang);
        Observer.Expect('<Precision,2:3><Sign><Integer><Decimals><Comma,.>', '100000.00');
        Observer.Expect('<Precision,2:3><Sign><Integer><Decimals><Comma,,>', '100000,00');
        Observer.Expect('<Precision,2:3><Sign><Integer><Decimals><Comma, >', '100000 00');
        Observer.Expect('<Precision,2:3><Sign><Integer><Decimals><Comma,x>', '100000x00');
        Observer.Expect('<Precision,2:3><Sign><Integer><Decimals><Comma,;>', '100000;00');
        Observer.Expect('<Precision,2:3><Sign><Integer><Decimals><Comma>', 'err:InvalidFormatString');
        Observer.Expect('<Comma,.><Precision,2:3><Sign><Integer><Decimals>', '100000.00');
        Observer.Verify();
    end;

    [Test]
    procedure Decimal_Round99999_9996_CommaB()
    var
        Observer: Codeunit "Probe Observer";
        V: Variant;
        Lang: Integer;
        Dec: Decimal;
    begin
        Lang := GlobalLanguage();
        GlobalLanguage(1033);
        Dec := 99999.9996;
        V := Dec;
        Run(Observer, V, '<Precision,2:3><Sign><Integer><Decimals><Comma,.>X');
        Run(Observer, V, '<Precision,2:3><Sign><Integer><Decimals><Comma,.><Comma,,>');
        Run(Observer, V, '<Precision,2:3><Sign><Integer><Decimals><Comma,..>');
        Run(Observer, V, '<Precision,2:3><Sign><Integer><Decimals><Comma,>');
        GlobalLanguage(Lang);
        Observer.Expect('<Precision,2:3><Sign><Integer><Decimals><Comma,.>X', '100000.00X');
        Observer.Expect('<Precision,2:3><Sign><Integer><Decimals><Comma,.><Comma,,>', '100000,00');
        Observer.Expect('<Precision,2:3><Sign><Integer><Decimals><Comma,..>', 'err:InvalidFormatString');
        Observer.Expect('<Precision,2:3><Sign><Integer><Decimals><Comma,>', 'err:InvalidFormatString');
        Observer.Verify();
    end;

    [Test]
    procedure Decimal_Round99999_9996_Pos1()
    var
        Observer: Codeunit "Probe Observer";
        V: Variant;
        Lang: Integer;
        Dec: Decimal;
    begin
        Lang := GlobalLanguage();
        GlobalLanguage(1033);
        Dec := 99999.9996;
        V := Dec;
        Run(Observer, V, '<Precision,2:3><Comma,.><Sign><Integer><Decimals>');
        Run(Observer, V, '<Precision,2:3><Sign><Comma,.><Integer><Decimals>');
        Run(Observer, V, '<Precision,2:3><Sign><Integer><Comma,.><Decimals>');
        Run(Observer, V, '<Precision,2:3><Sign><Integer><Comma,.>');
        Run(Observer, V, '<Precision,2:3><Comma,.>');
        Run(Observer, V, '<Precision,2:3><Standard Format,0><Comma,.>');
        Run(Observer, V, '<Precision,2:3><Sign><Integer Thousand><Decimals><Comma,.>');
        GlobalLanguage(Lang);
        Observer.Expect('<Precision,2:3><Comma,.><Sign><Integer><Decimals>', '100000.00');
        Observer.Expect('<Precision,2:3><Sign><Comma,.><Integer><Decimals>', '100000.00');
        Observer.Expect('<Precision,2:3><Sign><Integer><Comma,.><Decimals>', '100000.00');
        Observer.Expect('<Precision,2:3><Sign><Integer><Comma,.>', '100000');
        Observer.Expect('<Precision,2:3><Comma,.>', '');
        Observer.Expect('<Precision,2:3><Standard Format,0><Comma,.>', '100,000.00');
        Observer.Expect('<Precision,2:3><Sign><Integer Thousand><Decimals><Comma,.>', '100,000.00');
        Observer.Verify();
    end;

    [Test]
    procedure Decimal_Round99999_9996_Pos2()
    var
        Observer: Codeunit "Probe Observer";
        V: Variant;
        Lang: Integer;
        Dec: Decimal;
    begin
        Lang := GlobalLanguage();
        GlobalLanguage(1033);
        Dec := 99999.9996;
        V := Dec;
        Run(Observer, V, '<Precision,1:4><Sign><Integer><Decimals><Comma,.>');
        Run(Observer, V, '<Precision,0:0><Sign><Integer><Decimals><Comma,.>');
        Run(Observer, V, '<Sign><Integer><Decimals><Comma,.>');
        Run(Observer, V, '<Integer><Comma,.>');
        Run(Observer, V, '<Comma,.>');
        Run(Observer, V, '<Decimals><Comma,.>');
        Run(Observer, V, '<Sign><Integer><Decimals,3><Comma,.>');
        GlobalLanguage(Lang);
        Observer.Expect('<Precision,1:4><Sign><Integer><Decimals><Comma,.>', '99999.9996');
        Observer.Expect('<Precision,0:0><Sign><Integer><Decimals><Comma,.>', '100000');
        Observer.Expect('<Sign><Integer><Decimals><Comma,.>', '99999.9996');
        Observer.Expect('<Integer><Comma,.>', '99999');
        Observer.Expect('<Comma,.>', '');
        Observer.Expect('<Decimals><Comma,.>', '.9996');
        Observer.Expect('<Sign><Integer><Decimals,3><Comma,.>', '99999***');
        Observer.Verify();
    end;

    [Test]
    procedure Decimal_Big1234567_891_CommaA()
    var
        Observer: Codeunit "Probe Observer";
        V: Variant;
        Lang: Integer;
        Dec: Decimal;
    begin
        Lang := GlobalLanguage();
        GlobalLanguage(1033);
        Dec := 1234567.891;
        V := Dec;
        Run(Observer, V, '<Precision,2:3><Sign><Integer><Decimals><Comma,.>');
        Run(Observer, V, '<Precision,2:3><Sign><Integer><Decimals><Comma,,>');
        Run(Observer, V, '<Precision,2:3><Sign><Integer><Decimals><Comma, >');
        Run(Observer, V, '<Precision,2:3><Sign><Integer><Decimals><Comma,x>');
        Run(Observer, V, '<Precision,2:3><Sign><Integer><Decimals><Comma,;>');
        Run(Observer, V, '<Precision,2:3><Sign><Integer><Decimals><Comma>');
        Run(Observer, V, '<Comma,.><Precision,2:3><Sign><Integer><Decimals>');
        GlobalLanguage(Lang);
        Observer.Expect('<Precision,2:3><Sign><Integer><Decimals><Comma,.>', '1234567.891');
        Observer.Expect('<Precision,2:3><Sign><Integer><Decimals><Comma,,>', '1234567,891');
        Observer.Expect('<Precision,2:3><Sign><Integer><Decimals><Comma, >', '1234567 891');
        Observer.Expect('<Precision,2:3><Sign><Integer><Decimals><Comma,x>', '1234567x891');
        Observer.Expect('<Precision,2:3><Sign><Integer><Decimals><Comma,;>', '1234567;891');
        Observer.Expect('<Precision,2:3><Sign><Integer><Decimals><Comma>', 'err:InvalidFormatString');
        Observer.Expect('<Comma,.><Precision,2:3><Sign><Integer><Decimals>', '1234567.891');
        Observer.Verify();
    end;

    [Test]
    procedure Decimal_Big1234567_891_CommaB()
    var
        Observer: Codeunit "Probe Observer";
        V: Variant;
        Lang: Integer;
        Dec: Decimal;
    begin
        Lang := GlobalLanguage();
        GlobalLanguage(1033);
        Dec := 1234567.891;
        V := Dec;
        Run(Observer, V, '<Precision,2:3><Sign><Integer><Decimals><Comma,.>X');
        Run(Observer, V, '<Precision,2:3><Sign><Integer><Decimals><Comma,.><Comma,,>');
        Run(Observer, V, '<Precision,2:3><Sign><Integer><Decimals><Comma,..>');
        Run(Observer, V, '<Precision,2:3><Sign><Integer><Decimals><Comma,>');
        GlobalLanguage(Lang);
        Observer.Expect('<Precision,2:3><Sign><Integer><Decimals><Comma,.>X', '1234567.891X');
        Observer.Expect('<Precision,2:3><Sign><Integer><Decimals><Comma,.><Comma,,>', '1234567,891');
        Observer.Expect('<Precision,2:3><Sign><Integer><Decimals><Comma,..>', 'err:InvalidFormatString');
        Observer.Expect('<Precision,2:3><Sign><Integer><Decimals><Comma,>', 'err:InvalidFormatString');
        Observer.Verify();
    end;

    [Test]
    procedure Decimal_Big1234567_891_Pos1()
    var
        Observer: Codeunit "Probe Observer";
        V: Variant;
        Lang: Integer;
        Dec: Decimal;
    begin
        Lang := GlobalLanguage();
        GlobalLanguage(1033);
        Dec := 1234567.891;
        V := Dec;
        Run(Observer, V, '<Precision,2:3><Comma,.><Sign><Integer><Decimals>');
        Run(Observer, V, '<Precision,2:3><Sign><Comma,.><Integer><Decimals>');
        Run(Observer, V, '<Precision,2:3><Sign><Integer><Comma,.><Decimals>');
        Run(Observer, V, '<Precision,2:3><Sign><Integer><Comma,.>');
        Run(Observer, V, '<Precision,2:3><Comma,.>');
        Run(Observer, V, '<Precision,2:3><Standard Format,0><Comma,.>');
        Run(Observer, V, '<Precision,2:3><Sign><Integer Thousand><Decimals><Comma,.>');
        GlobalLanguage(Lang);
        Observer.Expect('<Precision,2:3><Comma,.><Sign><Integer><Decimals>', '1234567.891');
        Observer.Expect('<Precision,2:3><Sign><Comma,.><Integer><Decimals>', '1234567.891');
        Observer.Expect('<Precision,2:3><Sign><Integer><Comma,.><Decimals>', '1234567.891');
        Observer.Expect('<Precision,2:3><Sign><Integer><Comma,.>', '1234567');
        Observer.Expect('<Precision,2:3><Comma,.>', '');
        Observer.Expect('<Precision,2:3><Standard Format,0><Comma,.>', '1,234,567.891');
        Observer.Expect('<Precision,2:3><Sign><Integer Thousand><Decimals><Comma,.>', '1,234,567.891');
        Observer.Verify();
    end;

    [Test]
    procedure Decimal_Big1234567_891_Pos2()
    var
        Observer: Codeunit "Probe Observer";
        V: Variant;
        Lang: Integer;
        Dec: Decimal;
    begin
        Lang := GlobalLanguage();
        GlobalLanguage(1033);
        Dec := 1234567.891;
        V := Dec;
        Run(Observer, V, '<Precision,1:4><Sign><Integer><Decimals><Comma,.>');
        Run(Observer, V, '<Precision,0:0><Sign><Integer><Decimals><Comma,.>');
        Run(Observer, V, '<Sign><Integer><Decimals><Comma,.>');
        Run(Observer, V, '<Integer><Comma,.>');
        Run(Observer, V, '<Comma,.>');
        Run(Observer, V, '<Decimals><Comma,.>');
        Run(Observer, V, '<Sign><Integer><Decimals,3><Comma,.>');
        GlobalLanguage(Lang);
        Observer.Expect('<Precision,1:4><Sign><Integer><Decimals><Comma,.>', '1234567.891');
        Observer.Expect('<Precision,0:0><Sign><Integer><Decimals><Comma,.>', '1234568');
        Observer.Expect('<Sign><Integer><Decimals><Comma,.>', '1234567.891');
        Observer.Expect('<Integer><Comma,.>', '1234567');
        Observer.Expect('<Comma,.>', '');
        Observer.Expect('<Decimals><Comma,.>', '.891');
        Observer.Expect('<Sign><Integer><Decimals,3><Comma,.>', '1234567***');
        Observer.Verify();
    end;
}
