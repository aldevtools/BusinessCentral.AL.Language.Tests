// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/application/system-application/codeunit/system.datetime.time-zone
// Scope: in-scope
// Fixtures used: shared Assert, ALT Fixture Cleanup
// Probe: al-runner issue 12824. "Time Zone".GetTimezoneOffset(DateTime, Text) of ten Windows time zone ids in 2026 and 2027,
//   and of 139 Windows time zone ids (the CLDR list) in 2026 to 2036 (EveryZone2026To2036). Each test reads the offset at the start of the UTC year, then finds every change in the year to the second: the offset
//   one second before a change is the old one, at the change the new one.
//   The offsets come from the zone data of the server's operating system. The values below were measured on BC on Linux. A
//   difference in the nightly run on Windows is a difference between the two sets of zone data; the message shows both.
// Not asserted: the years 2000 to 2025.
// BC versions: 27, 28, 29

codeunit 79707 "LT ZY Time Zone Offsets"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Cleanup: Codeunit ALTFixtureCleanup;
        Differences: TextBuilder;
        Differing: TextBuilder;
        DifferingCount: Integer;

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

    // Every Windows time zone id, each year from 2026 to 2036, in one test. The data is grouped: ids with the same offsets
    // share one line. The failure lists every id that differs, so one run of a server with other zone data shows them all.
    // One year of one zone is written as the offset at the start of the UTC year, then per change ' MMddHHmm>offset'.
    // A zone whose years are all equal is written once; otherwise the eleven years are joined with '|'.
    [Test]
    procedure EveryZone2026To2036()
    begin
        Cleanup.Initialize();
        Clear(Differences);
        Clear(Differing);
        DifferingCount := 0;
        CheckConstantZones();
        CheckChangingZones();
        if DifferingCount <> 0 then
            Error('%1 zones differ: %2First differences: %3', DifferingCount, Differing.ToText(), Differences.ToText());
    end;

    local procedure CheckConstantZones()
    begin
        Zones('0', 'Greenwich Standard Time;Sao Tome Standard Time;UTC');
        Zones('60', 'W. Central Africa Standard Time');
        Zones('-60', 'Cape Verde Standard Time');
        Zones('120', 'Kaliningrad Standard Time;Libya Standard Time;Namibia Standard Time;South Africa Standard Time;South Sudan Standard Time;Sudan Standard Time');
        Zones('180', 'Arab Standard Time;Arabic Standard Time;Belarus Standard Time;E. Africa Standard Time;Jordan Standard Time;Russian Standard Time;Syria Standard Time;Turkey Standard Time;Volgograd Standard Time');
        Zones('210', 'Iran Standard Time');
        Zones('240', 'Arabian Standard Time;Astrakhan Standard Time;Azerbaijan Standard Time;Caucasus Standard Time;Georgian Standard Time;Mauritius Standard Time;Russia Time Zone 3;Saratov Standard Time');
        Zones('270', 'Afghanistan Standard Time');
        Zones('300', 'Ekaterinburg Standard Time;Pakistan Standard Time;Qyzylorda Standard Time;West Asia Standard Time');
        Zones('330', 'India Standard Time;Sri Lanka Standard Time');
        Zones('345', 'Nepal Standard Time');
        Zones('360', 'Bangladesh Standard Time;Central Asia Standard Time;Omsk Standard Time');
        Zones('390', 'Myanmar Standard Time');
        Zones('420', 'Altai Standard Time;N. Central Asia Standard Time;North Asia Standard Time;SE Asia Standard Time;Tomsk Standard Time;W. Mongolia Standard Time');
        Zones('480', 'China Standard Time;North Asia East Standard Time;Singapore Standard Time;Taipei Standard Time;Ulaanbaatar Standard Time;W. Australia Standard Time');
        Zones('525', 'Aus Central W. Standard Time');
        Zones('540', 'Korea Standard Time;North Korea Standard Time;Tokyo Standard Time;Transbaikal Standard Time;Yakutsk Standard Time');
        Zones('570', 'AUS Central Standard Time');
        Zones('600', 'E. Australia Standard Time;Vladivostok Standard Time;West Pacific Standard Time');
        Zones('660', 'Bougainville Standard Time;Central Pacific Standard Time;Magadan Standard Time;Russia Time Zone 10;Sakhalin Standard Time');
        Zones('720', 'Fiji Standard Time;Russia Time Zone 11;UTC+12');
        Zones('780', 'Samoa Standard Time;Tonga Standard Time;UTC+13');
        Zones('840', 'Line Islands Standard Time');
        Zones('-120', 'UTC-02');
        Zones('-180', 'Argentina Standard Time;Bahia Standard Time;E. South America Standard Time;Magallanes Standard Time;Montevideo Standard Time;Paraguay Standard Time;SA Eastern Standard Time;Tocantins Standard Time');
        Zones('-240', 'Central Brazilian Standard Time;SA Western Standard Time;Venezuela Standard Time');
        Zones('-300', 'Eastern Standard Time (Mexico);SA Pacific Standard Time');
        Zones('-360', 'Canada Central Standard Time;Central America Standard Time;Central Standard Time (Mexico)');
        Zones('-420', 'Mountain Standard Time (Mexico);US Mountain Standard Time;Yukon Standard Time');
        Zones('-480', 'UTC-08');
        Zones('-540', 'UTC-09');
        Zones('-570', 'Marquesas Standard Time');
        Zones('-600', 'Hawaiian Standard Time');
        Zones('-660', 'UTC-11');
        Zones('-720', 'Dateline Standard Time');
    end;

    // The dates of the two changes in each year, 'MMdd-MMdd' from 2026 to 2036, shared by the zones of one kind.
    local procedure CheckChangingZones()
    var
        Europe: Text;
        America: Text;
        Chile: Text;
        Australia: Text;
        NewZealand: Text;
    begin
        Europe := '0329-1025 0328-1031 0326-1029 0325-1028 0331-1027 0330-1026 0328-1031 0327-1030 0326-1029 0325-1028 0330-1026';
        America := '0308-1101 0314-1107 0312-1105 0311-1104 0310-1103 0309-1102 0314-1107 0313-1106 0312-1105 0311-1104 0309-1102';
        Chile := '0405-0906 0404-0905 0402-0903 0408-0902 0407-0908 0406-0907 0404-0905 0403-0904 0402-0903 0408-0902 0406-0907';
        Australia := '0404-1003 0403-1002 0401-0930 0331-1006 0406-1005 0405-1004 0403-1002 0402-1001 0401-0930 0331-1006 0405-1004';
        NewZealand := '0404-0926 0403-0925 0401-0923 0331-0929 0406-0928 0405-0927 0403-0925 0402-0924 0401-0923 0331-0929 0405-0927';

        Zones('60 02150200>0 03220200>60 09200100>0|0|0|0|0|0|0|0|0|0|0', 'Morocco Standard Time');
        Changing('0', '60', '0100', '0100', Europe, 'GMT Standard Time');
        Changing('-60', '0', '0100', '0100', Europe, 'Azores Standard Time');
        Changing('60', '120', '0100', '0100', Europe, 'Central Europe Standard Time;Central European Standard Time;Romance Standard Time;W. Europe Standard Time');
        Changing('-120', '-60', '0100', '0100', Europe, 'Greenland Standard Time');
        Changing('120', '180', '0100', '0100', Europe, 'E. Europe Standard Time;FLE Standard Time;GTB Standard Time');
        Changing('120', '180', '0000', '2300',
            '0327-1024 0326-1030 0324-1028 0323-1027 0329-1026 0328-1025 0326-1030 0325-1029 0324-1028 0323-1027 0328-1025',
            'Israel Standard Time');
        Changing('120', '180', '0000', '2300',
            '0328-1023 0327-1029 0325-1027 0324-1026 0330-1025 0329-1024 0327-1029 0326-1028 0325-1027 0324-1026 0329-1017',
            'West Bank Standard Time');
        Changing('120', '180', '2200', '2100',
            '0328-1024 0327-1030 0325-1028 0324-1027 0330-1026 0329-1025 0327-1030 0326-1029 0325-1028 0324-1027 0329-1025',
            'Middle East Standard Time');
        Changing('120', '180', '2200', '2100',
            '0423-1029 0429-1028 0427-1026 0426-1025 0425-1031 0424-1030 0429-1028 0428-1027 0427-1026 0426-1025 0424-1030',
            'Egypt Standard Time');
        // Cuba: in this zone data daylight saving time does not end in 2026.
        Zones('-300 03080500>-240|-240 11070500>-300|' + Years('-300', '-240', '0500', '0500', CopyStr(America, 21)), 'Cuba Standard Time');
        Changing('630', '570', '1630', '1630', Australia, 'Cen. Australia Standard Time');
        Changing('660', '630', '1500', '1530', Australia, 'Lord Howe Standard Time');
        Changing('660', '600', '1600', '1600', Australia, 'AUS Eastern Standard Time;Tasmania Standard Time');
        Changing('720', '660', '1500', '1500', Australia, 'Norfolk Standard Time');
        Changing('780', '720', '1400', '1400', NewZealand, 'New Zealand Standard Time');
        Changing('825', '765', '1400', '1400', NewZealand, 'Chatham Islands Standard Time');
        Changing('-180', '-120', '0500', '0400', America, 'Saint Pierre Standard Time');
        Changing('-180', '-240', '0300', '0400', Chile, 'Pacific SA Standard Time');
        Changing('-300', '-360', '0300', '0400', Chile, 'Easter Island Standard Time');
        Changing('-210', '-150', '0530', '0430', America, 'Newfoundland Standard Time');
        Changing('-240', '-180', '0600', '0500', America, 'Atlantic Standard Time');
        Changing('-300', '-240', '0700', '0600', America, 'Eastern Standard Time;Haiti Standard Time;Turks And Caicos Standard Time;US Eastern Standard Time');
        Changing('-360', '-300', '0800', '0700', America, 'Central Standard Time');
        Changing('-420', '-360', '0900', '0800', America, 'Mountain Standard Time');
        Changing('-480', '-420', '1000', '0900', America, 'Pacific Standard Time;Pacific Standard Time (Mexico)');
        Changing('-540', '-480', '1100', '1000', America, 'Alaskan Standard Time');
        Changing('-600', '-540', '1200', '1100', America, 'Aleutian Standard Time');
    end;

    local procedure Changing(AtStart: Text; Between: Text; FirstTime: Text; SecondTime: Text; Dates: Text; Ids: Text)
    begin
        Zones(Years(AtStart, Between, FirstTime, SecondTime, Dates), Ids);
    end;

    local procedure Years(AtStart: Text; Between: Text; FirstTime: Text; SecondTime: Text; Dates: Text) Joined: Text
    var
        Pair: Text;
    begin
        foreach Pair in Dates.Split(' ') do begin
            if Joined <> '' then
                Joined += '|';
            Joined += AtStart + ' ' + CopyStr(Pair, 1, 4) + FirstTime + '>' + Between + ' ' + CopyStr(Pair, 6, 4) + SecondTime + '>' + AtStart;
        end;
    end;

    local procedure Zones(Expected: Text; Ids: Text)
    var
        ZoneId: Text;
        Got: Text;
    begin
        foreach ZoneId in Ids.Split(';') do begin
            if not TryAllYears(ZoneId, Got) then
                Got := GetLastErrorText();
            if Got <> Expected then begin
                DifferingCount += 1;
                Differing.Append(ZoneId + '; ');
                if StrLen(Differences.ToText()) < 1200 then
                    Differences.Append(ZoneId + ' = ' + CopyStr(Got, 1, 250) + ' # ');
            end;
        end;
    end;

    [TryFunction]
    local procedure TryAllYears(ZoneId: Text; var All: Text)
    var
        OneYear: Text;
        First: Text;
        Year: Integer;
        Same: Boolean;
    begin
        Same := true;
        All := '';
        for Year := 2026 to 2036 do begin
            OneYear := Compact(OffsetsOfYear(ZoneId, Year));
            if Year = 2026 then begin
                First := OneYear;
                All := OneYear;
            end else begin
                All += '|' + OneYear;
                Same := Same and (OneYear = First);
            end;
        end;
        if Same then
            All := First;
    end;

    // '60,2026-03-29T01:00:00Z>120' to '60 03290100>120'. A change that is not on a full minute keeps its seconds.
    local procedure Compact(Offsets: Text) Short: Text
    var
        Part: Text;
        Seconds: Text;
    begin
        foreach Part in Offsets.Split(',') do
            if Short = '' then
                Short := Part
            else begin
                Seconds := CopyStr(Part, 18, 2);
                if Seconds = '00' then
                    Seconds := ''
                else
                    Seconds := 's' + Seconds;
                Short += ' ' + CopyStr(Part, 6, 2) + CopyStr(Part, 9, 2) + CopyStr(Part, 12, 2) + CopyStr(Part, 15, 2) + Seconds
                    + CopyStr(Part, StrPos(Part, '>'));
            end;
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
