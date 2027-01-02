// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-format-property
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160)
// Probe: written against BC 27.5, 28.5 and 29.0 (al-runner issue 10007). Format(Integer / BigInteger, 0, '...<Comma,x>') for 1234, -1234, 0 and
// the type's maximum. <Decimals> raises InvalidFormatString for both types, so the reporter's string on an Integer is an error; without
// <Decimals> the number is shown and <Comma,x> adds no output. A <Comma> without an argument raises InvalidFormatString. All three
// versions agree.

codeunit 74381 "FC Comma Integer"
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
    procedure Integer_1234_Cells1()
    var
        Observer: Codeunit "Probe Observer";
        V: Variant;
        Lang: Integer;
        Int: Integer;
    begin
        Lang := GlobalLanguage();
        GlobalLanguage(1033);
        Int := 1234;
        V := Int;
        Run(Observer, V, '<Precision,2:3><Sign><Integer><Decimals><Comma,.>');
        Run(Observer, V, '<Precision,2:3><Sign><Integer><Decimals><Comma,,>');
        Run(Observer, V, '<Precision,2:3><Sign><Integer><Decimals><Comma, >');
        Run(Observer, V, '<Precision,2:3><Sign><Integer><Decimals><Comma,x>');
        Run(Observer, V, '<Precision,2:3><Sign><Integer><Decimals><Comma,;>');
        Run(Observer, V, '<Precision,2:3><Sign><Integer><Decimals><Comma>');
        Run(Observer, V, '<Comma,.><Precision,2:3><Sign><Integer><Decimals>');
        GlobalLanguage(Lang);
        Observer.Expect('<Precision,2:3><Sign><Integer><Decimals><Comma,.>', 'err:InvalidFormatString');
        Observer.Expect('<Precision,2:3><Sign><Integer><Decimals><Comma,,>', 'err:InvalidFormatString');
        Observer.Expect('<Precision,2:3><Sign><Integer><Decimals><Comma, >', 'err:InvalidFormatString');
        Observer.Expect('<Precision,2:3><Sign><Integer><Decimals><Comma,x>', 'err:InvalidFormatString');
        Observer.Expect('<Precision,2:3><Sign><Integer><Decimals><Comma,;>', 'err:InvalidFormatString');
        Observer.Expect('<Precision,2:3><Sign><Integer><Decimals><Comma>', 'err:InvalidFormatString');
        Observer.Expect('<Comma,.><Precision,2:3><Sign><Integer><Decimals>', 'err:InvalidFormatString');
        Observer.Verify();
    end;

    [Test]
    procedure Integer_1234_Cells2()
    var
        Observer: Codeunit "Probe Observer";
        V: Variant;
        Lang: Integer;
        Int: Integer;
    begin
        Lang := GlobalLanguage();
        GlobalLanguage(1033);
        Int := 1234;
        V := Int;
        Run(Observer, V, '<Precision,2:3><Sign><Integer><Decimals><Comma,.>X');
        Run(Observer, V, '<Precision,2:3><Sign><Integer><Decimals><Comma,.><Comma,,>');
        Run(Observer, V, '<Precision,2:3><Sign><Integer><Decimals><Comma,..>');
        Run(Observer, V, '<Precision,2:3><Sign><Integer><Decimals><Comma,>');
        GlobalLanguage(Lang);
        Observer.Expect('<Precision,2:3><Sign><Integer><Decimals><Comma,.>X', 'err:InvalidFormatString');
        Observer.Expect('<Precision,2:3><Sign><Integer><Decimals><Comma,.><Comma,,>', 'err:InvalidFormatString');
        Observer.Expect('<Precision,2:3><Sign><Integer><Decimals><Comma,..>', 'err:InvalidFormatString');
        Observer.Expect('<Precision,2:3><Sign><Integer><Decimals><Comma,>', 'err:InvalidFormatString');
        Observer.Verify();
    end;

    [Test]
    procedure Integer_1234_Cells3()
    var
        Observer: Codeunit "Probe Observer";
        V: Variant;
        Lang: Integer;
        Int: Integer;
    begin
        Lang := GlobalLanguage();
        GlobalLanguage(1033);
        Int := 1234;
        V := Int;
        Run(Observer, V, '<Precision,2:3><Comma,.><Sign><Integer><Decimals>');
        Run(Observer, V, '<Precision,2:3><Sign><Comma,.><Integer><Decimals>');
        Run(Observer, V, '<Precision,2:3><Sign><Integer><Comma,.><Decimals>');
        Run(Observer, V, '<Precision,2:3><Sign><Integer><Comma,.>');
        Run(Observer, V, '<Precision,2:3><Comma,.>');
        Run(Observer, V, '<Precision,2:3><Standard Format,0><Comma,.>');
        Run(Observer, V, '<Precision,2:3><Sign><Integer Thousand><Decimals><Comma,.>');
        GlobalLanguage(Lang);
        Observer.Expect('<Precision,2:3><Comma,.><Sign><Integer><Decimals>', 'err:InvalidFormatString');
        Observer.Expect('<Precision,2:3><Sign><Comma,.><Integer><Decimals>', 'err:InvalidFormatString');
        Observer.Expect('<Precision,2:3><Sign><Integer><Comma,.><Decimals>', 'err:InvalidFormatString');
        Observer.Expect('<Precision,2:3><Sign><Integer><Comma,.>', '1234');
        Observer.Expect('<Precision,2:3><Comma,.>', '');
        Observer.Expect('<Precision,2:3><Standard Format,0><Comma,.>', '1234');
        Observer.Expect('<Precision,2:3><Sign><Integer Thousand><Decimals><Comma,.>', 'err:InvalidFormatString');
        Observer.Verify();
    end;

    [Test]
    procedure Integer_1234_Cells4()
    var
        Observer: Codeunit "Probe Observer";
        V: Variant;
        Lang: Integer;
        Int: Integer;
    begin
        Lang := GlobalLanguage();
        GlobalLanguage(1033);
        Int := 1234;
        V := Int;
        Run(Observer, V, '<Precision,1:4><Sign><Integer><Decimals><Comma,.>');
        Run(Observer, V, '<Precision,0:0><Sign><Integer><Decimals><Comma,.>');
        Run(Observer, V, '<Sign><Integer><Decimals><Comma,.>');
        Run(Observer, V, '<Integer><Comma,.>');
        Run(Observer, V, '<Comma,.>');
        Run(Observer, V, '<Decimals><Comma,.>');
        Run(Observer, V, '<Sign><Integer><Decimals,3><Comma,.>');
        GlobalLanguage(Lang);
        Observer.Expect('<Precision,1:4><Sign><Integer><Decimals><Comma,.>', 'err:InvalidFormatString');
        Observer.Expect('<Precision,0:0><Sign><Integer><Decimals><Comma,.>', 'err:InvalidFormatString');
        Observer.Expect('<Sign><Integer><Decimals><Comma,.>', 'err:InvalidFormatString');
        Observer.Expect('<Integer><Comma,.>', '1234');
        Observer.Expect('<Comma,.>', '');
        Observer.Expect('<Decimals><Comma,.>', 'err:InvalidFormatString');
        Observer.Expect('<Sign><Integer><Decimals,3><Comma,.>', 'err:InvalidFormatString');
        Observer.Verify();
    end;

    [Test]
    procedure Integer_Neg1234_Cells1()
    var
        Observer: Codeunit "Probe Observer";
        V: Variant;
        Lang: Integer;
        Int: Integer;
    begin
        Lang := GlobalLanguage();
        GlobalLanguage(1033);
        Int := -1234;
        V := Int;
        Run(Observer, V, '<Precision,2:3><Sign><Integer><Decimals><Comma,.>');
        Run(Observer, V, '<Precision,2:3><Sign><Integer><Decimals><Comma,,>');
        Run(Observer, V, '<Precision,2:3><Sign><Integer><Decimals><Comma, >');
        Run(Observer, V, '<Precision,2:3><Sign><Integer><Decimals><Comma,x>');
        Run(Observer, V, '<Precision,2:3><Sign><Integer><Decimals><Comma,;>');
        Run(Observer, V, '<Precision,2:3><Sign><Integer><Decimals><Comma>');
        Run(Observer, V, '<Comma,.><Precision,2:3><Sign><Integer><Decimals>');
        GlobalLanguage(Lang);
        Observer.Expect('<Precision,2:3><Sign><Integer><Decimals><Comma,.>', 'err:InvalidFormatString');
        Observer.Expect('<Precision,2:3><Sign><Integer><Decimals><Comma,,>', 'err:InvalidFormatString');
        Observer.Expect('<Precision,2:3><Sign><Integer><Decimals><Comma, >', 'err:InvalidFormatString');
        Observer.Expect('<Precision,2:3><Sign><Integer><Decimals><Comma,x>', 'err:InvalidFormatString');
        Observer.Expect('<Precision,2:3><Sign><Integer><Decimals><Comma,;>', 'err:InvalidFormatString');
        Observer.Expect('<Precision,2:3><Sign><Integer><Decimals><Comma>', 'err:InvalidFormatString');
        Observer.Expect('<Comma,.><Precision,2:3><Sign><Integer><Decimals>', 'err:InvalidFormatString');
        Observer.Verify();
    end;

    [Test]
    procedure Integer_Neg1234_Cells2()
    var
        Observer: Codeunit "Probe Observer";
        V: Variant;
        Lang: Integer;
        Int: Integer;
    begin
        Lang := GlobalLanguage();
        GlobalLanguage(1033);
        Int := -1234;
        V := Int;
        Run(Observer, V, '<Precision,2:3><Sign><Integer><Decimals><Comma,.>X');
        Run(Observer, V, '<Precision,2:3><Sign><Integer><Decimals><Comma,.><Comma,,>');
        Run(Observer, V, '<Precision,2:3><Sign><Integer><Decimals><Comma,..>');
        Run(Observer, V, '<Precision,2:3><Sign><Integer><Decimals><Comma,>');
        GlobalLanguage(Lang);
        Observer.Expect('<Precision,2:3><Sign><Integer><Decimals><Comma,.>X', 'err:InvalidFormatString');
        Observer.Expect('<Precision,2:3><Sign><Integer><Decimals><Comma,.><Comma,,>', 'err:InvalidFormatString');
        Observer.Expect('<Precision,2:3><Sign><Integer><Decimals><Comma,..>', 'err:InvalidFormatString');
        Observer.Expect('<Precision,2:3><Sign><Integer><Decimals><Comma,>', 'err:InvalidFormatString');
        Observer.Verify();
    end;

    [Test]
    procedure Integer_Neg1234_Cells3()
    var
        Observer: Codeunit "Probe Observer";
        V: Variant;
        Lang: Integer;
        Int: Integer;
    begin
        Lang := GlobalLanguage();
        GlobalLanguage(1033);
        Int := -1234;
        V := Int;
        Run(Observer, V, '<Precision,2:3><Comma,.><Sign><Integer><Decimals>');
        Run(Observer, V, '<Precision,2:3><Sign><Comma,.><Integer><Decimals>');
        Run(Observer, V, '<Precision,2:3><Sign><Integer><Comma,.><Decimals>');
        Run(Observer, V, '<Precision,2:3><Sign><Integer><Comma,.>');
        Run(Observer, V, '<Precision,2:3><Comma,.>');
        Run(Observer, V, '<Precision,2:3><Standard Format,0><Comma,.>');
        Run(Observer, V, '<Precision,2:3><Sign><Integer Thousand><Decimals><Comma,.>');
        GlobalLanguage(Lang);
        Observer.Expect('<Precision,2:3><Comma,.><Sign><Integer><Decimals>', 'err:InvalidFormatString');
        Observer.Expect('<Precision,2:3><Sign><Comma,.><Integer><Decimals>', 'err:InvalidFormatString');
        Observer.Expect('<Precision,2:3><Sign><Integer><Comma,.><Decimals>', 'err:InvalidFormatString');
        Observer.Expect('<Precision,2:3><Sign><Integer><Comma,.>', '-1234');
        Observer.Expect('<Precision,2:3><Comma,.>', '');
        Observer.Expect('<Precision,2:3><Standard Format,0><Comma,.>', '-1234');
        Observer.Expect('<Precision,2:3><Sign><Integer Thousand><Decimals><Comma,.>', 'err:InvalidFormatString');
        Observer.Verify();
    end;

    [Test]
    procedure Integer_Neg1234_Cells4()
    var
        Observer: Codeunit "Probe Observer";
        V: Variant;
        Lang: Integer;
        Int: Integer;
    begin
        Lang := GlobalLanguage();
        GlobalLanguage(1033);
        Int := -1234;
        V := Int;
        Run(Observer, V, '<Precision,1:4><Sign><Integer><Decimals><Comma,.>');
        Run(Observer, V, '<Precision,0:0><Sign><Integer><Decimals><Comma,.>');
        Run(Observer, V, '<Sign><Integer><Decimals><Comma,.>');
        Run(Observer, V, '<Integer><Comma,.>');
        Run(Observer, V, '<Comma,.>');
        Run(Observer, V, '<Decimals><Comma,.>');
        Run(Observer, V, '<Sign><Integer><Decimals,3><Comma,.>');
        GlobalLanguage(Lang);
        Observer.Expect('<Precision,1:4><Sign><Integer><Decimals><Comma,.>', 'err:InvalidFormatString');
        Observer.Expect('<Precision,0:0><Sign><Integer><Decimals><Comma,.>', 'err:InvalidFormatString');
        Observer.Expect('<Sign><Integer><Decimals><Comma,.>', 'err:InvalidFormatString');
        Observer.Expect('<Integer><Comma,.>', '1234');
        Observer.Expect('<Comma,.>', '');
        Observer.Expect('<Decimals><Comma,.>', 'err:InvalidFormatString');
        Observer.Expect('<Sign><Integer><Decimals,3><Comma,.>', 'err:InvalidFormatString');
        Observer.Verify();
    end;

    [Test]
    procedure Integer_Zero_Cells1()
    var
        Observer: Codeunit "Probe Observer";
        V: Variant;
        Lang: Integer;
        Int: Integer;
    begin
        Lang := GlobalLanguage();
        GlobalLanguage(1033);
        Int := 0;
        V := Int;
        Run(Observer, V, '<Precision,2:3><Sign><Integer><Decimals><Comma,.>');
        Run(Observer, V, '<Precision,2:3><Sign><Integer><Decimals><Comma,,>');
        Run(Observer, V, '<Precision,2:3><Sign><Integer><Decimals><Comma, >');
        Run(Observer, V, '<Precision,2:3><Sign><Integer><Decimals><Comma,x>');
        Run(Observer, V, '<Precision,2:3><Sign><Integer><Decimals><Comma,;>');
        Run(Observer, V, '<Precision,2:3><Sign><Integer><Decimals><Comma>');
        Run(Observer, V, '<Comma,.><Precision,2:3><Sign><Integer><Decimals>');
        GlobalLanguage(Lang);
        Observer.Expect('<Precision,2:3><Sign><Integer><Decimals><Comma,.>', 'err:InvalidFormatString');
        Observer.Expect('<Precision,2:3><Sign><Integer><Decimals><Comma,,>', 'err:InvalidFormatString');
        Observer.Expect('<Precision,2:3><Sign><Integer><Decimals><Comma, >', 'err:InvalidFormatString');
        Observer.Expect('<Precision,2:3><Sign><Integer><Decimals><Comma,x>', 'err:InvalidFormatString');
        Observer.Expect('<Precision,2:3><Sign><Integer><Decimals><Comma,;>', 'err:InvalidFormatString');
        Observer.Expect('<Precision,2:3><Sign><Integer><Decimals><Comma>', 'err:InvalidFormatString');
        Observer.Expect('<Comma,.><Precision,2:3><Sign><Integer><Decimals>', 'err:InvalidFormatString');
        Observer.Verify();
    end;

    [Test]
    procedure Integer_Zero_Cells2()
    var
        Observer: Codeunit "Probe Observer";
        V: Variant;
        Lang: Integer;
        Int: Integer;
    begin
        Lang := GlobalLanguage();
        GlobalLanguage(1033);
        Int := 0;
        V := Int;
        Run(Observer, V, '<Precision,2:3><Sign><Integer><Decimals><Comma,.>X');
        Run(Observer, V, '<Precision,2:3><Sign><Integer><Decimals><Comma,.><Comma,,>');
        Run(Observer, V, '<Precision,2:3><Sign><Integer><Decimals><Comma,..>');
        Run(Observer, V, '<Precision,2:3><Sign><Integer><Decimals><Comma,>');
        GlobalLanguage(Lang);
        Observer.Expect('<Precision,2:3><Sign><Integer><Decimals><Comma,.>X', 'err:InvalidFormatString');
        Observer.Expect('<Precision,2:3><Sign><Integer><Decimals><Comma,.><Comma,,>', 'err:InvalidFormatString');
        Observer.Expect('<Precision,2:3><Sign><Integer><Decimals><Comma,..>', 'err:InvalidFormatString');
        Observer.Expect('<Precision,2:3><Sign><Integer><Decimals><Comma,>', 'err:InvalidFormatString');
        Observer.Verify();
    end;

    [Test]
    procedure Integer_Zero_Cells3()
    var
        Observer: Codeunit "Probe Observer";
        V: Variant;
        Lang: Integer;
        Int: Integer;
    begin
        Lang := GlobalLanguage();
        GlobalLanguage(1033);
        Int := 0;
        V := Int;
        Run(Observer, V, '<Precision,2:3><Comma,.><Sign><Integer><Decimals>');
        Run(Observer, V, '<Precision,2:3><Sign><Comma,.><Integer><Decimals>');
        Run(Observer, V, '<Precision,2:3><Sign><Integer><Comma,.><Decimals>');
        Run(Observer, V, '<Precision,2:3><Sign><Integer><Comma,.>');
        Run(Observer, V, '<Precision,2:3><Comma,.>');
        Run(Observer, V, '<Precision,2:3><Standard Format,0><Comma,.>');
        Run(Observer, V, '<Precision,2:3><Sign><Integer Thousand><Decimals><Comma,.>');
        GlobalLanguage(Lang);
        Observer.Expect('<Precision,2:3><Comma,.><Sign><Integer><Decimals>', 'err:InvalidFormatString');
        Observer.Expect('<Precision,2:3><Sign><Comma,.><Integer><Decimals>', 'err:InvalidFormatString');
        Observer.Expect('<Precision,2:3><Sign><Integer><Comma,.><Decimals>', 'err:InvalidFormatString');
        Observer.Expect('<Precision,2:3><Sign><Integer><Comma,.>', '0');
        Observer.Expect('<Precision,2:3><Comma,.>', '');
        Observer.Expect('<Precision,2:3><Standard Format,0><Comma,.>', '0');
        Observer.Expect('<Precision,2:3><Sign><Integer Thousand><Decimals><Comma,.>', 'err:InvalidFormatString');
        Observer.Verify();
    end;

    [Test]
    procedure Integer_Zero_Cells4()
    var
        Observer: Codeunit "Probe Observer";
        V: Variant;
        Lang: Integer;
        Int: Integer;
    begin
        Lang := GlobalLanguage();
        GlobalLanguage(1033);
        Int := 0;
        V := Int;
        Run(Observer, V, '<Precision,1:4><Sign><Integer><Decimals><Comma,.>');
        Run(Observer, V, '<Precision,0:0><Sign><Integer><Decimals><Comma,.>');
        Run(Observer, V, '<Sign><Integer><Decimals><Comma,.>');
        Run(Observer, V, '<Integer><Comma,.>');
        Run(Observer, V, '<Comma,.>');
        Run(Observer, V, '<Decimals><Comma,.>');
        Run(Observer, V, '<Sign><Integer><Decimals,3><Comma,.>');
        GlobalLanguage(Lang);
        Observer.Expect('<Precision,1:4><Sign><Integer><Decimals><Comma,.>', 'err:InvalidFormatString');
        Observer.Expect('<Precision,0:0><Sign><Integer><Decimals><Comma,.>', 'err:InvalidFormatString');
        Observer.Expect('<Sign><Integer><Decimals><Comma,.>', 'err:InvalidFormatString');
        Observer.Expect('<Integer><Comma,.>', '0');
        Observer.Expect('<Comma,.>', '');
        Observer.Expect('<Decimals><Comma,.>', 'err:InvalidFormatString');
        Observer.Expect('<Sign><Integer><Decimals,3><Comma,.>', 'err:InvalidFormatString');
        Observer.Verify();
    end;

    [Test]
    procedure Integer_Max_Cells1()
    var
        Observer: Codeunit "Probe Observer";
        V: Variant;
        Lang: Integer;
        Int: Integer;
    begin
        Lang := GlobalLanguage();
        GlobalLanguage(1033);
        Int := 2147483647;
        V := Int;
        Run(Observer, V, '<Precision,2:3><Sign><Integer><Decimals><Comma,.>');
        Run(Observer, V, '<Precision,2:3><Sign><Integer><Decimals><Comma,,>');
        Run(Observer, V, '<Precision,2:3><Sign><Integer><Decimals><Comma, >');
        Run(Observer, V, '<Precision,2:3><Sign><Integer><Decimals><Comma,x>');
        Run(Observer, V, '<Precision,2:3><Sign><Integer><Decimals><Comma,;>');
        Run(Observer, V, '<Precision,2:3><Sign><Integer><Decimals><Comma>');
        Run(Observer, V, '<Comma,.><Precision,2:3><Sign><Integer><Decimals>');
        GlobalLanguage(Lang);
        Observer.Expect('<Precision,2:3><Sign><Integer><Decimals><Comma,.>', 'err:InvalidFormatString');
        Observer.Expect('<Precision,2:3><Sign><Integer><Decimals><Comma,,>', 'err:InvalidFormatString');
        Observer.Expect('<Precision,2:3><Sign><Integer><Decimals><Comma, >', 'err:InvalidFormatString');
        Observer.Expect('<Precision,2:3><Sign><Integer><Decimals><Comma,x>', 'err:InvalidFormatString');
        Observer.Expect('<Precision,2:3><Sign><Integer><Decimals><Comma,;>', 'err:InvalidFormatString');
        Observer.Expect('<Precision,2:3><Sign><Integer><Decimals><Comma>', 'err:InvalidFormatString');
        Observer.Expect('<Comma,.><Precision,2:3><Sign><Integer><Decimals>', 'err:InvalidFormatString');
        Observer.Verify();
    end;

    [Test]
    procedure Integer_Max_Cells2()
    var
        Observer: Codeunit "Probe Observer";
        V: Variant;
        Lang: Integer;
        Int: Integer;
    begin
        Lang := GlobalLanguage();
        GlobalLanguage(1033);
        Int := 2147483647;
        V := Int;
        Run(Observer, V, '<Precision,2:3><Sign><Integer><Decimals><Comma,.>X');
        Run(Observer, V, '<Precision,2:3><Sign><Integer><Decimals><Comma,.><Comma,,>');
        Run(Observer, V, '<Precision,2:3><Sign><Integer><Decimals><Comma,..>');
        Run(Observer, V, '<Precision,2:3><Sign><Integer><Decimals><Comma,>');
        GlobalLanguage(Lang);
        Observer.Expect('<Precision,2:3><Sign><Integer><Decimals><Comma,.>X', 'err:InvalidFormatString');
        Observer.Expect('<Precision,2:3><Sign><Integer><Decimals><Comma,.><Comma,,>', 'err:InvalidFormatString');
        Observer.Expect('<Precision,2:3><Sign><Integer><Decimals><Comma,..>', 'err:InvalidFormatString');
        Observer.Expect('<Precision,2:3><Sign><Integer><Decimals><Comma,>', 'err:InvalidFormatString');
        Observer.Verify();
    end;

    [Test]
    procedure Integer_Max_Cells3()
    var
        Observer: Codeunit "Probe Observer";
        V: Variant;
        Lang: Integer;
        Int: Integer;
    begin
        Lang := GlobalLanguage();
        GlobalLanguage(1033);
        Int := 2147483647;
        V := Int;
        Run(Observer, V, '<Precision,2:3><Comma,.><Sign><Integer><Decimals>');
        Run(Observer, V, '<Precision,2:3><Sign><Comma,.><Integer><Decimals>');
        Run(Observer, V, '<Precision,2:3><Sign><Integer><Comma,.><Decimals>');
        Run(Observer, V, '<Precision,2:3><Sign><Integer><Comma,.>');
        Run(Observer, V, '<Precision,2:3><Comma,.>');
        Run(Observer, V, '<Precision,2:3><Standard Format,0><Comma,.>');
        Run(Observer, V, '<Precision,2:3><Sign><Integer Thousand><Decimals><Comma,.>');
        GlobalLanguage(Lang);
        Observer.Expect('<Precision,2:3><Comma,.><Sign><Integer><Decimals>', 'err:InvalidFormatString');
        Observer.Expect('<Precision,2:3><Sign><Comma,.><Integer><Decimals>', 'err:InvalidFormatString');
        Observer.Expect('<Precision,2:3><Sign><Integer><Comma,.><Decimals>', 'err:InvalidFormatString');
        Observer.Expect('<Precision,2:3><Sign><Integer><Comma,.>', '2147483647');
        Observer.Expect('<Precision,2:3><Comma,.>', '');
        Observer.Expect('<Precision,2:3><Standard Format,0><Comma,.>', '2147483647');
        Observer.Expect('<Precision,2:3><Sign><Integer Thousand><Decimals><Comma,.>', 'err:InvalidFormatString');
        Observer.Verify();
    end;

    [Test]
    procedure Integer_Max_Cells4()
    var
        Observer: Codeunit "Probe Observer";
        V: Variant;
        Lang: Integer;
        Int: Integer;
    begin
        Lang := GlobalLanguage();
        GlobalLanguage(1033);
        Int := 2147483647;
        V := Int;
        Run(Observer, V, '<Precision,1:4><Sign><Integer><Decimals><Comma,.>');
        Run(Observer, V, '<Precision,0:0><Sign><Integer><Decimals><Comma,.>');
        Run(Observer, V, '<Sign><Integer><Decimals><Comma,.>');
        Run(Observer, V, '<Integer><Comma,.>');
        Run(Observer, V, '<Comma,.>');
        Run(Observer, V, '<Decimals><Comma,.>');
        Run(Observer, V, '<Sign><Integer><Decimals,3><Comma,.>');
        GlobalLanguage(Lang);
        Observer.Expect('<Precision,1:4><Sign><Integer><Decimals><Comma,.>', 'err:InvalidFormatString');
        Observer.Expect('<Precision,0:0><Sign><Integer><Decimals><Comma,.>', 'err:InvalidFormatString');
        Observer.Expect('<Sign><Integer><Decimals><Comma,.>', 'err:InvalidFormatString');
        Observer.Expect('<Integer><Comma,.>', '2147483647');
        Observer.Expect('<Comma,.>', '');
        Observer.Expect('<Decimals><Comma,.>', 'err:InvalidFormatString');
        Observer.Expect('<Sign><Integer><Decimals,3><Comma,.>', 'err:InvalidFormatString');
        Observer.Verify();
    end;

    [Test]
    procedure BigInteger_1234_Cells1()
    var
        Observer: Codeunit "Probe Observer";
        V: Variant;
        Lang: Integer;
        Big: BigInteger;
    begin
        Lang := GlobalLanguage();
        GlobalLanguage(1033);
        Big := 1234;
        V := Big;
        Run(Observer, V, '<Precision,2:3><Sign><Integer><Decimals><Comma,.>');
        Run(Observer, V, '<Precision,2:3><Sign><Integer><Decimals><Comma,,>');
        Run(Observer, V, '<Precision,2:3><Sign><Integer><Decimals><Comma, >');
        Run(Observer, V, '<Precision,2:3><Sign><Integer><Decimals><Comma,x>');
        Run(Observer, V, '<Precision,2:3><Sign><Integer><Decimals><Comma,;>');
        Run(Observer, V, '<Precision,2:3><Sign><Integer><Decimals><Comma>');
        Run(Observer, V, '<Comma,.><Precision,2:3><Sign><Integer><Decimals>');
        GlobalLanguage(Lang);
        Observer.Expect('<Precision,2:3><Sign><Integer><Decimals><Comma,.>', 'err:InvalidFormatString');
        Observer.Expect('<Precision,2:3><Sign><Integer><Decimals><Comma,,>', 'err:InvalidFormatString');
        Observer.Expect('<Precision,2:3><Sign><Integer><Decimals><Comma, >', 'err:InvalidFormatString');
        Observer.Expect('<Precision,2:3><Sign><Integer><Decimals><Comma,x>', 'err:InvalidFormatString');
        Observer.Expect('<Precision,2:3><Sign><Integer><Decimals><Comma,;>', 'err:InvalidFormatString');
        Observer.Expect('<Precision,2:3><Sign><Integer><Decimals><Comma>', 'err:InvalidFormatString');
        Observer.Expect('<Comma,.><Precision,2:3><Sign><Integer><Decimals>', 'err:InvalidFormatString');
        Observer.Verify();
    end;

    [Test]
    procedure BigInteger_1234_Cells2()
    var
        Observer: Codeunit "Probe Observer";
        V: Variant;
        Lang: Integer;
        Big: BigInteger;
    begin
        Lang := GlobalLanguage();
        GlobalLanguage(1033);
        Big := 1234;
        V := Big;
        Run(Observer, V, '<Precision,2:3><Sign><Integer><Decimals><Comma,.>X');
        Run(Observer, V, '<Precision,2:3><Sign><Integer><Decimals><Comma,.><Comma,,>');
        Run(Observer, V, '<Precision,2:3><Sign><Integer><Decimals><Comma,..>');
        Run(Observer, V, '<Precision,2:3><Sign><Integer><Decimals><Comma,>');
        GlobalLanguage(Lang);
        Observer.Expect('<Precision,2:3><Sign><Integer><Decimals><Comma,.>X', 'err:InvalidFormatString');
        Observer.Expect('<Precision,2:3><Sign><Integer><Decimals><Comma,.><Comma,,>', 'err:InvalidFormatString');
        Observer.Expect('<Precision,2:3><Sign><Integer><Decimals><Comma,..>', 'err:InvalidFormatString');
        Observer.Expect('<Precision,2:3><Sign><Integer><Decimals><Comma,>', 'err:InvalidFormatString');
        Observer.Verify();
    end;

    [Test]
    procedure BigInteger_1234_Cells3()
    var
        Observer: Codeunit "Probe Observer";
        V: Variant;
        Lang: Integer;
        Big: BigInteger;
    begin
        Lang := GlobalLanguage();
        GlobalLanguage(1033);
        Big := 1234;
        V := Big;
        Run(Observer, V, '<Precision,2:3><Comma,.><Sign><Integer><Decimals>');
        Run(Observer, V, '<Precision,2:3><Sign><Comma,.><Integer><Decimals>');
        Run(Observer, V, '<Precision,2:3><Sign><Integer><Comma,.><Decimals>');
        Run(Observer, V, '<Precision,2:3><Sign><Integer><Comma,.>');
        Run(Observer, V, '<Precision,2:3><Comma,.>');
        Run(Observer, V, '<Precision,2:3><Standard Format,0><Comma,.>');
        Run(Observer, V, '<Precision,2:3><Sign><Integer Thousand><Decimals><Comma,.>');
        GlobalLanguage(Lang);
        Observer.Expect('<Precision,2:3><Comma,.><Sign><Integer><Decimals>', 'err:InvalidFormatString');
        Observer.Expect('<Precision,2:3><Sign><Comma,.><Integer><Decimals>', 'err:InvalidFormatString');
        Observer.Expect('<Precision,2:3><Sign><Integer><Comma,.><Decimals>', 'err:InvalidFormatString');
        Observer.Expect('<Precision,2:3><Sign><Integer><Comma,.>', '1234');
        Observer.Expect('<Precision,2:3><Comma,.>', '');
        Observer.Expect('<Precision,2:3><Standard Format,0><Comma,.>', '1234');
        Observer.Expect('<Precision,2:3><Sign><Integer Thousand><Decimals><Comma,.>', 'err:InvalidFormatString');
        Observer.Verify();
    end;

    [Test]
    procedure BigInteger_1234_Cells4()
    var
        Observer: Codeunit "Probe Observer";
        V: Variant;
        Lang: Integer;
        Big: BigInteger;
    begin
        Lang := GlobalLanguage();
        GlobalLanguage(1033);
        Big := 1234;
        V := Big;
        Run(Observer, V, '<Precision,1:4><Sign><Integer><Decimals><Comma,.>');
        Run(Observer, V, '<Precision,0:0><Sign><Integer><Decimals><Comma,.>');
        Run(Observer, V, '<Sign><Integer><Decimals><Comma,.>');
        Run(Observer, V, '<Integer><Comma,.>');
        Run(Observer, V, '<Comma,.>');
        Run(Observer, V, '<Decimals><Comma,.>');
        Run(Observer, V, '<Sign><Integer><Decimals,3><Comma,.>');
        GlobalLanguage(Lang);
        Observer.Expect('<Precision,1:4><Sign><Integer><Decimals><Comma,.>', 'err:InvalidFormatString');
        Observer.Expect('<Precision,0:0><Sign><Integer><Decimals><Comma,.>', 'err:InvalidFormatString');
        Observer.Expect('<Sign><Integer><Decimals><Comma,.>', 'err:InvalidFormatString');
        Observer.Expect('<Integer><Comma,.>', '1234');
        Observer.Expect('<Comma,.>', '');
        Observer.Expect('<Decimals><Comma,.>', 'err:InvalidFormatString');
        Observer.Expect('<Sign><Integer><Decimals,3><Comma,.>', 'err:InvalidFormatString');
        Observer.Verify();
    end;

    [Test]
    procedure BigInteger_Neg1234_Cells1()
    var
        Observer: Codeunit "Probe Observer";
        V: Variant;
        Lang: Integer;
        Big: BigInteger;
    begin
        Lang := GlobalLanguage();
        GlobalLanguage(1033);
        Big := -1234;
        V := Big;
        Run(Observer, V, '<Precision,2:3><Sign><Integer><Decimals><Comma,.>');
        Run(Observer, V, '<Precision,2:3><Sign><Integer><Decimals><Comma,,>');
        Run(Observer, V, '<Precision,2:3><Sign><Integer><Decimals><Comma, >');
        Run(Observer, V, '<Precision,2:3><Sign><Integer><Decimals><Comma,x>');
        Run(Observer, V, '<Precision,2:3><Sign><Integer><Decimals><Comma,;>');
        Run(Observer, V, '<Precision,2:3><Sign><Integer><Decimals><Comma>');
        Run(Observer, V, '<Comma,.><Precision,2:3><Sign><Integer><Decimals>');
        GlobalLanguage(Lang);
        Observer.Expect('<Precision,2:3><Sign><Integer><Decimals><Comma,.>', 'err:InvalidFormatString');
        Observer.Expect('<Precision,2:3><Sign><Integer><Decimals><Comma,,>', 'err:InvalidFormatString');
        Observer.Expect('<Precision,2:3><Sign><Integer><Decimals><Comma, >', 'err:InvalidFormatString');
        Observer.Expect('<Precision,2:3><Sign><Integer><Decimals><Comma,x>', 'err:InvalidFormatString');
        Observer.Expect('<Precision,2:3><Sign><Integer><Decimals><Comma,;>', 'err:InvalidFormatString');
        Observer.Expect('<Precision,2:3><Sign><Integer><Decimals><Comma>', 'err:InvalidFormatString');
        Observer.Expect('<Comma,.><Precision,2:3><Sign><Integer><Decimals>', 'err:InvalidFormatString');
        Observer.Verify();
    end;

    [Test]
    procedure BigInteger_Neg1234_Cells2()
    var
        Observer: Codeunit "Probe Observer";
        V: Variant;
        Lang: Integer;
        Big: BigInteger;
    begin
        Lang := GlobalLanguage();
        GlobalLanguage(1033);
        Big := -1234;
        V := Big;
        Run(Observer, V, '<Precision,2:3><Sign><Integer><Decimals><Comma,.>X');
        Run(Observer, V, '<Precision,2:3><Sign><Integer><Decimals><Comma,.><Comma,,>');
        Run(Observer, V, '<Precision,2:3><Sign><Integer><Decimals><Comma,..>');
        Run(Observer, V, '<Precision,2:3><Sign><Integer><Decimals><Comma,>');
        GlobalLanguage(Lang);
        Observer.Expect('<Precision,2:3><Sign><Integer><Decimals><Comma,.>X', 'err:InvalidFormatString');
        Observer.Expect('<Precision,2:3><Sign><Integer><Decimals><Comma,.><Comma,,>', 'err:InvalidFormatString');
        Observer.Expect('<Precision,2:3><Sign><Integer><Decimals><Comma,..>', 'err:InvalidFormatString');
        Observer.Expect('<Precision,2:3><Sign><Integer><Decimals><Comma,>', 'err:InvalidFormatString');
        Observer.Verify();
    end;

    [Test]
    procedure BigInteger_Neg1234_Cells3()
    var
        Observer: Codeunit "Probe Observer";
        V: Variant;
        Lang: Integer;
        Big: BigInteger;
    begin
        Lang := GlobalLanguage();
        GlobalLanguage(1033);
        Big := -1234;
        V := Big;
        Run(Observer, V, '<Precision,2:3><Comma,.><Sign><Integer><Decimals>');
        Run(Observer, V, '<Precision,2:3><Sign><Comma,.><Integer><Decimals>');
        Run(Observer, V, '<Precision,2:3><Sign><Integer><Comma,.><Decimals>');
        Run(Observer, V, '<Precision,2:3><Sign><Integer><Comma,.>');
        Run(Observer, V, '<Precision,2:3><Comma,.>');
        Run(Observer, V, '<Precision,2:3><Standard Format,0><Comma,.>');
        Run(Observer, V, '<Precision,2:3><Sign><Integer Thousand><Decimals><Comma,.>');
        GlobalLanguage(Lang);
        Observer.Expect('<Precision,2:3><Comma,.><Sign><Integer><Decimals>', 'err:InvalidFormatString');
        Observer.Expect('<Precision,2:3><Sign><Comma,.><Integer><Decimals>', 'err:InvalidFormatString');
        Observer.Expect('<Precision,2:3><Sign><Integer><Comma,.><Decimals>', 'err:InvalidFormatString');
        Observer.Expect('<Precision,2:3><Sign><Integer><Comma,.>', '-1234');
        Observer.Expect('<Precision,2:3><Comma,.>', '');
        Observer.Expect('<Precision,2:3><Standard Format,0><Comma,.>', '-1234');
        Observer.Expect('<Precision,2:3><Sign><Integer Thousand><Decimals><Comma,.>', 'err:InvalidFormatString');
        Observer.Verify();
    end;

    [Test]
    procedure BigInteger_Neg1234_Cells4()
    var
        Observer: Codeunit "Probe Observer";
        V: Variant;
        Lang: Integer;
        Big: BigInteger;
    begin
        Lang := GlobalLanguage();
        GlobalLanguage(1033);
        Big := -1234;
        V := Big;
        Run(Observer, V, '<Precision,1:4><Sign><Integer><Decimals><Comma,.>');
        Run(Observer, V, '<Precision,0:0><Sign><Integer><Decimals><Comma,.>');
        Run(Observer, V, '<Sign><Integer><Decimals><Comma,.>');
        Run(Observer, V, '<Integer><Comma,.>');
        Run(Observer, V, '<Comma,.>');
        Run(Observer, V, '<Decimals><Comma,.>');
        Run(Observer, V, '<Sign><Integer><Decimals,3><Comma,.>');
        GlobalLanguage(Lang);
        Observer.Expect('<Precision,1:4><Sign><Integer><Decimals><Comma,.>', 'err:InvalidFormatString');
        Observer.Expect('<Precision,0:0><Sign><Integer><Decimals><Comma,.>', 'err:InvalidFormatString');
        Observer.Expect('<Sign><Integer><Decimals><Comma,.>', 'err:InvalidFormatString');
        Observer.Expect('<Integer><Comma,.>', '1234');
        Observer.Expect('<Comma,.>', '');
        Observer.Expect('<Decimals><Comma,.>', 'err:InvalidFormatString');
        Observer.Expect('<Sign><Integer><Decimals,3><Comma,.>', 'err:InvalidFormatString');
        Observer.Verify();
    end;

    [Test]
    procedure BigInteger_Zero_Cells1()
    var
        Observer: Codeunit "Probe Observer";
        V: Variant;
        Lang: Integer;
        Big: BigInteger;
    begin
        Lang := GlobalLanguage();
        GlobalLanguage(1033);
        Big := 0;
        V := Big;
        Run(Observer, V, '<Precision,2:3><Sign><Integer><Decimals><Comma,.>');
        Run(Observer, V, '<Precision,2:3><Sign><Integer><Decimals><Comma,,>');
        Run(Observer, V, '<Precision,2:3><Sign><Integer><Decimals><Comma, >');
        Run(Observer, V, '<Precision,2:3><Sign><Integer><Decimals><Comma,x>');
        Run(Observer, V, '<Precision,2:3><Sign><Integer><Decimals><Comma,;>');
        Run(Observer, V, '<Precision,2:3><Sign><Integer><Decimals><Comma>');
        Run(Observer, V, '<Comma,.><Precision,2:3><Sign><Integer><Decimals>');
        GlobalLanguage(Lang);
        Observer.Expect('<Precision,2:3><Sign><Integer><Decimals><Comma,.>', 'err:InvalidFormatString');
        Observer.Expect('<Precision,2:3><Sign><Integer><Decimals><Comma,,>', 'err:InvalidFormatString');
        Observer.Expect('<Precision,2:3><Sign><Integer><Decimals><Comma, >', 'err:InvalidFormatString');
        Observer.Expect('<Precision,2:3><Sign><Integer><Decimals><Comma,x>', 'err:InvalidFormatString');
        Observer.Expect('<Precision,2:3><Sign><Integer><Decimals><Comma,;>', 'err:InvalidFormatString');
        Observer.Expect('<Precision,2:3><Sign><Integer><Decimals><Comma>', 'err:InvalidFormatString');
        Observer.Expect('<Comma,.><Precision,2:3><Sign><Integer><Decimals>', 'err:InvalidFormatString');
        Observer.Verify();
    end;

    [Test]
    procedure BigInteger_Zero_Cells2()
    var
        Observer: Codeunit "Probe Observer";
        V: Variant;
        Lang: Integer;
        Big: BigInteger;
    begin
        Lang := GlobalLanguage();
        GlobalLanguage(1033);
        Big := 0;
        V := Big;
        Run(Observer, V, '<Precision,2:3><Sign><Integer><Decimals><Comma,.>X');
        Run(Observer, V, '<Precision,2:3><Sign><Integer><Decimals><Comma,.><Comma,,>');
        Run(Observer, V, '<Precision,2:3><Sign><Integer><Decimals><Comma,..>');
        Run(Observer, V, '<Precision,2:3><Sign><Integer><Decimals><Comma,>');
        GlobalLanguage(Lang);
        Observer.Expect('<Precision,2:3><Sign><Integer><Decimals><Comma,.>X', 'err:InvalidFormatString');
        Observer.Expect('<Precision,2:3><Sign><Integer><Decimals><Comma,.><Comma,,>', 'err:InvalidFormatString');
        Observer.Expect('<Precision,2:3><Sign><Integer><Decimals><Comma,..>', 'err:InvalidFormatString');
        Observer.Expect('<Precision,2:3><Sign><Integer><Decimals><Comma,>', 'err:InvalidFormatString');
        Observer.Verify();
    end;

    [Test]
    procedure BigInteger_Zero_Cells3()
    var
        Observer: Codeunit "Probe Observer";
        V: Variant;
        Lang: Integer;
        Big: BigInteger;
    begin
        Lang := GlobalLanguage();
        GlobalLanguage(1033);
        Big := 0;
        V := Big;
        Run(Observer, V, '<Precision,2:3><Comma,.><Sign><Integer><Decimals>');
        Run(Observer, V, '<Precision,2:3><Sign><Comma,.><Integer><Decimals>');
        Run(Observer, V, '<Precision,2:3><Sign><Integer><Comma,.><Decimals>');
        Run(Observer, V, '<Precision,2:3><Sign><Integer><Comma,.>');
        Run(Observer, V, '<Precision,2:3><Comma,.>');
        Run(Observer, V, '<Precision,2:3><Standard Format,0><Comma,.>');
        Run(Observer, V, '<Precision,2:3><Sign><Integer Thousand><Decimals><Comma,.>');
        GlobalLanguage(Lang);
        Observer.Expect('<Precision,2:3><Comma,.><Sign><Integer><Decimals>', 'err:InvalidFormatString');
        Observer.Expect('<Precision,2:3><Sign><Comma,.><Integer><Decimals>', 'err:InvalidFormatString');
        Observer.Expect('<Precision,2:3><Sign><Integer><Comma,.><Decimals>', 'err:InvalidFormatString');
        Observer.Expect('<Precision,2:3><Sign><Integer><Comma,.>', '0');
        Observer.Expect('<Precision,2:3><Comma,.>', '');
        Observer.Expect('<Precision,2:3><Standard Format,0><Comma,.>', '0');
        Observer.Expect('<Precision,2:3><Sign><Integer Thousand><Decimals><Comma,.>', 'err:InvalidFormatString');
        Observer.Verify();
    end;

    [Test]
    procedure BigInteger_Zero_Cells4()
    var
        Observer: Codeunit "Probe Observer";
        V: Variant;
        Lang: Integer;
        Big: BigInteger;
    begin
        Lang := GlobalLanguage();
        GlobalLanguage(1033);
        Big := 0;
        V := Big;
        Run(Observer, V, '<Precision,1:4><Sign><Integer><Decimals><Comma,.>');
        Run(Observer, V, '<Precision,0:0><Sign><Integer><Decimals><Comma,.>');
        Run(Observer, V, '<Sign><Integer><Decimals><Comma,.>');
        Run(Observer, V, '<Integer><Comma,.>');
        Run(Observer, V, '<Comma,.>');
        Run(Observer, V, '<Decimals><Comma,.>');
        Run(Observer, V, '<Sign><Integer><Decimals,3><Comma,.>');
        GlobalLanguage(Lang);
        Observer.Expect('<Precision,1:4><Sign><Integer><Decimals><Comma,.>', 'err:InvalidFormatString');
        Observer.Expect('<Precision,0:0><Sign><Integer><Decimals><Comma,.>', 'err:InvalidFormatString');
        Observer.Expect('<Sign><Integer><Decimals><Comma,.>', 'err:InvalidFormatString');
        Observer.Expect('<Integer><Comma,.>', '0');
        Observer.Expect('<Comma,.>', '');
        Observer.Expect('<Decimals><Comma,.>', 'err:InvalidFormatString');
        Observer.Expect('<Sign><Integer><Decimals,3><Comma,.>', 'err:InvalidFormatString');
        Observer.Verify();
    end;

    [Test]
    procedure BigInteger_Max_Cells1()
    var
        Observer: Codeunit "Probe Observer";
        V: Variant;
        Lang: Integer;
        Big: BigInteger;
    begin
        Lang := GlobalLanguage();
        GlobalLanguage(1033);
        Big := 9223372036854775807L;
        V := Big;
        Run(Observer, V, '<Precision,2:3><Sign><Integer><Decimals><Comma,.>');
        Run(Observer, V, '<Precision,2:3><Sign><Integer><Decimals><Comma,,>');
        Run(Observer, V, '<Precision,2:3><Sign><Integer><Decimals><Comma, >');
        Run(Observer, V, '<Precision,2:3><Sign><Integer><Decimals><Comma,x>');
        Run(Observer, V, '<Precision,2:3><Sign><Integer><Decimals><Comma,;>');
        Run(Observer, V, '<Precision,2:3><Sign><Integer><Decimals><Comma>');
        Run(Observer, V, '<Comma,.><Precision,2:3><Sign><Integer><Decimals>');
        GlobalLanguage(Lang);
        Observer.Expect('<Precision,2:3><Sign><Integer><Decimals><Comma,.>', 'err:InvalidFormatString');
        Observer.Expect('<Precision,2:3><Sign><Integer><Decimals><Comma,,>', 'err:InvalidFormatString');
        Observer.Expect('<Precision,2:3><Sign><Integer><Decimals><Comma, >', 'err:InvalidFormatString');
        Observer.Expect('<Precision,2:3><Sign><Integer><Decimals><Comma,x>', 'err:InvalidFormatString');
        Observer.Expect('<Precision,2:3><Sign><Integer><Decimals><Comma,;>', 'err:InvalidFormatString');
        Observer.Expect('<Precision,2:3><Sign><Integer><Decimals><Comma>', 'err:InvalidFormatString');
        Observer.Expect('<Comma,.><Precision,2:3><Sign><Integer><Decimals>', 'err:InvalidFormatString');
        Observer.Verify();
    end;

    [Test]
    procedure BigInteger_Max_Cells2()
    var
        Observer: Codeunit "Probe Observer";
        V: Variant;
        Lang: Integer;
        Big: BigInteger;
    begin
        Lang := GlobalLanguage();
        GlobalLanguage(1033);
        Big := 9223372036854775807L;
        V := Big;
        Run(Observer, V, '<Precision,2:3><Sign><Integer><Decimals><Comma,.>X');
        Run(Observer, V, '<Precision,2:3><Sign><Integer><Decimals><Comma,.><Comma,,>');
        Run(Observer, V, '<Precision,2:3><Sign><Integer><Decimals><Comma,..>');
        Run(Observer, V, '<Precision,2:3><Sign><Integer><Decimals><Comma,>');
        GlobalLanguage(Lang);
        Observer.Expect('<Precision,2:3><Sign><Integer><Decimals><Comma,.>X', 'err:InvalidFormatString');
        Observer.Expect('<Precision,2:3><Sign><Integer><Decimals><Comma,.><Comma,,>', 'err:InvalidFormatString');
        Observer.Expect('<Precision,2:3><Sign><Integer><Decimals><Comma,..>', 'err:InvalidFormatString');
        Observer.Expect('<Precision,2:3><Sign><Integer><Decimals><Comma,>', 'err:InvalidFormatString');
        Observer.Verify();
    end;

    [Test]
    procedure BigInteger_Max_Cells3()
    var
        Observer: Codeunit "Probe Observer";
        V: Variant;
        Lang: Integer;
        Big: BigInteger;
    begin
        Lang := GlobalLanguage();
        GlobalLanguage(1033);
        Big := 9223372036854775807L;
        V := Big;
        Run(Observer, V, '<Precision,2:3><Comma,.><Sign><Integer><Decimals>');
        Run(Observer, V, '<Precision,2:3><Sign><Comma,.><Integer><Decimals>');
        Run(Observer, V, '<Precision,2:3><Sign><Integer><Comma,.><Decimals>');
        Run(Observer, V, '<Precision,2:3><Sign><Integer><Comma,.>');
        Run(Observer, V, '<Precision,2:3><Comma,.>');
        Run(Observer, V, '<Precision,2:3><Standard Format,0><Comma,.>');
        Run(Observer, V, '<Precision,2:3><Sign><Integer Thousand><Decimals><Comma,.>');
        GlobalLanguage(Lang);
        Observer.Expect('<Precision,2:3><Comma,.><Sign><Integer><Decimals>', 'err:InvalidFormatString');
        Observer.Expect('<Precision,2:3><Sign><Comma,.><Integer><Decimals>', 'err:InvalidFormatString');
        Observer.Expect('<Precision,2:3><Sign><Integer><Comma,.><Decimals>', 'err:InvalidFormatString');
        Observer.Expect('<Precision,2:3><Sign><Integer><Comma,.>', '9223372036854775807');
        Observer.Expect('<Precision,2:3><Comma,.>', '');
        Observer.Expect('<Precision,2:3><Standard Format,0><Comma,.>', '9223372036854775807');
        Observer.Expect('<Precision,2:3><Sign><Integer Thousand><Decimals><Comma,.>', 'err:InvalidFormatString');
        Observer.Verify();
    end;

    [Test]
    procedure BigInteger_Max_Cells4()
    var
        Observer: Codeunit "Probe Observer";
        V: Variant;
        Lang: Integer;
        Big: BigInteger;
    begin
        Lang := GlobalLanguage();
        GlobalLanguage(1033);
        Big := 9223372036854775807L;
        V := Big;
        Run(Observer, V, '<Precision,1:4><Sign><Integer><Decimals><Comma,.>');
        Run(Observer, V, '<Precision,0:0><Sign><Integer><Decimals><Comma,.>');
        Run(Observer, V, '<Sign><Integer><Decimals><Comma,.>');
        Run(Observer, V, '<Integer><Comma,.>');
        Run(Observer, V, '<Comma,.>');
        Run(Observer, V, '<Decimals><Comma,.>');
        Run(Observer, V, '<Sign><Integer><Decimals,3><Comma,.>');
        GlobalLanguage(Lang);
        Observer.Expect('<Precision,1:4><Sign><Integer><Decimals><Comma,.>', 'err:InvalidFormatString');
        Observer.Expect('<Precision,0:0><Sign><Integer><Decimals><Comma,.>', 'err:InvalidFormatString');
        Observer.Expect('<Sign><Integer><Decimals><Comma,.>', 'err:InvalidFormatString');
        Observer.Expect('<Integer><Comma,.>', '9223372036854775807');
        Observer.Expect('<Comma,.>', '');
        Observer.Expect('<Decimals><Comma,.>', 'err:InvalidFormatString');
        Observer.Expect('<Sign><Integer><Decimals,3><Comma,.>', 'err:InvalidFormatString');
        Observer.Verify();
    end;
}
