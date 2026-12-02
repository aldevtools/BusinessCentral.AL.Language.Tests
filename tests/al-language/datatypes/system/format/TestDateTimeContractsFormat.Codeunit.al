codeunit 56756 "Test DateTime Contracts Format"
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
    procedure Format_ZeroDate_ReturnsEmpty()
    begin
        Assert.AreEqual('', Format(0D), 'Format(0D) must return empty string');
    end;

    [Test]
    procedure Format_ZeroTime_ReturnsEmpty()
    begin
        Assert.AreEqual('', Format(0T), 'Format(0T) must return empty string');
    end;

    [Test]
    procedure Format_ZeroDateTime_ReturnsEmpty()
    begin
        Assert.AreEqual('', Format(0DT), 'Format(0DT) must return empty string');
    end;
}
