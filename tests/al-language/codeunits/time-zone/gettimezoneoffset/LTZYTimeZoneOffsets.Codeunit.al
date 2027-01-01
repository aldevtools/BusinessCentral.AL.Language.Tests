// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/application/system-application/codeunit/system.datetime.time-zone
// Scope: in-scope
// Fixtures used: shared Assert, ALT Fixture Cleanup
// Probe: al-runner issue 12824. "Time Zone".GetTimezoneOffset(DateTime, Text) of ten Windows time zone ids in 2026 and 2027.
//   Each test reads the offset at the start of the UTC year, then finds every change in the year to the second: the offset
//   one second before a change is the old one, at the change the new one.
//   The offsets come from the zone data of the server's operating system. The values below were measured on BC on Linux. A
//   difference in the nightly run on Windows is a difference between the two sets of zone data; the message shows both.
// Not asserted: the years 2000 to 2025.
// BC versions: 27, 28, 29

codeunit 79706 "LT ZY Time Zone Offsets"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Cleanup: Codeunit ALTFixtureCleanup;

    [Test]
    procedure Offsets2026And2027_WEurope()
    begin
        Check('W. Europe Standard Time', '60,2026-03-29T01:00:00Z>120,2026-10-25T01:00:00Z>60', '60,2027-03-28T01:00:00Z>120,2027-10-31T01:00:00Z>60');
    end;

    [Test]
    procedure Offsets2026And2027_Romance()
    begin
        Check('Romance Standard Time', '60,2026-03-29T01:00:00Z>120,2026-10-25T01:00:00Z>60', '60,2027-03-28T01:00:00Z>120,2027-10-31T01:00:00Z>60');
    end;

    [Test]
    procedure Offsets2026And2027_AusEastern()
    begin
        Check('AUS Eastern Standard Time', '660,2026-04-04T16:00:00Z>600,2026-10-03T16:00:00Z>660', '660,2027-04-03T16:00:00Z>600,2027-10-02T16:00:00Z>660');
    end;

    [Test]
    procedure Offsets2026And2027_Pacific()
    begin
        Check('Pacific Standard Time', '-480,2026-03-08T10:00:00Z>-420,2026-11-01T09:00:00Z>-480', '-480,2027-03-14T10:00:00Z>-420,2027-11-07T09:00:00Z>-480');
    end;

    [Test]
    procedure Offsets2026And2027_Mexico()
    begin
        Check('Central Standard Time (Mexico)', '-360', '-360');
    end;

    [Test]
    procedure Offsets2026And2027_Jordan()
    begin
        Check('Jordan Standard Time', '180', '180');
    end;

    [Test]
    procedure Offsets2026And2027_Greenland()
    begin
        Check('Greenland Standard Time', '-120,2026-03-29T01:00:00Z>-60,2026-10-25T01:00:00Z>-120', '-120,2027-03-28T01:00:00Z>-60,2027-10-31T01:00:00Z>-120');
    end;

    [Test]
    procedure Offsets2026And2027_Paraguay()
    begin
        Check('Paraguay Standard Time', '-180', '-180');
    end;

    [Test]
    procedure Offsets2026And2027_CentralAsia()
    begin
        Check('Central Asia Standard Time', '300', '300');
    end;

    [Test]
    procedure Offsets2026And2027_Qyzylorda()
    begin
        Check('Qyzylorda Standard Time', '300', '300');
    end;

    local procedure Check(ZoneId: Text; Expected2026: Text; Expected2027: Text)
    begin
        Cleanup.Initialize();
        Assert.AreEqual(
            '2026: ' + Expected2026 + '; 2027: ' + Expected2027,
            '2026: ' + OffsetsOfYear(ZoneId, 2026) + '; 2027: ' + OffsetsOfYear(ZoneId, 2027), ZoneId);
    end;

    // The offset in minutes at the start of the UTC year, then each UTC moment at which it changes and the new offset.
    local procedure OffsetsOfYear(ZoneId: Text; Year: Integer) Offsets: Text
    var
        From: DateTime;
        Till: DateTime;
        YearEnd: DateTime;
    begin
        From := YearStart(Year);
        YearEnd := YearStart(Year + 1) - 1000;
        Offsets := Format(OffsetMinutes(ZoneId, From), 0, 9);
        while From < YearEnd do begin
            Till := From + 86400000;
            if Till > YearEnd then
                Till := YearEnd;
            if OffsetMinutes(ZoneId, From) <> OffsetMinutes(ZoneId, Till) then
                Offsets += ChangeBetween(ZoneId, From, Till);
            From := Till;
        end;
    end;

    // The first second of the offset at Till, by halving the distance. At From the offset is another one.
    local procedure ChangeBetween(ZoneId: Text; From: DateTime; Till: DateTime): Text
    var
        Middle: DateTime;
        Distance: BigInteger;
        NewOffset: Integer;
    begin
        NewOffset := OffsetMinutes(ZoneId, Till);
        Distance := Till - From;
        while Distance > 1000 do begin
            Middle := From + (Distance div 2000) * 1000;
            if OffsetMinutes(ZoneId, Middle) = NewOffset then
                Till := Middle
            else
                From := Middle;
            Distance := Till - From;
        end;
        exit(',' + Format(Till, 0, 9) + '>' + Format(NewOffset, 0, 9));
    end;

    local procedure OffsetMinutes(ZoneId: Text; At: DateTime): Integer
    var
        TimeZone: Codeunit "Time Zone";
        Offset: Duration;
    begin
        Offset := TimeZone.GetTimezoneOffset(At, ZoneId);
        exit(Offset / 60000);
    end;

    local procedure YearStart(Year: Integer) Start: DateTime
    begin
        Evaluate(Start, Format(Year) + '-01-01T00:00:00Z', 9);
    end;
}
