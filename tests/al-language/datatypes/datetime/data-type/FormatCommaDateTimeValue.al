// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-format-property
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160)
// Probe: written against BC 27.5, 28.5 and 29.0 (al-runner issue 10006). Format(DateTime, 0, '...<Second dec.><Comma,x>Z'): x replaces the
// decimal point of <Second dec.> (the reporter's ISO-8601 string gives '2024-03-05T14:30:59.123Z' and, with <Comma,,>, '...59,123Z').
// DateTimes with 123, 0, 50 and 999 milliseconds, at midnight and an undefined DateTime (empty text); <Comma,x> in other positions, without
// <Second dec.>, and twice. <Comma> without an argument raises InvalidFormatString. All three versions agree.

codeunit 74383 "FC Comma DateTime"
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
    procedure DateTime_Ms123_Cells1()
    var
        Observer: Codeunit "Probe Observer";
        V: Variant;
        Lang: Integer;
        Dtm: DateTime;
    begin
        Lang := GlobalLanguage();
        GlobalLanguage(1033);
        Dtm := CreateDateTime(DMY2Date(5, 3, 2024), 143059.123T);
        V := Dtm;
        Run(Observer, V, '<Year4>-<Month,2>-<Day,2>T<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Second dec.><Comma,.>');
        Run(Observer, V, '<Year4>-<Month,2>-<Day,2>T<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Second dec.><Comma,,>');
        Run(Observer, V, '<Year4>-<Month,2>-<Day,2>T<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Second dec.><Comma, >');
        Run(Observer, V, '<Year4>-<Month,2>-<Day,2>T<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Second dec.><Comma,x>');
        Run(Observer, V, '<Year4>-<Month,2>-<Day,2>T<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Second dec.><Comma,;>');
        Run(Observer, V, '<Year4>-<Month,2>-<Day,2>T<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Second dec.><Comma>');
        Run(Observer, V, '<Year4>-<Month,2>-<Day,2>T<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Second dec.><Comma,.>Z');
        GlobalLanguage(Lang);
        Observer.Expect('<Year4>-<Month,2>-<Day,2>T<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Second dec.><Comma,.>', '2024-03-05T14:30:59.123');
        Observer.Expect('<Year4>-<Month,2>-<Day,2>T<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Second dec.><Comma,,>', '2024-03-05T14:30:59,123');
        Observer.Expect('<Year4>-<Month,2>-<Day,2>T<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Second dec.><Comma, >', '2024-03-05T14:30:59 123');
        Observer.Expect('<Year4>-<Month,2>-<Day,2>T<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Second dec.><Comma,x>', '2024-03-05T14:30:59x123');
        Observer.Expect('<Year4>-<Month,2>-<Day,2>T<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Second dec.><Comma,;>', '2024-03-05T14:30:59;123');
        Observer.Expect('<Year4>-<Month,2>-<Day,2>T<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Second dec.><Comma>', 'err:InvalidFormatString');
        Observer.Expect('<Year4>-<Month,2>-<Day,2>T<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Second dec.><Comma,.>Z', '2024-03-05T14:30:59.123Z');
        Observer.Verify();
    end;

    [Test]
    procedure DateTime_Ms123_Cells2()
    var
        Observer: Codeunit "Probe Observer";
        V: Variant;
        Lang: Integer;
        Dtm: DateTime;
    begin
        Lang := GlobalLanguage();
        GlobalLanguage(1033);
        Dtm := CreateDateTime(DMY2Date(5, 3, 2024), 143059.123T);
        V := Dtm;
        Run(Observer, V, '<Year4>-<Month,2>-<Day,2>T<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Second dec.>');
        Run(Observer, V, '<Year4>-<Month,2>-<Day,2>T<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Second dec.><Comma,.><Comma,,>');
        GlobalLanguage(Lang);
        Observer.Expect('<Year4>-<Month,2>-<Day,2>T<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Second dec.>', '2024-03-05T14:30:59.123');
        Observer.Expect('<Year4>-<Month,2>-<Day,2>T<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Second dec.><Comma,.><Comma,,>', '2024-03-05T14:30:59,123');
        Observer.Verify();
    end;

    [Test]
    procedure DateTime_Ms123_Cells3()
    var
        Observer: Codeunit "Probe Observer";
        V: Variant;
        Lang: Integer;
        Dtm: DateTime;
    begin
        Lang := GlobalLanguage();
        GlobalLanguage(1033);
        Dtm := CreateDateTime(DMY2Date(5, 3, 2024), 143059.123T);
        V := Dtm;
        Run(Observer, V, '<Year4>-<Month,2>-<Day,2>T<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Comma,.>');
        Run(Observer, V, '<Year4>-<Month,2>-<Day,2>T<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Comma,.>Z');
        Run(Observer, V, '<Comma,.><Year4>-<Month,2>-<Day,2>T<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Second dec.>');
        Run(Observer, V, '<Year4>-<Month,2>-<Day,2>T<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Comma,.><Second dec.>');
        Run(Observer, V, '<Year4>-<Month,2>-<Day,2><Comma,.>T<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Second dec.>');
        Run(Observer, V, '<Year4>-<Month,2>-<Day,2>T<Hours24,2><Filler Character,0>:<Minutes,2><Comma,.>:<Seconds,2><Second dec.>');
        Run(Observer, V, '<Year4><Comma,.>-<Month,2>-<Day,2>');
        GlobalLanguage(Lang);
        Observer.Expect('<Year4>-<Month,2>-<Day,2>T<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Comma,.>', '2024-03-05T14:30:59');
        Observer.Expect('<Year4>-<Month,2>-<Day,2>T<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Comma,.>Z', '2024-03-05T14:30:59Z');
        Observer.Expect('<Comma,.><Year4>-<Month,2>-<Day,2>T<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Second dec.>', '2024-03-05T14:30:59.123');
        Observer.Expect('<Year4>-<Month,2>-<Day,2>T<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Comma,.><Second dec.>', '2024-03-05T14:30:59.123');
        Observer.Expect('<Year4>-<Month,2>-<Day,2><Comma,.>T<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Second dec.>', '2024-03-05T14:30:59.123');
        Observer.Expect('<Year4>-<Month,2>-<Day,2>T<Hours24,2><Filler Character,0>:<Minutes,2><Comma,.>:<Seconds,2><Second dec.>', '2024-03-05T14:30:59.123');
        Observer.Expect('<Year4><Comma,.>-<Month,2>-<Day,2>', '2024-03-05');
        Observer.Verify();
    end;

    [Test]
    procedure DateTime_Ms123_Cells4()
    var
        Observer: Codeunit "Probe Observer";
        V: Variant;
        Lang: Integer;
        Dtm: DateTime;
    begin
        Lang := GlobalLanguage();
        GlobalLanguage(1033);
        Dtm := CreateDateTime(DMY2Date(5, 3, 2024), 143059.123T);
        V := Dtm;
        Run(Observer, V, '<Comma,.>');
        Run(Observer, V, '<Comma>');
        Run(Observer, V, '<Year4>-<Month,2>-<Day,2>T<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Second dec.><Comma,.><Thousands>');
        Run(Observer, V, '<Year4>-<Month,2>-<Day,2>T<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Second dec.>Z<Comma,.>');
        Run(Observer, V, '<Standard Format,0><Comma,.>');
        Run(Observer, V, '<Standard Format,4><Comma,.>');
        GlobalLanguage(Lang);
        Observer.Expect('<Comma,.>', '');
        Observer.Expect('<Comma>', 'err:InvalidFormatString');
        Observer.Expect('<Year4>-<Month,2>-<Day,2>T<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Second dec.><Comma,.><Thousands>', '2024-03-05T14:30:59.123123');
        Observer.Expect('<Year4>-<Month,2>-<Day,2>T<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Second dec.>Z<Comma,.>', '2024-03-05T14:30:59.123Z');
        Observer.Expect('<Standard Format,0><Comma,.>', '03/05/24 02:30 PM');
        Observer.Expect('<Standard Format,4><Comma,.>', 'err:InvalidStandardFormat');
        Observer.Verify();
    end;

    [Test]
    procedure DateTime_Ms0_Cells1()
    var
        Observer: Codeunit "Probe Observer";
        V: Variant;
        Lang: Integer;
        Dtm: DateTime;
    begin
        Lang := GlobalLanguage();
        GlobalLanguage(1033);
        Dtm := CreateDateTime(DMY2Date(5, 3, 2024), 143059T);
        V := Dtm;
        Run(Observer, V, '<Year4>-<Month,2>-<Day,2>T<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Second dec.><Comma,.>');
        Run(Observer, V, '<Year4>-<Month,2>-<Day,2>T<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Second dec.><Comma,,>');
        Run(Observer, V, '<Year4>-<Month,2>-<Day,2>T<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Second dec.><Comma, >');
        Run(Observer, V, '<Year4>-<Month,2>-<Day,2>T<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Second dec.><Comma,x>');
        Run(Observer, V, '<Year4>-<Month,2>-<Day,2>T<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Second dec.><Comma,;>');
        Run(Observer, V, '<Year4>-<Month,2>-<Day,2>T<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Second dec.><Comma>');
        Run(Observer, V, '<Year4>-<Month,2>-<Day,2>T<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Second dec.><Comma,.>Z');
        GlobalLanguage(Lang);
        Observer.Expect('<Year4>-<Month,2>-<Day,2>T<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Second dec.><Comma,.>', '2024-03-05T14:30:59');
        Observer.Expect('<Year4>-<Month,2>-<Day,2>T<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Second dec.><Comma,,>', '2024-03-05T14:30:59');
        Observer.Expect('<Year4>-<Month,2>-<Day,2>T<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Second dec.><Comma, >', '2024-03-05T14:30:59');
        Observer.Expect('<Year4>-<Month,2>-<Day,2>T<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Second dec.><Comma,x>', '2024-03-05T14:30:59');
        Observer.Expect('<Year4>-<Month,2>-<Day,2>T<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Second dec.><Comma,;>', '2024-03-05T14:30:59');
        Observer.Expect('<Year4>-<Month,2>-<Day,2>T<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Second dec.><Comma>', 'err:InvalidFormatString');
        Observer.Expect('<Year4>-<Month,2>-<Day,2>T<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Second dec.><Comma,.>Z', '2024-03-05T14:30:59Z');
        Observer.Verify();
    end;

    [Test]
    procedure DateTime_Ms0_Cells2()
    var
        Observer: Codeunit "Probe Observer";
        V: Variant;
        Lang: Integer;
        Dtm: DateTime;
    begin
        Lang := GlobalLanguage();
        GlobalLanguage(1033);
        Dtm := CreateDateTime(DMY2Date(5, 3, 2024), 143059T);
        V := Dtm;
        Run(Observer, V, '<Year4>-<Month,2>-<Day,2>T<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Second dec.>');
        Run(Observer, V, '<Year4>-<Month,2>-<Day,2>T<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Second dec.><Comma,.><Comma,,>');
        GlobalLanguage(Lang);
        Observer.Expect('<Year4>-<Month,2>-<Day,2>T<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Second dec.>', '2024-03-05T14:30:59');
        Observer.Expect('<Year4>-<Month,2>-<Day,2>T<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Second dec.><Comma,.><Comma,,>', '2024-03-05T14:30:59');
        Observer.Verify();
    end;

    [Test]
    procedure DateTime_Ms0_Cells3()
    var
        Observer: Codeunit "Probe Observer";
        V: Variant;
        Lang: Integer;
        Dtm: DateTime;
    begin
        Lang := GlobalLanguage();
        GlobalLanguage(1033);
        Dtm := CreateDateTime(DMY2Date(5, 3, 2024), 143059T);
        V := Dtm;
        Run(Observer, V, '<Year4>-<Month,2>-<Day,2>T<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Comma,.>');
        Run(Observer, V, '<Year4>-<Month,2>-<Day,2>T<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Comma,.>Z');
        Run(Observer, V, '<Comma,.><Year4>-<Month,2>-<Day,2>T<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Second dec.>');
        Run(Observer, V, '<Year4>-<Month,2>-<Day,2>T<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Comma,.><Second dec.>');
        Run(Observer, V, '<Year4>-<Month,2>-<Day,2><Comma,.>T<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Second dec.>');
        Run(Observer, V, '<Year4>-<Month,2>-<Day,2>T<Hours24,2><Filler Character,0>:<Minutes,2><Comma,.>:<Seconds,2><Second dec.>');
        Run(Observer, V, '<Year4><Comma,.>-<Month,2>-<Day,2>');
        GlobalLanguage(Lang);
        Observer.Expect('<Year4>-<Month,2>-<Day,2>T<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Comma,.>', '2024-03-05T14:30:59');
        Observer.Expect('<Year4>-<Month,2>-<Day,2>T<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Comma,.>Z', '2024-03-05T14:30:59Z');
        Observer.Expect('<Comma,.><Year4>-<Month,2>-<Day,2>T<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Second dec.>', '2024-03-05T14:30:59');
        Observer.Expect('<Year4>-<Month,2>-<Day,2>T<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Comma,.><Second dec.>', '2024-03-05T14:30:59');
        Observer.Expect('<Year4>-<Month,2>-<Day,2><Comma,.>T<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Second dec.>', '2024-03-05T14:30:59');
        Observer.Expect('<Year4>-<Month,2>-<Day,2>T<Hours24,2><Filler Character,0>:<Minutes,2><Comma,.>:<Seconds,2><Second dec.>', '2024-03-05T14:30:59');
        Observer.Expect('<Year4><Comma,.>-<Month,2>-<Day,2>', '2024-03-05');
        Observer.Verify();
    end;

    [Test]
    procedure DateTime_Ms0_Cells4()
    var
        Observer: Codeunit "Probe Observer";
        V: Variant;
        Lang: Integer;
        Dtm: DateTime;
    begin
        Lang := GlobalLanguage();
        GlobalLanguage(1033);
        Dtm := CreateDateTime(DMY2Date(5, 3, 2024), 143059T);
        V := Dtm;
        Run(Observer, V, '<Comma,.>');
        Run(Observer, V, '<Comma>');
        Run(Observer, V, '<Year4>-<Month,2>-<Day,2>T<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Second dec.><Comma,.><Thousands>');
        Run(Observer, V, '<Year4>-<Month,2>-<Day,2>T<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Second dec.>Z<Comma,.>');
        Run(Observer, V, '<Standard Format,0><Comma,.>');
        Run(Observer, V, '<Standard Format,4><Comma,.>');
        GlobalLanguage(Lang);
        Observer.Expect('<Comma,.>', '');
        Observer.Expect('<Comma>', 'err:InvalidFormatString');
        Observer.Expect('<Year4>-<Month,2>-<Day,2>T<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Second dec.><Comma,.><Thousands>', '2024-03-05T14:30:590');
        Observer.Expect('<Year4>-<Month,2>-<Day,2>T<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Second dec.>Z<Comma,.>', '2024-03-05T14:30:59Z');
        Observer.Expect('<Standard Format,0><Comma,.>', '03/05/24 02:30 PM');
        Observer.Expect('<Standard Format,4><Comma,.>', 'err:InvalidStandardFormat');
        Observer.Verify();
    end;

    [Test]
    procedure DateTime_Ms50_Cells1()
    var
        Observer: Codeunit "Probe Observer";
        V: Variant;
        Lang: Integer;
        Dtm: DateTime;
    begin
        Lang := GlobalLanguage();
        GlobalLanguage(1033);
        Dtm := CreateDateTime(DMY2Date(5, 3, 2024), 090500.05T);
        V := Dtm;
        Run(Observer, V, '<Year4>-<Month,2>-<Day,2>T<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Second dec.><Comma,.>');
        Run(Observer, V, '<Year4>-<Month,2>-<Day,2>T<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Second dec.><Comma,,>');
        Run(Observer, V, '<Year4>-<Month,2>-<Day,2>T<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Second dec.><Comma, >');
        Run(Observer, V, '<Year4>-<Month,2>-<Day,2>T<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Second dec.><Comma,x>');
        Run(Observer, V, '<Year4>-<Month,2>-<Day,2>T<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Second dec.><Comma,;>');
        Run(Observer, V, '<Year4>-<Month,2>-<Day,2>T<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Second dec.><Comma>');
        Run(Observer, V, '<Year4>-<Month,2>-<Day,2>T<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Second dec.><Comma,.>Z');
        GlobalLanguage(Lang);
        Observer.Expect('<Year4>-<Month,2>-<Day,2>T<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Second dec.><Comma,.>', '2024-03-05T09:05:00.05');
        Observer.Expect('<Year4>-<Month,2>-<Day,2>T<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Second dec.><Comma,,>', '2024-03-05T09:05:00,05');
        Observer.Expect('<Year4>-<Month,2>-<Day,2>T<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Second dec.><Comma, >', '2024-03-05T09:05:00 05');
        Observer.Expect('<Year4>-<Month,2>-<Day,2>T<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Second dec.><Comma,x>', '2024-03-05T09:05:00x05');
        Observer.Expect('<Year4>-<Month,2>-<Day,2>T<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Second dec.><Comma,;>', '2024-03-05T09:05:00;05');
        Observer.Expect('<Year4>-<Month,2>-<Day,2>T<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Second dec.><Comma>', 'err:InvalidFormatString');
        Observer.Expect('<Year4>-<Month,2>-<Day,2>T<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Second dec.><Comma,.>Z', '2024-03-05T09:05:00.05Z');
        Observer.Verify();
    end;

    [Test]
    procedure DateTime_Ms50_Cells2()
    var
        Observer: Codeunit "Probe Observer";
        V: Variant;
        Lang: Integer;
        Dtm: DateTime;
    begin
        Lang := GlobalLanguage();
        GlobalLanguage(1033);
        Dtm := CreateDateTime(DMY2Date(5, 3, 2024), 090500.05T);
        V := Dtm;
        Run(Observer, V, '<Year4>-<Month,2>-<Day,2>T<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Second dec.>');
        Run(Observer, V, '<Year4>-<Month,2>-<Day,2>T<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Second dec.><Comma,.><Comma,,>');
        GlobalLanguage(Lang);
        Observer.Expect('<Year4>-<Month,2>-<Day,2>T<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Second dec.>', '2024-03-05T09:05:00.05');
        Observer.Expect('<Year4>-<Month,2>-<Day,2>T<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Second dec.><Comma,.><Comma,,>', '2024-03-05T09:05:00,05');
        Observer.Verify();
    end;

    [Test]
    procedure DateTime_Ms50_Cells3()
    var
        Observer: Codeunit "Probe Observer";
        V: Variant;
        Lang: Integer;
        Dtm: DateTime;
    begin
        Lang := GlobalLanguage();
        GlobalLanguage(1033);
        Dtm := CreateDateTime(DMY2Date(5, 3, 2024), 090500.05T);
        V := Dtm;
        Run(Observer, V, '<Year4>-<Month,2>-<Day,2>T<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Comma,.>');
        Run(Observer, V, '<Year4>-<Month,2>-<Day,2>T<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Comma,.>Z');
        Run(Observer, V, '<Comma,.><Year4>-<Month,2>-<Day,2>T<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Second dec.>');
        Run(Observer, V, '<Year4>-<Month,2>-<Day,2>T<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Comma,.><Second dec.>');
        Run(Observer, V, '<Year4>-<Month,2>-<Day,2><Comma,.>T<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Second dec.>');
        Run(Observer, V, '<Year4>-<Month,2>-<Day,2>T<Hours24,2><Filler Character,0>:<Minutes,2><Comma,.>:<Seconds,2><Second dec.>');
        Run(Observer, V, '<Year4><Comma,.>-<Month,2>-<Day,2>');
        GlobalLanguage(Lang);
        Observer.Expect('<Year4>-<Month,2>-<Day,2>T<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Comma,.>', '2024-03-05T09:05:00');
        Observer.Expect('<Year4>-<Month,2>-<Day,2>T<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Comma,.>Z', '2024-03-05T09:05:00Z');
        Observer.Expect('<Comma,.><Year4>-<Month,2>-<Day,2>T<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Second dec.>', '2024-03-05T09:05:00.05');
        Observer.Expect('<Year4>-<Month,2>-<Day,2>T<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Comma,.><Second dec.>', '2024-03-05T09:05:00.05');
        Observer.Expect('<Year4>-<Month,2>-<Day,2><Comma,.>T<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Second dec.>', '2024-03-05T09:05:00.05');
        Observer.Expect('<Year4>-<Month,2>-<Day,2>T<Hours24,2><Filler Character,0>:<Minutes,2><Comma,.>:<Seconds,2><Second dec.>', '2024-03-05T09:05:00.05');
        Observer.Expect('<Year4><Comma,.>-<Month,2>-<Day,2>', '2024-03-05');
        Observer.Verify();
    end;

    [Test]
    procedure DateTime_Ms50_Cells4()
    var
        Observer: Codeunit "Probe Observer";
        V: Variant;
        Lang: Integer;
        Dtm: DateTime;
    begin
        Lang := GlobalLanguage();
        GlobalLanguage(1033);
        Dtm := CreateDateTime(DMY2Date(5, 3, 2024), 090500.05T);
        V := Dtm;
        Run(Observer, V, '<Comma,.>');
        Run(Observer, V, '<Comma>');
        Run(Observer, V, '<Year4>-<Month,2>-<Day,2>T<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Second dec.><Comma,.><Thousands>');
        Run(Observer, V, '<Year4>-<Month,2>-<Day,2>T<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Second dec.>Z<Comma,.>');
        Run(Observer, V, '<Standard Format,0><Comma,.>');
        Run(Observer, V, '<Standard Format,4><Comma,.>');
        GlobalLanguage(Lang);
        Observer.Expect('<Comma,.>', '');
        Observer.Expect('<Comma>', 'err:InvalidFormatString');
        Observer.Expect('<Year4>-<Month,2>-<Day,2>T<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Second dec.><Comma,.><Thousands>', '2024-03-05T09:05:00.0550');
        Observer.Expect('<Year4>-<Month,2>-<Day,2>T<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Second dec.>Z<Comma,.>', '2024-03-05T09:05:00.05Z');
        Observer.Expect('<Standard Format,0><Comma,.>', '03/05/24 09:05 AM');
        Observer.Expect('<Standard Format,4><Comma,.>', 'err:InvalidStandardFormat');
        Observer.Verify();
    end;

    [Test]
    procedure DateTime_Ms999_Cells1()
    var
        Observer: Codeunit "Probe Observer";
        V: Variant;
        Lang: Integer;
        Dtm: DateTime;
    begin
        Lang := GlobalLanguage();
        GlobalLanguage(1033);
        Dtm := CreateDateTime(DMY2Date(31, 12, 2024), 235959.999T);
        V := Dtm;
        Run(Observer, V, '<Year4>-<Month,2>-<Day,2>T<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Second dec.><Comma,.>');
        Run(Observer, V, '<Year4>-<Month,2>-<Day,2>T<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Second dec.><Comma,,>');
        Run(Observer, V, '<Year4>-<Month,2>-<Day,2>T<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Second dec.><Comma, >');
        Run(Observer, V, '<Year4>-<Month,2>-<Day,2>T<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Second dec.><Comma,x>');
        Run(Observer, V, '<Year4>-<Month,2>-<Day,2>T<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Second dec.><Comma,;>');
        Run(Observer, V, '<Year4>-<Month,2>-<Day,2>T<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Second dec.><Comma>');
        Run(Observer, V, '<Year4>-<Month,2>-<Day,2>T<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Second dec.><Comma,.>Z');
        GlobalLanguage(Lang);
        Observer.Expect('<Year4>-<Month,2>-<Day,2>T<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Second dec.><Comma,.>', '2024-12-31T23:59:59.999');
        Observer.Expect('<Year4>-<Month,2>-<Day,2>T<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Second dec.><Comma,,>', '2024-12-31T23:59:59,999');
        Observer.Expect('<Year4>-<Month,2>-<Day,2>T<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Second dec.><Comma, >', '2024-12-31T23:59:59 999');
        Observer.Expect('<Year4>-<Month,2>-<Day,2>T<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Second dec.><Comma,x>', '2024-12-31T23:59:59x999');
        Observer.Expect('<Year4>-<Month,2>-<Day,2>T<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Second dec.><Comma,;>', '2024-12-31T23:59:59;999');
        Observer.Expect('<Year4>-<Month,2>-<Day,2>T<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Second dec.><Comma>', 'err:InvalidFormatString');
        Observer.Expect('<Year4>-<Month,2>-<Day,2>T<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Second dec.><Comma,.>Z', '2024-12-31T23:59:59.999Z');
        Observer.Verify();
    end;

    [Test]
    procedure DateTime_Ms999_Cells2()
    var
        Observer: Codeunit "Probe Observer";
        V: Variant;
        Lang: Integer;
        Dtm: DateTime;
    begin
        Lang := GlobalLanguage();
        GlobalLanguage(1033);
        Dtm := CreateDateTime(DMY2Date(31, 12, 2024), 235959.999T);
        V := Dtm;
        Run(Observer, V, '<Year4>-<Month,2>-<Day,2>T<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Second dec.>');
        Run(Observer, V, '<Year4>-<Month,2>-<Day,2>T<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Second dec.><Comma,.><Comma,,>');
        GlobalLanguage(Lang);
        Observer.Expect('<Year4>-<Month,2>-<Day,2>T<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Second dec.>', '2024-12-31T23:59:59.999');
        Observer.Expect('<Year4>-<Month,2>-<Day,2>T<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Second dec.><Comma,.><Comma,,>', '2024-12-31T23:59:59,999');
        Observer.Verify();
    end;

    [Test]
    procedure DateTime_Ms999_Cells3()
    var
        Observer: Codeunit "Probe Observer";
        V: Variant;
        Lang: Integer;
        Dtm: DateTime;
    begin
        Lang := GlobalLanguage();
        GlobalLanguage(1033);
        Dtm := CreateDateTime(DMY2Date(31, 12, 2024), 235959.999T);
        V := Dtm;
        Run(Observer, V, '<Year4>-<Month,2>-<Day,2>T<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Comma,.>');
        Run(Observer, V, '<Year4>-<Month,2>-<Day,2>T<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Comma,.>Z');
        Run(Observer, V, '<Comma,.><Year4>-<Month,2>-<Day,2>T<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Second dec.>');
        Run(Observer, V, '<Year4>-<Month,2>-<Day,2>T<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Comma,.><Second dec.>');
        Run(Observer, V, '<Year4>-<Month,2>-<Day,2><Comma,.>T<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Second dec.>');
        Run(Observer, V, '<Year4>-<Month,2>-<Day,2>T<Hours24,2><Filler Character,0>:<Minutes,2><Comma,.>:<Seconds,2><Second dec.>');
        Run(Observer, V, '<Year4><Comma,.>-<Month,2>-<Day,2>');
        GlobalLanguage(Lang);
        Observer.Expect('<Year4>-<Month,2>-<Day,2>T<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Comma,.>', '2024-12-31T23:59:59');
        Observer.Expect('<Year4>-<Month,2>-<Day,2>T<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Comma,.>Z', '2024-12-31T23:59:59Z');
        Observer.Expect('<Comma,.><Year4>-<Month,2>-<Day,2>T<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Second dec.>', '2024-12-31T23:59:59.999');
        Observer.Expect('<Year4>-<Month,2>-<Day,2>T<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Comma,.><Second dec.>', '2024-12-31T23:59:59.999');
        Observer.Expect('<Year4>-<Month,2>-<Day,2><Comma,.>T<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Second dec.>', '2024-12-31T23:59:59.999');
        Observer.Expect('<Year4>-<Month,2>-<Day,2>T<Hours24,2><Filler Character,0>:<Minutes,2><Comma,.>:<Seconds,2><Second dec.>', '2024-12-31T23:59:59.999');
        Observer.Expect('<Year4><Comma,.>-<Month,2>-<Day,2>', '2024-12-31');
        Observer.Verify();
    end;

    [Test]
    procedure DateTime_Ms999_Cells4()
    var
        Observer: Codeunit "Probe Observer";
        V: Variant;
        Lang: Integer;
        Dtm: DateTime;
    begin
        Lang := GlobalLanguage();
        GlobalLanguage(1033);
        Dtm := CreateDateTime(DMY2Date(31, 12, 2024), 235959.999T);
        V := Dtm;
        Run(Observer, V, '<Comma,.>');
        Run(Observer, V, '<Comma>');
        Run(Observer, V, '<Year4>-<Month,2>-<Day,2>T<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Second dec.><Comma,.><Thousands>');
        Run(Observer, V, '<Year4>-<Month,2>-<Day,2>T<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Second dec.>Z<Comma,.>');
        Run(Observer, V, '<Standard Format,0><Comma,.>');
        Run(Observer, V, '<Standard Format,4><Comma,.>');
        GlobalLanguage(Lang);
        Observer.Expect('<Comma,.>', '');
        Observer.Expect('<Comma>', 'err:InvalidFormatString');
        Observer.Expect('<Year4>-<Month,2>-<Day,2>T<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Second dec.><Comma,.><Thousands>', '2024-12-31T23:59:59.999999');
        Observer.Expect('<Year4>-<Month,2>-<Day,2>T<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Second dec.>Z<Comma,.>', '2024-12-31T23:59:59.999Z');
        Observer.Expect('<Standard Format,0><Comma,.>', '12/31/24 11:59 PM');
        Observer.Expect('<Standard Format,4><Comma,.>', 'err:InvalidStandardFormat');
        Observer.Verify();
    end;

    [Test]
    procedure DateTime_Midnight_Cells1()
    var
        Observer: Codeunit "Probe Observer";
        V: Variant;
        Lang: Integer;
        Dtm: DateTime;
    begin
        Lang := GlobalLanguage();
        GlobalLanguage(1033);
        Dtm := CreateDateTime(DMY2Date(1, 1, 2025), 000000T);
        V := Dtm;
        Run(Observer, V, '<Year4>-<Month,2>-<Day,2>T<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Second dec.><Comma,.>');
        Run(Observer, V, '<Year4>-<Month,2>-<Day,2>T<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Second dec.><Comma,,>');
        Run(Observer, V, '<Year4>-<Month,2>-<Day,2>T<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Second dec.><Comma, >');
        Run(Observer, V, '<Year4>-<Month,2>-<Day,2>T<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Second dec.><Comma,x>');
        Run(Observer, V, '<Year4>-<Month,2>-<Day,2>T<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Second dec.><Comma,;>');
        Run(Observer, V, '<Year4>-<Month,2>-<Day,2>T<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Second dec.><Comma>');
        Run(Observer, V, '<Year4>-<Month,2>-<Day,2>T<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Second dec.><Comma,.>Z');
        GlobalLanguage(Lang);
        Observer.Expect('<Year4>-<Month,2>-<Day,2>T<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Second dec.><Comma,.>', '2025-01-01T00:00:00');
        Observer.Expect('<Year4>-<Month,2>-<Day,2>T<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Second dec.><Comma,,>', '2025-01-01T00:00:00');
        Observer.Expect('<Year4>-<Month,2>-<Day,2>T<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Second dec.><Comma, >', '2025-01-01T00:00:00');
        Observer.Expect('<Year4>-<Month,2>-<Day,2>T<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Second dec.><Comma,x>', '2025-01-01T00:00:00');
        Observer.Expect('<Year4>-<Month,2>-<Day,2>T<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Second dec.><Comma,;>', '2025-01-01T00:00:00');
        Observer.Expect('<Year4>-<Month,2>-<Day,2>T<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Second dec.><Comma>', 'err:InvalidFormatString');
        Observer.Expect('<Year4>-<Month,2>-<Day,2>T<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Second dec.><Comma,.>Z', '2025-01-01T00:00:00Z');
        Observer.Verify();
    end;

    [Test]
    procedure DateTime_Midnight_Cells2()
    var
        Observer: Codeunit "Probe Observer";
        V: Variant;
        Lang: Integer;
        Dtm: DateTime;
    begin
        Lang := GlobalLanguage();
        GlobalLanguage(1033);
        Dtm := CreateDateTime(DMY2Date(1, 1, 2025), 000000T);
        V := Dtm;
        Run(Observer, V, '<Year4>-<Month,2>-<Day,2>T<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Second dec.>');
        Run(Observer, V, '<Year4>-<Month,2>-<Day,2>T<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Second dec.><Comma,.><Comma,,>');
        GlobalLanguage(Lang);
        Observer.Expect('<Year4>-<Month,2>-<Day,2>T<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Second dec.>', '2025-01-01T00:00:00');
        Observer.Expect('<Year4>-<Month,2>-<Day,2>T<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Second dec.><Comma,.><Comma,,>', '2025-01-01T00:00:00');
        Observer.Verify();
    end;

    [Test]
    procedure DateTime_Midnight_Cells3()
    var
        Observer: Codeunit "Probe Observer";
        V: Variant;
        Lang: Integer;
        Dtm: DateTime;
    begin
        Lang := GlobalLanguage();
        GlobalLanguage(1033);
        Dtm := CreateDateTime(DMY2Date(1, 1, 2025), 000000T);
        V := Dtm;
        Run(Observer, V, '<Year4>-<Month,2>-<Day,2>T<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Comma,.>');
        Run(Observer, V, '<Year4>-<Month,2>-<Day,2>T<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Comma,.>Z');
        Run(Observer, V, '<Comma,.><Year4>-<Month,2>-<Day,2>T<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Second dec.>');
        Run(Observer, V, '<Year4>-<Month,2>-<Day,2>T<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Comma,.><Second dec.>');
        Run(Observer, V, '<Year4>-<Month,2>-<Day,2><Comma,.>T<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Second dec.>');
        Run(Observer, V, '<Year4>-<Month,2>-<Day,2>T<Hours24,2><Filler Character,0>:<Minutes,2><Comma,.>:<Seconds,2><Second dec.>');
        Run(Observer, V, '<Year4><Comma,.>-<Month,2>-<Day,2>');
        GlobalLanguage(Lang);
        Observer.Expect('<Year4>-<Month,2>-<Day,2>T<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Comma,.>', '2025-01-01T00:00:00');
        Observer.Expect('<Year4>-<Month,2>-<Day,2>T<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Comma,.>Z', '2025-01-01T00:00:00Z');
        Observer.Expect('<Comma,.><Year4>-<Month,2>-<Day,2>T<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Second dec.>', '2025-01-01T00:00:00');
        Observer.Expect('<Year4>-<Month,2>-<Day,2>T<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Comma,.><Second dec.>', '2025-01-01T00:00:00');
        Observer.Expect('<Year4>-<Month,2>-<Day,2><Comma,.>T<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Second dec.>', '2025-01-01T00:00:00');
        Observer.Expect('<Year4>-<Month,2>-<Day,2>T<Hours24,2><Filler Character,0>:<Minutes,2><Comma,.>:<Seconds,2><Second dec.>', '2025-01-01T00:00:00');
        Observer.Expect('<Year4><Comma,.>-<Month,2>-<Day,2>', '2025-01-01');
        Observer.Verify();
    end;

    [Test]
    procedure DateTime_Midnight_Cells4()
    var
        Observer: Codeunit "Probe Observer";
        V: Variant;
        Lang: Integer;
        Dtm: DateTime;
    begin
        Lang := GlobalLanguage();
        GlobalLanguage(1033);
        Dtm := CreateDateTime(DMY2Date(1, 1, 2025), 000000T);
        V := Dtm;
        Run(Observer, V, '<Comma,.>');
        Run(Observer, V, '<Comma>');
        Run(Observer, V, '<Year4>-<Month,2>-<Day,2>T<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Second dec.><Comma,.><Thousands>');
        Run(Observer, V, '<Year4>-<Month,2>-<Day,2>T<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Second dec.>Z<Comma,.>');
        Run(Observer, V, '<Standard Format,0><Comma,.>');
        Run(Observer, V, '<Standard Format,4><Comma,.>');
        GlobalLanguage(Lang);
        Observer.Expect('<Comma,.>', '');
        Observer.Expect('<Comma>', 'err:InvalidFormatString');
        Observer.Expect('<Year4>-<Month,2>-<Day,2>T<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Second dec.><Comma,.><Thousands>', '2025-01-01T00:00:000');
        Observer.Expect('<Year4>-<Month,2>-<Day,2>T<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Second dec.>Z<Comma,.>', '2025-01-01T00:00:00Z');
        Observer.Expect('<Standard Format,0><Comma,.>', '01/01/25 12:00 AM');
        Observer.Expect('<Standard Format,4><Comma,.>', 'err:InvalidStandardFormat');
        Observer.Verify();
    end;

    [Test]
    procedure DateTime_Undefined_Cells1()
    var
        Observer: Codeunit "Probe Observer";
        V: Variant;
        Lang: Integer;
        Dtm: DateTime;
    begin
        Lang := GlobalLanguage();
        GlobalLanguage(1033);
        Dtm := 0DT;
        V := Dtm;
        Run(Observer, V, '<Year4>-<Month,2>-<Day,2>T<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Second dec.><Comma,.>');
        Run(Observer, V, '<Year4>-<Month,2>-<Day,2>T<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Second dec.><Comma,,>');
        Run(Observer, V, '<Year4>-<Month,2>-<Day,2>T<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Second dec.><Comma, >');
        Run(Observer, V, '<Year4>-<Month,2>-<Day,2>T<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Second dec.><Comma,x>');
        Run(Observer, V, '<Year4>-<Month,2>-<Day,2>T<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Second dec.><Comma,;>');
        Run(Observer, V, '<Year4>-<Month,2>-<Day,2>T<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Second dec.><Comma>');
        Run(Observer, V, '<Year4>-<Month,2>-<Day,2>T<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Second dec.><Comma,.>Z');
        GlobalLanguage(Lang);
        Observer.Expect('<Year4>-<Month,2>-<Day,2>T<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Second dec.><Comma,.>', '');
        Observer.Expect('<Year4>-<Month,2>-<Day,2>T<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Second dec.><Comma,,>', '');
        Observer.Expect('<Year4>-<Month,2>-<Day,2>T<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Second dec.><Comma, >', '');
        Observer.Expect('<Year4>-<Month,2>-<Day,2>T<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Second dec.><Comma,x>', '');
        Observer.Expect('<Year4>-<Month,2>-<Day,2>T<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Second dec.><Comma,;>', '');
        Observer.Expect('<Year4>-<Month,2>-<Day,2>T<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Second dec.><Comma>', 'err:InvalidFormatString');
        Observer.Expect('<Year4>-<Month,2>-<Day,2>T<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Second dec.><Comma,.>Z', '');
        Observer.Verify();
    end;

    [Test]
    procedure DateTime_Undefined_Cells2()
    var
        Observer: Codeunit "Probe Observer";
        V: Variant;
        Lang: Integer;
        Dtm: DateTime;
    begin
        Lang := GlobalLanguage();
        GlobalLanguage(1033);
        Dtm := 0DT;
        V := Dtm;
        Run(Observer, V, '<Year4>-<Month,2>-<Day,2>T<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Second dec.>');
        Run(Observer, V, '<Year4>-<Month,2>-<Day,2>T<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Second dec.><Comma,.><Comma,,>');
        GlobalLanguage(Lang);
        Observer.Expect('<Year4>-<Month,2>-<Day,2>T<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Second dec.>', '');
        Observer.Expect('<Year4>-<Month,2>-<Day,2>T<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Second dec.><Comma,.><Comma,,>', '');
        Observer.Verify();
    end;

    [Test]
    procedure DateTime_Undefined_Cells3()
    var
        Observer: Codeunit "Probe Observer";
        V: Variant;
        Lang: Integer;
        Dtm: DateTime;
    begin
        Lang := GlobalLanguage();
        GlobalLanguage(1033);
        Dtm := 0DT;
        V := Dtm;
        Run(Observer, V, '<Year4>-<Month,2>-<Day,2>T<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Comma,.>');
        Run(Observer, V, '<Year4>-<Month,2>-<Day,2>T<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Comma,.>Z');
        Run(Observer, V, '<Comma,.><Year4>-<Month,2>-<Day,2>T<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Second dec.>');
        Run(Observer, V, '<Year4>-<Month,2>-<Day,2>T<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Comma,.><Second dec.>');
        Run(Observer, V, '<Year4>-<Month,2>-<Day,2><Comma,.>T<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Second dec.>');
        Run(Observer, V, '<Year4>-<Month,2>-<Day,2>T<Hours24,2><Filler Character,0>:<Minutes,2><Comma,.>:<Seconds,2><Second dec.>');
        Run(Observer, V, '<Year4><Comma,.>-<Month,2>-<Day,2>');
        GlobalLanguage(Lang);
        Observer.Expect('<Year4>-<Month,2>-<Day,2>T<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Comma,.>', '');
        Observer.Expect('<Year4>-<Month,2>-<Day,2>T<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Comma,.>Z', '');
        Observer.Expect('<Comma,.><Year4>-<Month,2>-<Day,2>T<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Second dec.>', '');
        Observer.Expect('<Year4>-<Month,2>-<Day,2>T<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Comma,.><Second dec.>', '');
        Observer.Expect('<Year4>-<Month,2>-<Day,2><Comma,.>T<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Second dec.>', '');
        Observer.Expect('<Year4>-<Month,2>-<Day,2>T<Hours24,2><Filler Character,0>:<Minutes,2><Comma,.>:<Seconds,2><Second dec.>', '');
        Observer.Expect('<Year4><Comma,.>-<Month,2>-<Day,2>', '');
        Observer.Verify();
    end;

    [Test]
    procedure DateTime_Undefined_Cells4()
    var
        Observer: Codeunit "Probe Observer";
        V: Variant;
        Lang: Integer;
        Dtm: DateTime;
    begin
        Lang := GlobalLanguage();
        GlobalLanguage(1033);
        Dtm := 0DT;
        V := Dtm;
        Run(Observer, V, '<Comma,.>');
        Run(Observer, V, '<Comma>');
        Run(Observer, V, '<Year4>-<Month,2>-<Day,2>T<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Second dec.><Comma,.><Thousands>');
        Run(Observer, V, '<Year4>-<Month,2>-<Day,2>T<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Second dec.>Z<Comma,.>');
        Run(Observer, V, '<Standard Format,0><Comma,.>');
        Run(Observer, V, '<Standard Format,4><Comma,.>');
        GlobalLanguage(Lang);
        Observer.Expect('<Comma,.>', '');
        Observer.Expect('<Comma>', 'err:InvalidFormatString');
        Observer.Expect('<Year4>-<Month,2>-<Day,2>T<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Second dec.><Comma,.><Thousands>', '');
        Observer.Expect('<Year4>-<Month,2>-<Day,2>T<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Second dec.>Z<Comma,.>', '');
        Observer.Expect('<Standard Format,0><Comma,.>', '');
        Observer.Expect('<Standard Format,4><Comma,.>', '');
        Observer.Verify();
    end;
}
