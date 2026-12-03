codeunit 56760 "Test DateTime Contract DT2Date"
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
    procedure DT2Date_ZeroDateTime_ReturnsZeroDate()
    begin
        Assert.AreEqual(0D, DT2Date(0DT), 'DT2Date(0DT) must return 0D');
    end;
}
