// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-format-property
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160)
// Probe: written against BC 27.5, 28.5 and 29.0. Format(Date, 0, '...<Comma,x>') and Format(Time, 0, '...<Second dec.><Comma,x>') (al-runner
// issues 10006 and 7033): on a Date, <Comma,x> is accepted anywhere and adds no output; an undefined Date gives an empty text. On a Time,
// <Second dec.><Comma,x> puts x in front of the milliseconds ('14:30:59.123', '14:30:59,123', '14:30:59x123'); a Time without milliseconds
// shows no separator. <Comma> without an argument raises InvalidFormatString. All three versions agree.

codeunit 74382 "FC Comma Date And Time"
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
    procedure Date_20240305_Cells1()
    var
        Observer: Codeunit "Probe Observer";
        V: Variant;
        Lang: Integer;
        Dat: Date;
    begin
        Lang := GlobalLanguage();
        GlobalLanguage(1033);
        Dat := DMY2Date(5, 3, 2024);
        V := Dat;
        Run(Observer, V, '<Year4>-<Month,2>-<Day,2><Comma,.>');
        Run(Observer, V, '<Year4>-<Month,2>-<Day,2><Comma,,>');
        Run(Observer, V, '<Year4>-<Month,2>-<Day,2><Comma, >');
        Run(Observer, V, '<Year4>-<Month,2>-<Day,2><Comma,x>');
        Run(Observer, V, '<Year4>-<Month,2>-<Day,2><Comma,;>');
        Run(Observer, V, '<Year4>-<Month,2>-<Day,2><Comma>');
        Run(Observer, V, '<Comma,.><Year4>-<Month,2>-<Day,2>');
        Run(Observer, V, '<Year4>-<Month,2>-<Day,2><Comma,.>Z');
        GlobalLanguage(Lang);
        Observer.Expect('<Year4>-<Month,2>-<Day,2><Comma,.>', '2024-03-05');
        Observer.Expect('<Year4>-<Month,2>-<Day,2><Comma,,>', '2024-03-05');
        Observer.Expect('<Year4>-<Month,2>-<Day,2><Comma, >', '2024-03-05');
        Observer.Expect('<Year4>-<Month,2>-<Day,2><Comma,x>', '2024-03-05');
        Observer.Expect('<Year4>-<Month,2>-<Day,2><Comma,;>', '2024-03-05');
        Observer.Expect('<Year4>-<Month,2>-<Day,2><Comma>', 'err:InvalidFormatString');
        Observer.Expect('<Comma,.><Year4>-<Month,2>-<Day,2>', '2024-03-05');
        Observer.Expect('<Year4>-<Month,2>-<Day,2><Comma,.>Z', '2024-03-05Z');
        Observer.Verify();
    end;

    [Test]
    procedure Date_20240305_Cells2()
    var
        Observer: Codeunit "Probe Observer";
        V: Variant;
        Lang: Integer;
        Dat: Date;
    begin
        Lang := GlobalLanguage();
        GlobalLanguage(1033);
        Dat := DMY2Date(5, 3, 2024);
        V := Dat;
        Run(Observer, V, '<Year4>-<Month,2>-<Day,2><Comma,.><Comma,,>');
        Run(Observer, V, '<Year4><Comma,.>-<Month,2>-<Day,2>');
        Run(Observer, V, '<Year4>-<Month,2><Comma,.>-<Day,2>');
        Run(Observer, V, '<Day,2><Comma,,><Month,2>');
        Run(Observer, V, '<Comma,.>');
        Run(Observer, V, '<Comma>');
        Run(Observer, V, '<Standard Format,0><Comma,.>');
        Run(Observer, V, '<Standard Format,1><Comma,.>');
        GlobalLanguage(Lang);
        Observer.Expect('<Year4>-<Month,2>-<Day,2><Comma,.><Comma,,>', '2024-03-05');
        Observer.Expect('<Year4><Comma,.>-<Month,2>-<Day,2>', '2024-03-05');
        Observer.Expect('<Year4>-<Month,2><Comma,.>-<Day,2>', '2024-03-05');
        Observer.Expect('<Day,2><Comma,,><Month,2>', '0503');
        Observer.Expect('<Comma,.>', '');
        Observer.Expect('<Comma>', 'err:InvalidFormatString');
        Observer.Expect('<Standard Format,0><Comma,.>', '03/05/24');
        Observer.Expect('<Standard Format,1><Comma,.>', '03/05/24');
        Observer.Verify();
    end;

    [Test]
    procedure Date_20240305_Cells3()
    var
        Observer: Codeunit "Probe Observer";
        V: Variant;
        Lang: Integer;
        Dat: Date;
    begin
        Lang := GlobalLanguage();
        GlobalLanguage(1033);
        Dat := DMY2Date(5, 3, 2024);
        V := Dat;
        Run(Observer, V, '<Standard Format,9><Comma,.>');
        GlobalLanguage(Lang);
        Observer.Expect('<Standard Format,9><Comma,.>', '2024-03-05');
        Observer.Verify();
    end;

    [Test]
    procedure Date_Undefined_Cells1()
    var
        Observer: Codeunit "Probe Observer";
        V: Variant;
        Lang: Integer;
        Dat: Date;
    begin
        Lang := GlobalLanguage();
        GlobalLanguage(1033);
        Dat := 0D;
        V := Dat;
        Run(Observer, V, '<Year4>-<Month,2>-<Day,2><Comma,.>');
        Run(Observer, V, '<Year4>-<Month,2>-<Day,2><Comma,,>');
        Run(Observer, V, '<Year4>-<Month,2>-<Day,2><Comma, >');
        Run(Observer, V, '<Year4>-<Month,2>-<Day,2><Comma,x>');
        Run(Observer, V, '<Year4>-<Month,2>-<Day,2><Comma,;>');
        Run(Observer, V, '<Year4>-<Month,2>-<Day,2><Comma>');
        Run(Observer, V, '<Comma,.><Year4>-<Month,2>-<Day,2>');
        Run(Observer, V, '<Year4>-<Month,2>-<Day,2><Comma,.>Z');
        GlobalLanguage(Lang);
        Observer.Expect('<Year4>-<Month,2>-<Day,2><Comma,.>', '');
        Observer.Expect('<Year4>-<Month,2>-<Day,2><Comma,,>', '');
        Observer.Expect('<Year4>-<Month,2>-<Day,2><Comma, >', '');
        Observer.Expect('<Year4>-<Month,2>-<Day,2><Comma,x>', '');
        Observer.Expect('<Year4>-<Month,2>-<Day,2><Comma,;>', '');
        Observer.Expect('<Year4>-<Month,2>-<Day,2><Comma>', 'err:InvalidFormatString');
        Observer.Expect('<Comma,.><Year4>-<Month,2>-<Day,2>', '');
        Observer.Expect('<Year4>-<Month,2>-<Day,2><Comma,.>Z', '');
        Observer.Verify();
    end;

    [Test]
    procedure Date_Undefined_Cells2()
    var
        Observer: Codeunit "Probe Observer";
        V: Variant;
        Lang: Integer;
        Dat: Date;
    begin
        Lang := GlobalLanguage();
        GlobalLanguage(1033);
        Dat := 0D;
        V := Dat;
        Run(Observer, V, '<Year4>-<Month,2>-<Day,2><Comma,.><Comma,,>');
        Run(Observer, V, '<Year4><Comma,.>-<Month,2>-<Day,2>');
        Run(Observer, V, '<Year4>-<Month,2><Comma,.>-<Day,2>');
        Run(Observer, V, '<Day,2><Comma,,><Month,2>');
        Run(Observer, V, '<Comma,.>');
        Run(Observer, V, '<Comma>');
        Run(Observer, V, '<Standard Format,0><Comma,.>');
        Run(Observer, V, '<Standard Format,1><Comma,.>');
        GlobalLanguage(Lang);
        Observer.Expect('<Year4>-<Month,2>-<Day,2><Comma,.><Comma,,>', '');
        Observer.Expect('<Year4><Comma,.>-<Month,2>-<Day,2>', '');
        Observer.Expect('<Year4>-<Month,2><Comma,.>-<Day,2>', '');
        Observer.Expect('<Day,2><Comma,,><Month,2>', '');
        Observer.Expect('<Comma,.>', '');
        Observer.Expect('<Comma>', 'err:InvalidFormatString');
        Observer.Expect('<Standard Format,0><Comma,.>', '');
        Observer.Expect('<Standard Format,1><Comma,.>', '');
        Observer.Verify();
    end;

    [Test]
    procedure Date_Undefined_Cells3()
    var
        Observer: Codeunit "Probe Observer";
        V: Variant;
        Lang: Integer;
        Dat: Date;
    begin
        Lang := GlobalLanguage();
        GlobalLanguage(1033);
        Dat := 0D;
        V := Dat;
        Run(Observer, V, '<Standard Format,9><Comma,.>');
        GlobalLanguage(Lang);
        Observer.Expect('<Standard Format,9><Comma,.>', '');
        Observer.Verify();
    end;

    [Test]
    procedure Time_143059_123_Cells1()
    var
        Observer: Codeunit "Probe Observer";
        V: Variant;
        Lang: Integer;
        Tim: Time;
    begin
        Lang := GlobalLanguage();
        GlobalLanguage(1033);
        Tim := 143059.123T;
        V := Tim;
        Run(Observer, V, '<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Second dec.><Comma,.>');
        Run(Observer, V, '<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Second dec.><Comma,,>');
        Run(Observer, V, '<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Second dec.><Comma, >');
        Run(Observer, V, '<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Second dec.><Comma,x>');
        Run(Observer, V, '<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Second dec.><Comma,;>');
        Run(Observer, V, '<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Second dec.><Comma>');
        Run(Observer, V, '<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Second dec.><Comma,.>Z');
        Run(Observer, V, '<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Second dec.>');
        GlobalLanguage(Lang);
        Observer.Expect('<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Second dec.><Comma,.>', '14:30:59.123');
        Observer.Expect('<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Second dec.><Comma,,>', '14:30:59,123');
        Observer.Expect('<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Second dec.><Comma, >', '14:30:59 123');
        Observer.Expect('<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Second dec.><Comma,x>', '14:30:59x123');
        Observer.Expect('<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Second dec.><Comma,;>', '14:30:59;123');
        Observer.Expect('<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Second dec.><Comma>', 'err:InvalidFormatString');
        Observer.Expect('<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Second dec.><Comma,.>Z', '14:30:59.123Z');
        Observer.Expect('<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Second dec.>', '14:30:59.123');
        Observer.Verify();
    end;

    [Test]
    procedure Time_143059_123_Cells2()
    var
        Observer: Codeunit "Probe Observer";
        V: Variant;
        Lang: Integer;
        Tim: Time;
    begin
        Lang := GlobalLanguage();
        GlobalLanguage(1033);
        Tim := 143059.123T;
        V := Tim;
        Run(Observer, V, '<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Second dec.><Comma,.><Comma,,>');
        GlobalLanguage(Lang);
        Observer.Expect('<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Second dec.><Comma,.><Comma,,>', '14:30:59,123');
        Observer.Verify();
    end;

    [Test]
    procedure Time_143059_123_Cells3()
    var
        Observer: Codeunit "Probe Observer";
        V: Variant;
        Lang: Integer;
        Tim: Time;
    begin
        Lang := GlobalLanguage();
        GlobalLanguage(1033);
        Tim := 143059.123T;
        V := Tim;
        Run(Observer, V, '<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Comma,.>');
        Run(Observer, V, '<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Comma,.><Second dec.>');
        Run(Observer, V, '<Comma,.><Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Second dec.>');
        Run(Observer, V, '<Hours24,2><Comma,.><Minutes,2>');
        Run(Observer, V, '<Comma,.>');
        Run(Observer, V, '<Comma>');
        Run(Observer, V, '<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Second dec.><Comma,.><Thousands>');
        Run(Observer, V, '<Standard Format,0><Comma,.>');
        GlobalLanguage(Lang);
        Observer.Expect('<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Comma,.>', '14:30:59');
        Observer.Expect('<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Comma,.><Second dec.>', '14:30:59.123');
        Observer.Expect('<Comma,.><Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Second dec.>', '14:30:59.123');
        Observer.Expect('<Hours24,2><Comma,.><Minutes,2>', '1430');
        Observer.Expect('<Comma,.>', '');
        Observer.Expect('<Comma>', 'err:InvalidFormatString');
        Observer.Expect('<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Second dec.><Comma,.><Thousands>', '14:30:59.123123');
        Observer.Expect('<Standard Format,0><Comma,.>', ' 2:30:59 PM');
        Observer.Verify();
    end;

    [Test]
    procedure Time_143059_123_Cells4()
    var
        Observer: Codeunit "Probe Observer";
        V: Variant;
        Lang: Integer;
        Tim: Time;
    begin
        Lang := GlobalLanguage();
        GlobalLanguage(1033);
        Tim := 143059.123T;
        V := Tim;
        Run(Observer, V, '<Standard Format,2><Comma,.>');
        GlobalLanguage(Lang);
        Observer.Expect('<Standard Format,2><Comma,.>', '143059.123T');
        Observer.Verify();
    end;

    [Test]
    procedure Time_143059_Cells1()
    var
        Observer: Codeunit "Probe Observer";
        V: Variant;
        Lang: Integer;
        Tim: Time;
    begin
        Lang := GlobalLanguage();
        GlobalLanguage(1033);
        Tim := 143059T;
        V := Tim;
        Run(Observer, V, '<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Second dec.><Comma,.>');
        Run(Observer, V, '<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Second dec.><Comma,,>');
        Run(Observer, V, '<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Second dec.><Comma, >');
        Run(Observer, V, '<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Second dec.><Comma,x>');
        Run(Observer, V, '<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Second dec.><Comma,;>');
        Run(Observer, V, '<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Second dec.><Comma>');
        Run(Observer, V, '<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Second dec.><Comma,.>Z');
        Run(Observer, V, '<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Second dec.>');
        GlobalLanguage(Lang);
        Observer.Expect('<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Second dec.><Comma,.>', '14:30:59');
        Observer.Expect('<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Second dec.><Comma,,>', '14:30:59');
        Observer.Expect('<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Second dec.><Comma, >', '14:30:59');
        Observer.Expect('<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Second dec.><Comma,x>', '14:30:59');
        Observer.Expect('<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Second dec.><Comma,;>', '14:30:59');
        Observer.Expect('<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Second dec.><Comma>', 'err:InvalidFormatString');
        Observer.Expect('<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Second dec.><Comma,.>Z', '14:30:59Z');
        Observer.Expect('<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Second dec.>', '14:30:59');
        Observer.Verify();
    end;

    [Test]
    procedure Time_143059_Cells2()
    var
        Observer: Codeunit "Probe Observer";
        V: Variant;
        Lang: Integer;
        Tim: Time;
    begin
        Lang := GlobalLanguage();
        GlobalLanguage(1033);
        Tim := 143059T;
        V := Tim;
        Run(Observer, V, '<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Second dec.><Comma,.><Comma,,>');
        GlobalLanguage(Lang);
        Observer.Expect('<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Second dec.><Comma,.><Comma,,>', '14:30:59');
        Observer.Verify();
    end;

    [Test]
    procedure Time_143059_Cells3()
    var
        Observer: Codeunit "Probe Observer";
        V: Variant;
        Lang: Integer;
        Tim: Time;
    begin
        Lang := GlobalLanguage();
        GlobalLanguage(1033);
        Tim := 143059T;
        V := Tim;
        Run(Observer, V, '<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Comma,.>');
        Run(Observer, V, '<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Comma,.><Second dec.>');
        Run(Observer, V, '<Comma,.><Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Second dec.>');
        Run(Observer, V, '<Hours24,2><Comma,.><Minutes,2>');
        Run(Observer, V, '<Comma,.>');
        Run(Observer, V, '<Comma>');
        Run(Observer, V, '<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Second dec.><Comma,.><Thousands>');
        Run(Observer, V, '<Standard Format,0><Comma,.>');
        GlobalLanguage(Lang);
        Observer.Expect('<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Comma,.>', '14:30:59');
        Observer.Expect('<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Comma,.><Second dec.>', '14:30:59');
        Observer.Expect('<Comma,.><Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Second dec.>', '14:30:59');
        Observer.Expect('<Hours24,2><Comma,.><Minutes,2>', '1430');
        Observer.Expect('<Comma,.>', '');
        Observer.Expect('<Comma>', 'err:InvalidFormatString');
        Observer.Expect('<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Second dec.><Comma,.><Thousands>', '14:30:590');
        Observer.Expect('<Standard Format,0><Comma,.>', ' 2:30:59 PM');
        Observer.Verify();
    end;

    [Test]
    procedure Time_143059_Cells4()
    var
        Observer: Codeunit "Probe Observer";
        V: Variant;
        Lang: Integer;
        Tim: Time;
    begin
        Lang := GlobalLanguage();
        GlobalLanguage(1033);
        Tim := 143059T;
        V := Tim;
        Run(Observer, V, '<Standard Format,2><Comma,.>');
        GlobalLanguage(Lang);
        Observer.Expect('<Standard Format,2><Comma,.>', '143059T');
        Observer.Verify();
    end;

    [Test]
    procedure Time_090500_050_Cells1()
    var
        Observer: Codeunit "Probe Observer";
        V: Variant;
        Lang: Integer;
        Tim: Time;
    begin
        Lang := GlobalLanguage();
        GlobalLanguage(1033);
        Tim := 090500.05T;
        V := Tim;
        Run(Observer, V, '<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Second dec.><Comma,.>');
        Run(Observer, V, '<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Second dec.><Comma,,>');
        Run(Observer, V, '<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Second dec.><Comma, >');
        Run(Observer, V, '<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Second dec.><Comma,x>');
        Run(Observer, V, '<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Second dec.><Comma,;>');
        Run(Observer, V, '<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Second dec.><Comma>');
        Run(Observer, V, '<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Second dec.><Comma,.>Z');
        Run(Observer, V, '<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Second dec.>');
        GlobalLanguage(Lang);
        Observer.Expect('<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Second dec.><Comma,.>', '09:05:00.05');
        Observer.Expect('<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Second dec.><Comma,,>', '09:05:00,05');
        Observer.Expect('<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Second dec.><Comma, >', '09:05:00 05');
        Observer.Expect('<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Second dec.><Comma,x>', '09:05:00x05');
        Observer.Expect('<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Second dec.><Comma,;>', '09:05:00;05');
        Observer.Expect('<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Second dec.><Comma>', 'err:InvalidFormatString');
        Observer.Expect('<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Second dec.><Comma,.>Z', '09:05:00.05Z');
        Observer.Expect('<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Second dec.>', '09:05:00.05');
        Observer.Verify();
    end;

    [Test]
    procedure Time_090500_050_Cells2()
    var
        Observer: Codeunit "Probe Observer";
        V: Variant;
        Lang: Integer;
        Tim: Time;
    begin
        Lang := GlobalLanguage();
        GlobalLanguage(1033);
        Tim := 090500.05T;
        V := Tim;
        Run(Observer, V, '<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Second dec.><Comma,.><Comma,,>');
        GlobalLanguage(Lang);
        Observer.Expect('<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Second dec.><Comma,.><Comma,,>', '09:05:00,05');
        Observer.Verify();
    end;

    [Test]
    procedure Time_090500_050_Cells3()
    var
        Observer: Codeunit "Probe Observer";
        V: Variant;
        Lang: Integer;
        Tim: Time;
    begin
        Lang := GlobalLanguage();
        GlobalLanguage(1033);
        Tim := 090500.05T;
        V := Tim;
        Run(Observer, V, '<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Comma,.>');
        Run(Observer, V, '<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Comma,.><Second dec.>');
        Run(Observer, V, '<Comma,.><Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Second dec.>');
        Run(Observer, V, '<Hours24,2><Comma,.><Minutes,2>');
        Run(Observer, V, '<Comma,.>');
        Run(Observer, V, '<Comma>');
        Run(Observer, V, '<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Second dec.><Comma,.><Thousands>');
        Run(Observer, V, '<Standard Format,0><Comma,.>');
        GlobalLanguage(Lang);
        Observer.Expect('<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Comma,.>', '09:05:00');
        Observer.Expect('<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Comma,.><Second dec.>', '09:05:00.05');
        Observer.Expect('<Comma,.><Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Second dec.>', '09:05:00.05');
        Observer.Expect('<Hours24,2><Comma,.><Minutes,2>', ' 905');
        Observer.Expect('<Comma,.>', '');
        Observer.Expect('<Comma>', 'err:InvalidFormatString');
        Observer.Expect('<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Second dec.><Comma,.><Thousands>', '09:05:00.0550');
        Observer.Expect('<Standard Format,0><Comma,.>', ' 9:05:00 AM');
        Observer.Verify();
    end;

    [Test]
    procedure Time_090500_050_Cells4()
    var
        Observer: Codeunit "Probe Observer";
        V: Variant;
        Lang: Integer;
        Tim: Time;
    begin
        Lang := GlobalLanguage();
        GlobalLanguage(1033);
        Tim := 090500.05T;
        V := Tim;
        Run(Observer, V, '<Standard Format,2><Comma,.>');
        GlobalLanguage(Lang);
        Observer.Expect('<Standard Format,2><Comma,.>', '090500.05T');
        Observer.Verify();
    end;

    [Test]
    procedure Time_Midnight_Cells1()
    var
        Observer: Codeunit "Probe Observer";
        V: Variant;
        Lang: Integer;
        Tim: Time;
    begin
        Lang := GlobalLanguage();
        GlobalLanguage(1033);
        Tim := 000000T;
        V := Tim;
        Run(Observer, V, '<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Second dec.><Comma,.>');
        Run(Observer, V, '<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Second dec.><Comma,,>');
        Run(Observer, V, '<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Second dec.><Comma, >');
        Run(Observer, V, '<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Second dec.><Comma,x>');
        Run(Observer, V, '<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Second dec.><Comma,;>');
        Run(Observer, V, '<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Second dec.><Comma>');
        Run(Observer, V, '<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Second dec.><Comma,.>Z');
        Run(Observer, V, '<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Second dec.>');
        GlobalLanguage(Lang);
        Observer.Expect('<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Second dec.><Comma,.>', '00:00:00');
        Observer.Expect('<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Second dec.><Comma,,>', '00:00:00');
        Observer.Expect('<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Second dec.><Comma, >', '00:00:00');
        Observer.Expect('<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Second dec.><Comma,x>', '00:00:00');
        Observer.Expect('<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Second dec.><Comma,;>', '00:00:00');
        Observer.Expect('<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Second dec.><Comma>', 'err:InvalidFormatString');
        Observer.Expect('<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Second dec.><Comma,.>Z', '00:00:00Z');
        Observer.Expect('<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Second dec.>', '00:00:00');
        Observer.Verify();
    end;

    [Test]
    procedure Time_Midnight_Cells2()
    var
        Observer: Codeunit "Probe Observer";
        V: Variant;
        Lang: Integer;
        Tim: Time;
    begin
        Lang := GlobalLanguage();
        GlobalLanguage(1033);
        Tim := 000000T;
        V := Tim;
        Run(Observer, V, '<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Second dec.><Comma,.><Comma,,>');
        GlobalLanguage(Lang);
        Observer.Expect('<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Second dec.><Comma,.><Comma,,>', '00:00:00');
        Observer.Verify();
    end;

    [Test]
    procedure Time_Midnight_Cells3()
    var
        Observer: Codeunit "Probe Observer";
        V: Variant;
        Lang: Integer;
        Tim: Time;
    begin
        Lang := GlobalLanguage();
        GlobalLanguage(1033);
        Tim := 000000T;
        V := Tim;
        Run(Observer, V, '<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Comma,.>');
        Run(Observer, V, '<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Comma,.><Second dec.>');
        Run(Observer, V, '<Comma,.><Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Second dec.>');
        Run(Observer, V, '<Hours24,2><Comma,.><Minutes,2>');
        Run(Observer, V, '<Comma,.>');
        Run(Observer, V, '<Comma>');
        Run(Observer, V, '<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Second dec.><Comma,.><Thousands>');
        Run(Observer, V, '<Standard Format,0><Comma,.>');
        GlobalLanguage(Lang);
        Observer.Expect('<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Comma,.>', '00:00:00');
        Observer.Expect('<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Comma,.><Second dec.>', '00:00:00');
        Observer.Expect('<Comma,.><Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Second dec.>', '00:00:00');
        Observer.Expect('<Hours24,2><Comma,.><Minutes,2>', ' 000');
        Observer.Expect('<Comma,.>', '');
        Observer.Expect('<Comma>', 'err:InvalidFormatString');
        Observer.Expect('<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Second dec.><Comma,.><Thousands>', '00:00:000');
        Observer.Expect('<Standard Format,0><Comma,.>', '12:00:00 AM');
        Observer.Verify();
    end;

    [Test]
    procedure Time_Midnight_Cells4()
    var
        Observer: Codeunit "Probe Observer";
        V: Variant;
        Lang: Integer;
        Tim: Time;
    begin
        Lang := GlobalLanguage();
        GlobalLanguage(1033);
        Tim := 000000T;
        V := Tim;
        Run(Observer, V, '<Standard Format,2><Comma,.>');
        GlobalLanguage(Lang);
        Observer.Expect('<Standard Format,2><Comma,.>', '000000T');
        Observer.Verify();
    end;

    [Test]
    procedure Time_235959_999_Cells1()
    var
        Observer: Codeunit "Probe Observer";
        V: Variant;
        Lang: Integer;
        Tim: Time;
    begin
        Lang := GlobalLanguage();
        GlobalLanguage(1033);
        Tim := 235959.999T;
        V := Tim;
        Run(Observer, V, '<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Second dec.><Comma,.>');
        Run(Observer, V, '<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Second dec.><Comma,,>');
        Run(Observer, V, '<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Second dec.><Comma, >');
        Run(Observer, V, '<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Second dec.><Comma,x>');
        Run(Observer, V, '<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Second dec.><Comma,;>');
        Run(Observer, V, '<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Second dec.><Comma>');
        Run(Observer, V, '<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Second dec.><Comma,.>Z');
        Run(Observer, V, '<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Second dec.>');
        GlobalLanguage(Lang);
        Observer.Expect('<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Second dec.><Comma,.>', '23:59:59.999');
        Observer.Expect('<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Second dec.><Comma,,>', '23:59:59,999');
        Observer.Expect('<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Second dec.><Comma, >', '23:59:59 999');
        Observer.Expect('<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Second dec.><Comma,x>', '23:59:59x999');
        Observer.Expect('<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Second dec.><Comma,;>', '23:59:59;999');
        Observer.Expect('<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Second dec.><Comma>', 'err:InvalidFormatString');
        Observer.Expect('<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Second dec.><Comma,.>Z', '23:59:59.999Z');
        Observer.Expect('<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Second dec.>', '23:59:59.999');
        Observer.Verify();
    end;

    [Test]
    procedure Time_235959_999_Cells2()
    var
        Observer: Codeunit "Probe Observer";
        V: Variant;
        Lang: Integer;
        Tim: Time;
    begin
        Lang := GlobalLanguage();
        GlobalLanguage(1033);
        Tim := 235959.999T;
        V := Tim;
        Run(Observer, V, '<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Second dec.><Comma,.><Comma,,>');
        GlobalLanguage(Lang);
        Observer.Expect('<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Second dec.><Comma,.><Comma,,>', '23:59:59,999');
        Observer.Verify();
    end;

    [Test]
    procedure Time_235959_999_Cells3()
    var
        Observer: Codeunit "Probe Observer";
        V: Variant;
        Lang: Integer;
        Tim: Time;
    begin
        Lang := GlobalLanguage();
        GlobalLanguage(1033);
        Tim := 235959.999T;
        V := Tim;
        Run(Observer, V, '<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Comma,.>');
        Run(Observer, V, '<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Comma,.><Second dec.>');
        Run(Observer, V, '<Comma,.><Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Second dec.>');
        Run(Observer, V, '<Hours24,2><Comma,.><Minutes,2>');
        Run(Observer, V, '<Comma,.>');
        Run(Observer, V, '<Comma>');
        Run(Observer, V, '<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Second dec.><Comma,.><Thousands>');
        Run(Observer, V, '<Standard Format,0><Comma,.>');
        GlobalLanguage(Lang);
        Observer.Expect('<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Comma,.>', '23:59:59');
        Observer.Expect('<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Comma,.><Second dec.>', '23:59:59.999');
        Observer.Expect('<Comma,.><Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Second dec.>', '23:59:59.999');
        Observer.Expect('<Hours24,2><Comma,.><Minutes,2>', '2359');
        Observer.Expect('<Comma,.>', '');
        Observer.Expect('<Comma>', 'err:InvalidFormatString');
        Observer.Expect('<Hours24,2><Filler Character,0>:<Minutes,2>:<Seconds,2><Second dec.><Comma,.><Thousands>', '23:59:59.999999');
        Observer.Expect('<Standard Format,0><Comma,.>', '11:59:59 PM');
        Observer.Verify();
    end;

    [Test]
    procedure Time_235959_999_Cells4()
    var
        Observer: Codeunit "Probe Observer";
        V: Variant;
        Lang: Integer;
        Tim: Time;
    begin
        Lang := GlobalLanguage();
        GlobalLanguage(1033);
        Tim := 235959.999T;
        V := Tim;
        Run(Observer, V, '<Standard Format,2><Comma,.>');
        GlobalLanguage(Lang);
        Observer.Expect('<Standard Format,2><Comma,.>', '235959.999T');
        Observer.Verify();
    end;
}
