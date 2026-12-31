// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/application/base-application/codeunit/system.reflection.type-helper
// Scope: in-scope
// Fixtures used: shared Assert, ALT Fixture Cleanup
// Probe: al-runner issue 10016. "Type Helper".GetTimezoneOffset with a Windows time zone id that exists and with one that
//   does not.
// Not asserted: the Windows ids that the host's time zone data may not resolve; they need a measurement on Windows.
// BC versions: 27, 28, 29

codeunit 79705 "LT OTZ Type Helper Zone Id"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Cleanup: Codeunit ALTFixtureCleanup;

    [Test]
    procedure GetTimezoneOffset_UnknownId_ErrorText()
    var
        Offset: Duration;
    begin
        Cleanup.Initialize();
        Assert.IsFalse(TryOffset('No Such Zone', Offset), 'an unknown id raises');
        Assert.AreEqual(
            'A call to System.TimeZoneInfo.FindSystemTimeZoneById failed with this message: The time zone ID ''No Such Zone'' was not found on the local computer.',
            GetLastErrorText(), 'error text');
    end;

    [Test]
    procedure GetTimezoneOffset_WEuropeStandardTime_Resolves()
    var
        Offset: Duration;
        Expected: Duration;
    begin
        Cleanup.Initialize();
        Expected := 3600000;
        Assert.IsTrue(TryOffset('W. Europe Standard Time', Offset), 'the id resolves');
        // The base offset of the zone, so it does not change with daylight saving time.
        Assert.AreEqual(Expected, Offset, 'offset');
    end;

    [TryFunction]
    local procedure TryOffset(ZoneId: Text; var Offset: Duration)
    var
        TypeHelper: Codeunit "Type Helper";
    begin
        TypeHelper.GetTimezoneOffset(Offset, ZoneId);
    end;
}
