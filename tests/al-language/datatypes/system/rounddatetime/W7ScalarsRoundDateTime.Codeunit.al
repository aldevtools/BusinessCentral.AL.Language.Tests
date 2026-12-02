// Batch 7 probes: Power, Text to Guid, Decimal multiplication, text order, DateTime + Decimal, RoundDateTime origin. Observe only.
codeunit 57040 "W7 Scalars RoundDateTime"
{
    Subtype = Test;
    TestPermissions = Disabled;

    local procedure DayStamp(Offset: Integer; Time: Time): DateTime
    begin
        exit(CreateDateTime(DMY2Date(4, 3, 2024) + Offset, Time));
    end;

    local procedure RoundedDown(Stamp: DateTime; Precision: BigInteger): Text
    begin
        exit(Format(RoundDateTime(Stamp, Precision, '<'), 0, 9));
    end;

    local procedure RoundedSeries(Precision: BigInteger; Days: Integer): Text
    var
        Offset: Integer;
        Result: Text;
    begin
        for Offset := 0 to Days - 1 do
            Result += CopyStr(Format(RoundDateTime(DayStamp(Offset, 100000T), Precision, '<'), 0, 9), 1, 16) + ' ';
        exit(Result);
    end;

    [Test]
    procedure RoundDateTime_OriginOfTheCount_ForPrecisionsThatDoNotDivideADay()
    var
        Observer: Codeunit "Probe Observer";
    begin
        // 700000 ms (11 min 40 s) divides no day: the count starts at an origin that these results reveal
        Observer.Observe('700000 2024-03-04 12:00:31', RoundedDown(DayStamp(0, 120031T), 700000));
        Observer.Observe('700000 2024-03-05 12:00:31', RoundedDown(DayStamp(1, 120031T), 700000));
        Observer.Observe('700000 2024-03-06 12:00:31', RoundedDown(DayStamp(2, 120031T), 700000));
        Observer.Observe('700000 2024-03-11 12:00:31', RoundedDown(DayStamp(7, 120031T), 700000));
        Observer.Observe('700000 2024-03-12 12:00:31', RoundedDown(DayStamp(8, 120031T), 700000));
        Observer.Observe('700000 2024-03-05 00:00:00', RoundedDown(DayStamp(1, 000000T), 700000));
        Observer.Observe('700000 2000-01-01 12:00:31', RoundedDown(CreateDateTime(DMY2Date(1, 1, 2000), 120031T), 700000));
        Observer.Observe('700000 1900-01-01 12:00:31', RoundedDown(CreateDateTime(DMY2Date(1, 1, 1900), 120031T), 700000));
        Observer.Observe('700000 1753-01-01 12:00:31', RoundedDown(CreateDateTime(DMY2Date(1, 1, 1753), 120031T), 700000));
        Observer.Observe('700000 2024-03-05 12:00:31 up', Format(RoundDateTime(DayStamp(1, 120031T), 700000, '>'), 0, 9));
        Observer.Expect('700000 2024-03-04 12:00:31', '2024-03-04T11:53:20Z');
        Observer.Expect('700000 2024-03-05 12:00:31', '2024-03-05T12:00:00Z');
        Observer.Expect('700000 2024-03-06 12:00:31', '2024-03-06T11:55:00Z');
        Observer.Expect('700000 2024-03-11 12:00:31', '2024-03-11T11:53:20Z');
        Observer.Expect('700000 2024-03-12 12:00:31', '2024-03-12T12:00:00Z');
        Observer.Expect('700000 2024-03-05 00:00:00', '2024-03-04T23:56:40Z');
        Observer.Expect('700000 2000-01-01 12:00:31', '2000-01-01T11:51:40Z');
        Observer.Expect('700000 1900-01-01 12:00:31', '1900-01-01T11:53:20Z');
        Observer.Expect('700000 1753-01-01 12:00:31', '1753-01-01T11:53:20Z');
        Observer.Expect('700000 2024-03-05 12:00:31 up', '2024-03-05T12:11:40Z');
        Observer.Verify();
    end;

    [Test]
    procedure RoundDateTime_OriginOfTheCount_1100000()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('1100000 2024-03-04 12:00:31', RoundedDown(DayStamp(0, 120031T), 1100000));
        Observer.Observe('1100000 2024-03-05 12:00:31', RoundedDown(DayStamp(1, 120031T), 1100000));
        Observer.Observe('1100000 2024-03-06 12:00:31', RoundedDown(DayStamp(2, 120031T), 1100000));
        Observer.Observe('1100000 2024-03-11 12:00:31', RoundedDown(DayStamp(7, 120031T), 1100000));
        Observer.Observe('1100000 2024-03-12 12:00:31', RoundedDown(DayStamp(8, 120031T), 1100000));
        Observer.Observe('1100000 2024-03-05 00:00:00', RoundedDown(DayStamp(1, 000000T), 1100000));
        Observer.Observe('1100000 2000-01-01 12:00:31', RoundedDown(CreateDateTime(DMY2Date(1, 1, 2000), 120031T), 1100000));
        Observer.Observe('1100000 1900-01-01 12:00:31', RoundedDown(CreateDateTime(DMY2Date(1, 1, 1900), 120031T), 1100000));
        Observer.Observe('1100000 up 2024-03-05 12:00:31', Format(RoundDateTime(DayStamp(1, 120031T), 1100000, '>'), 0, 9));
        Observer.Observe('1100000 nearest 2024-03-05 12:00:31', Format(RoundDateTime(DayStamp(1, 120031T), 1100000, '='), 0, 9));
        Observer.Expect('1100000 2024-03-04 12:00:31', '2024-03-04T11:51:40Z');
        Observer.Expect('1100000 2024-03-05 12:00:31', '2024-03-05T12:00:00Z');
        Observer.Expect('1100000 2024-03-06 12:00:31', '2024-03-06T11:50:00Z');
        Observer.Expect('1100000 2024-03-11 12:00:31', '2024-03-11T11:55:00Z');
        Observer.Expect('1100000 2024-03-12 12:00:31', '2024-03-12T11:45:00Z');
        Observer.Expect('1100000 2024-03-05 00:00:00', '2024-03-04T23:46:40Z');
        Observer.Expect('1100000 2000-01-01 12:00:31', '2000-01-01T11:48:20Z');
        Observer.Expect('1100000 1900-01-01 12:00:31', '1900-01-01T11:51:40Z');
        Observer.Expect('1100000 up 2024-03-05 12:00:31', '2024-03-05T12:18:20Z');
        Observer.Expect('1100000 nearest 2024-03-05 12:00:31', '2024-03-05T12:00:00Z');
        Observer.Verify();
    end;

    [Test]
    procedure RoundDateTime_OriginOfTheCount_MultiDayPrecisions()
    var
        Observer: Codeunit "Probe Observer";
    begin
        // 2, 3, 7 and 14 days in milliseconds; eight consecutive days from 2024-03-04 (a Monday) at 10:00
        Observer.Observe('2 days', RoundedSeries(172800000, 8));
        Observer.Observe('3 days', RoundedSeries(259200000, 8));
        Observer.Observe('7 days', RoundedSeries(604800000, 8));
        Observer.Observe('14 days', RoundedSeries(1209600000, 8));
        Observer.Observe('1 day', RoundedSeries(86400000, 3));
        Observer.Observe('5 days', RoundedSeries(432000000, 8));
        Observer.Observe('36 hours', RoundedSeries(129600000, 8));
        Observer.Expect('2 days', '2024-03-04T00:00 2024-03-04T00:00 2024-03-06T00:00 2024-03-06T00:00 2024-03-08T00:00 2024-03-08T00:00 2024-03-10T00:00 2024-03-10T00:00 ');
        Observer.Expect('3 days', '2024-03-04T00:00 2024-03-04T00:00 2024-03-04T00:00 2024-03-07T00:00 2024-03-07T00:00 2024-03-07T00:00 2024-03-10T00:00 2024-03-10T00:00 ');
        Observer.Expect('7 days', '2024-03-02T00:00 2024-03-02T00:00 2024-03-02T00:00 2024-03-02T00:00 2024-03-02T00:00 2024-03-09T00:00 2024-03-09T00:00 2024-03-09T00:00 ');
        Observer.Expect('14 days', '2024-03-02T00:00 2024-03-02T00:00 2024-03-02T00:00 2024-03-02T00:00 2024-03-02T00:00 2024-03-02T00:00 2024-03-02T00:00 2024-03-02T00:00 ');
        Observer.Expect('1 day', '2024-03-04T00:00 2024-03-05T00:00 2024-03-06T00:00 ');
        Observer.Expect('5 days', '2024-02-29T00:00 2024-03-05T00:00 2024-03-05T00:00 2024-03-05T00:00 2024-03-05T00:00 2024-03-05T00:00 2024-03-10T00:00 2024-03-10T00:00 ');
        Observer.Expect('36 hours', '2024-03-04T00:00 2024-03-04T00:00 2024-03-05T12:00 2024-03-07T00:00 2024-03-07T00:00 2024-03-08T12:00 2024-03-10T00:00 2024-03-10T00:00 ');
        Observer.Verify();
    end;
}
