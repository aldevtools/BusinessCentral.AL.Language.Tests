codeunit 56761 "Test DateTime Contract DT2Time"
{
    Subtype = Test;

    var
        Assert: Codeunit Assert;
        Cleanup: Codeunit ALTFixtureCleanup;

    trigger OnRun()
    begin
        Cleanup.Initialize();
    end;

    [Test]
    procedure DT2Time_ZeroDateTime_ReturnsZeroTime()
    begin
        Assert.AreEqual(0T, DT2Time(0DT), 'DT2Time(0DT) must return 0T');
    end;
}
