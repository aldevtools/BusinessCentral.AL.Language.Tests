// BC Documentation: https://learn.microsoft.com/dynamics365/business-central/dev-itpro/developer/methods-auto/jsonvalue/jsonvalue-asdatetime-method
// Scope: in-scope
// Fixtures used: Probe Observer (69160)
// Probe (al-runner issue 11507): which DateTime AsDateTime reads from a JSON text near 0001-01-01, by its offset, decimals and day.
//   Every text is read by JsonValue.ReadFrom and AsDateTime. JsonBlankDateTimeText.al measures the ways to read and the inserts.
//   The result line is 'dt=<the DateTime, Format 9> 0DT=<is it equal to 0DT>'.
// Results: measured on 28.5: an instant of 0001-01-01 00:00 UTC is 0DT; an instant before it is that time of day on 0001-01-01; the
//   instant 0001-01-02 00:00 UTC is 0000-01-01 00:00; other instants are themselves.
// Not measured: a session time zone other than the one of the test session, the insert of these values, offsets beyond 14 hours.
// BC versions: 27, 28, 29

codeunit 80590 "JSON DateTime NearMin Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";

    [Test]
    procedure JsonValue_AsDateTime_Midnight_OneDecimalZ_Reads()
    // CLAIM: the JSON text '0001-01-01T00:00:00.0Z' read by AsDateTime is 0DT.
    begin
        Observer.Expect('result', 'dt= 0DT=Yes');
        Observer.Observe('result', Read('0001-01-01T00:00:00.0Z'));
        Observer.Verify();
    end;

    [Test]
    procedure JsonValue_AsDateTime_Midnight_TwoDecimals_Reads()
    // CLAIM: the JSON text '0001-01-01T00:00:00.00' read by AsDateTime is 0DT.
    begin
        Observer.Expect('result', 'dt= 0DT=Yes');
        Observer.Observe('result', Read('0001-01-01T00:00:00.00'));
        Observer.Verify();
    end;

    [Test]
    procedure JsonValue_AsDateTime_Midnight_ThreeDecimalsZ_Reads()
    // CLAIM: the JSON text '0001-01-01T00:00:00.000Z' read by AsDateTime is 0DT.
    begin
        Observer.Expect('result', 'dt= 0DT=Yes');
        Observer.Observe('result', Read('0001-01-01T00:00:00.000Z'));
        Observer.Verify();
    end;

    [Test]
    procedure JsonValue_AsDateTime_Midnight_DecimalsOffsetZero_Reads()
    // CLAIM: the JSON text '0001-01-01T00:00:00.000+00:00' read by AsDateTime is 0DT.
    begin
        Observer.Expect('result', 'dt= 0DT=Yes');
        Observer.Observe('result', Read('0001-01-01T00:00:00.000+00:00'));
        Observer.Verify();
    end;

    [Test]
    procedure JsonValue_AsDateTime_Midnight_MinusZeroOffset_Reads()
    // CLAIM: the JSON text '0001-01-01T00:00:00-00:00' read by AsDateTime is 0DT.
    begin
        Observer.Expect('result', 'dt= 0DT=Yes');
        Observer.Observe('result', Read('0001-01-01T00:00:00-00:00'));
        Observer.Verify();
    end;

    [Test]
    procedure JsonValue_AsDateTime_TwoOClock_OffsetPlus2_Reads()
    // CLAIM: the JSON text '0001-01-01T02:00:00+02:00' read by AsDateTime is 0DT.
    begin
        Observer.Expect('result', 'dt= 0DT=Yes');
        Observer.Observe('result', Read('0001-01-01T02:00:00+02:00'));
        Observer.Verify();
    end;

    [Test]
    procedure JsonValue_AsDateTime_Midnight_OffsetPlus1Minute_Reads()
    // CLAIM: the JSON text '0001-01-01T00:00:00+00:01' read by AsDateTime is that time of day on 0001-01-01.
    begin
        Observer.Expect('result', 'dt=0001-01-01T23:59:00Z 0DT=No');
        Observer.Observe('result', Read('0001-01-01T00:00:00+00:01'));
        Observer.Verify();
    end;

    [Test]
    procedure JsonValue_AsDateTime_Midnight_OffsetMinus1Minute_Reads()
    // CLAIM: the JSON text '0001-01-01T00:00:00-00:01' read by AsDateTime is that time of day on 0001-01-01.
    begin
        Observer.Expect('result', 'dt=0001-01-01T00:01:00Z 0DT=No');
        Observer.Observe('result', Read('0001-01-01T00:00:00-00:01'));
        Observer.Verify();
    end;

    [Test]
    procedure JsonValue_AsDateTime_Midnight_OffsetPlus30Minutes_Reads()
    // CLAIM: the JSON text '0001-01-01T00:00:00+00:30' read by AsDateTime is that time of day on 0001-01-01.
    begin
        Observer.Expect('result', 'dt=0001-01-01T23:30:00Z 0DT=No');
        Observer.Observe('result', Read('0001-01-01T00:00:00+00:30'));
        Observer.Verify();
    end;

    [Test]
    procedure JsonValue_AsDateTime_Midnight_OffsetPlus1_Reads()
    // CLAIM: the JSON text '0001-01-01T00:00:00+01:00' read by AsDateTime is that time of day on 0001-01-01.
    begin
        Observer.Expect('result', 'dt=0001-01-01T23:00:00Z 0DT=No');
        Observer.Observe('result', Read('0001-01-01T00:00:00+01:00'));
        Observer.Verify();
    end;

    [Test]
    procedure JsonValue_AsDateTime_Midnight_OffsetPlus14_Reads()
    // CLAIM: the JSON text '0001-01-01T00:00:00+14:00' read by AsDateTime is that time of day on 0001-01-01.
    begin
        Observer.Expect('result', 'dt=0001-01-01T10:00:00Z 0DT=No');
        Observer.Observe('result', Read('0001-01-01T00:00:00+14:00'));
        Observer.Verify();
    end;

    [Test]
    procedure JsonValue_AsDateTime_OneOClock_OffsetPlus2_Reads()
    // CLAIM: the JSON text '0001-01-01T01:00:00+02:00' read by AsDateTime is that time of day on 0001-01-01.
    begin
        Observer.Expect('result', 'dt=0001-01-01T23:00:00Z 0DT=No');
        Observer.Observe('result', Read('0001-01-01T01:00:00+02:00'));
        Observer.Verify();
    end;

    [Test]
    procedure JsonValue_AsDateTime_BeforeTwo_OffsetPlus2_Reads()
    // CLAIM: the JSON text '0001-01-01T01:59:59.999+02:00' read by AsDateTime is that time of day on 0001-01-01.
    begin
        Observer.Expect('result', 'dt=0001-01-01T23:59:59.999Z 0DT=No');
        Observer.Observe('result', Read('0001-01-01T01:59:59.999+02:00'));
        Observer.Verify();
    end;

    [Test]
    procedure JsonValue_AsDateTime_ThreeOClock_OffsetPlus2_Reads()
    // CLAIM: the JSON text '0001-01-01T03:00:00+02:00' read by AsDateTime is that time of day on 0001-01-01.
    begin
        Observer.Expect('result', 'dt=0001-01-01T01:00:00Z 0DT=No');
        Observer.Observe('result', Read('0001-01-01T03:00:00+02:00'));
        Observer.Verify();
    end;

    [Test]
    procedure JsonValue_AsDateTime_Noon_OffsetPlus14_Reads()
    // CLAIM: the JSON text '0001-01-01T12:00:00+14:00' read by AsDateTime is that time of day on 0001-01-01.
    begin
        Observer.Expect('result', 'dt=0001-01-01T22:00:00Z 0DT=No');
        Observer.Observe('result', Read('0001-01-01T12:00:00+14:00'));
        Observer.Verify();
    end;

    [Test]
    procedure JsonValue_AsDateTime_OneMillisecond_OffsetPlus2_Reads()
    // CLAIM: the JSON text '0001-01-01T00:00:00.001+02:00' read by AsDateTime is that time of day on 0001-01-01.
    begin
        Observer.Expect('result', 'dt=0001-01-01T22:00:00.001Z 0DT=No');
        Observer.Observe('result', Read('0001-01-01T00:00:00.001+02:00'));
        Observer.Verify();
    end;

    [Test]
    procedure JsonValue_AsDateTime_SecondDay_ThreeDecimals_Reads()
    // CLAIM: the JSON text '0001-01-02T00:00:00.000' read by AsDateTime is 0000-01-01 00:00.
    begin
        Observer.Expect('result', 'dt=0000-01-01T00:00:00Z 0DT=No');
        Observer.Observe('result', Read('0001-01-02T00:00:00.000'));
        Observer.Verify();
    end;

    [Test]
    procedure JsonValue_AsDateTime_SecondDay_SevenDecimals_Reads()
    // CLAIM: the JSON text '0001-01-02T00:00:00.0000000' read by AsDateTime is 0000-01-01 00:00.
    begin
        Observer.Expect('result', 'dt=0000-01-01T00:00:00Z 0DT=No');
        Observer.Observe('result', Read('0001-01-02T00:00:00.0000000'));
        Observer.Verify();
    end;

    [Test]
    procedure JsonValue_AsDateTime_SecondDay_Z_Reads()
    // CLAIM: the JSON text '0001-01-02T00:00:00Z' read by AsDateTime is 0000-01-01 00:00.
    begin
        Observer.Expect('result', 'dt=0000-01-01T00:00:00Z 0DT=No');
        Observer.Observe('result', Read('0001-01-02T00:00:00Z'));
        Observer.Verify();
    end;

    [Test]
    procedure JsonValue_AsDateTime_SecondDay_OffsetZero_Reads()
    // CLAIM: the JSON text '0001-01-02T00:00:00+00:00' read by AsDateTime is 0000-01-01 00:00.
    begin
        Observer.Expect('result', 'dt=0000-01-01T00:00:00Z 0DT=No');
        Observer.Observe('result', Read('0001-01-02T00:00:00+00:00'));
        Observer.Verify();
    end;

    [Test]
    procedure JsonValue_AsDateTime_SecondDay_TwoOClockOffsetPlus2_Reads()
    // CLAIM: the JSON text '0001-01-02T02:00:00+02:00' read by AsDateTime is 0000-01-01 00:00.
    begin
        Observer.Expect('result', 'dt=0000-01-01T00:00:00Z 0DT=No');
        Observer.Observe('result', Read('0001-01-02T02:00:00+02:00'));
        Observer.Verify();
    end;

    [Test]
    procedure JsonValue_AsDateTime_FirstDay_TenPMOffsetMinus2_Reads()
    // CLAIM: the JSON text '0001-01-01T22:00:00-02:00' read by AsDateTime is 0000-01-01 00:00.
    begin
        Observer.Expect('result', 'dt=0000-01-01T00:00:00Z 0DT=No');
        Observer.Observe('result', Read('0001-01-01T22:00:00-02:00'));
        Observer.Verify();
    end;

    [Test]
    procedure JsonValue_AsDateTime_SecondDay_OffsetPlus2_Reads()
    // CLAIM: the JSON text '0001-01-02T00:00:00+02:00' read by AsDateTime is that instant in UTC.
    begin
        Observer.Expect('result', 'dt=0001-01-01T22:00:00Z 0DT=No');
        Observer.Observe('result', Read('0001-01-02T00:00:00+02:00'));
        Observer.Verify();
    end;

    [Test]
    procedure JsonValue_AsDateTime_SecondDay_OffsetMinus2_Reads()
    // CLAIM: the JSON text '0001-01-02T00:00:00-02:00' read by AsDateTime is that instant in UTC.
    begin
        Observer.Expect('result', 'dt=0001-01-02T02:00:00Z 0DT=No');
        Observer.Observe('result', Read('0001-01-02T00:00:00-02:00'));
        Observer.Verify();
    end;

    [Test]
    procedure JsonValue_AsDateTime_SecondDay_OneMillisecond_Reads()
    // CLAIM: the JSON text '0001-01-02T00:00:00.001' read by AsDateTime is that instant in UTC.
    begin
        Observer.Expect('result', 'dt=0001-01-02T00:00:00.001Z 0DT=No');
        Observer.Observe('result', Read('0001-01-02T00:00:00.001'));
        Observer.Verify();
    end;

    [Test]
    procedure JsonValue_AsDateTime_SecondDay_OneSecond_Reads()
    // CLAIM: the JSON text '0001-01-02T00:00:01' read by AsDateTime is that instant in UTC.
    begin
        Observer.Expect('result', 'dt=0001-01-02T00:00:01Z 0DT=No');
        Observer.Observe('result', Read('0001-01-02T00:00:01'));
        Observer.Verify();
    end;

    [Test]
    procedure JsonValue_AsDateTime_SecondDay_Noon_Reads()
    // CLAIM: the JSON text '0001-01-02T12:00:00' read by AsDateTime is that instant in UTC.
    begin
        Observer.Expect('result', 'dt=0001-01-02T12:00:00Z 0DT=No');
        Observer.Observe('result', Read('0001-01-02T12:00:00'));
        Observer.Verify();
    end;

    [Test]
    procedure JsonValue_AsDateTime_SecondDay_LastMillisecond_Reads()
    // CLAIM: the JSON text '0001-01-02T23:59:59.999' read by AsDateTime is that instant in UTC.
    begin
        Observer.Expect('result', 'dt=0001-01-02T23:59:59.999Z 0DT=No');
        Observer.Observe('result', Read('0001-01-02T23:59:59.999'));
        Observer.Verify();
    end;

    [Test]
    procedure JsonValue_AsDateTime_ThirdDay_OffsetPlus2_Reads()
    // CLAIM: the JSON text '0001-01-03T00:00:00+02:00' read by AsDateTime is that instant in UTC.
    begin
        Observer.Expect('result', 'dt=0001-01-02T22:00:00Z 0DT=No');
        Observer.Observe('result', Read('0001-01-03T00:00:00+02:00'));
        Observer.Verify();
    end;

    [Test]
    procedure JsonValue_AsDateTime_FourthDay_Reads()
    // CLAIM: the JSON text '0001-01-04T00:00:00' read by AsDateTime is that instant in UTC.
    begin
        Observer.Expect('result', 'dt=0001-01-04T00:00:00Z 0DT=No');
        Observer.Observe('result', Read('0001-01-04T00:00:00'));
        Observer.Verify();
    end;

    [Test]
    procedure JsonValue_AsDateTime_February_Reads()
    // CLAIM: the JSON text '0001-02-01T00:00:00' read by AsDateTime is that instant in UTC.
    begin
        Observer.Expect('result', 'dt=0001-02-01T00:00:00Z 0DT=No');
        Observer.Observe('result', Read('0001-02-01T00:00:00'));
        Observer.Verify();
    end;

    [Test]
    procedure JsonValue_AsDateTime_Year2_SecondDay_Reads()
    // CLAIM: the JSON text '0002-01-02T00:00:00' read by AsDateTime is that instant in UTC.
    begin
        Observer.Expect('result', 'dt=0002-01-02T00:00:00Z 0DT=No');
        Observer.Observe('result', Read('0002-01-02T00:00:00'));
        Observer.Verify();
    end;

    local procedure Read(JsonText: Text): Text
    var
        V: JsonValue;
        Value: DateTime;
    begin
        Clear(Observer);
        V.ReadFrom('"' + JsonText + '"');
        Value := V.AsDateTime();
        exit('dt=' + Format(Value, 0, 9) + ' 0DT=' + Format(Value = 0DT));
    end;
}
