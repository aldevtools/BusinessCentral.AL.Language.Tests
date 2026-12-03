codeunit 56758 "Test DateTime Contr NormalDate"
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
    procedure NormalDate_NormalDate_ReturnsSame()
    begin
        Assert.AreEqual(20240315D, NormalDate(20240315D), 'NormalDate on normal date must return unchanged');
    end;

    [Test]
    procedure NormalDate_ClosingDate_ReturnsBase()
    var
        CD: Date;
        ND: Date;
    begin
        CD := ClosingDate(20241231D);
        ND := NormalDate(CD);
        Assert.AreEqual(20241231D, ND, 'NormalDate on closing date must return the underlying normal date');
    end;
}
