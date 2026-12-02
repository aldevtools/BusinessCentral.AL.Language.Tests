codeunit 56762 "Test DateTime C CreateDateTime"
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
    procedure CreateDateTime_LeapYearFeb29_Works()
    var
        DT: DateTime;
    begin
        DT := CreateDateTime(20240229D, 120000T);
        Assert.AreNotEqual(0DT, DT, 'CreateDateTime with Feb 29 leap year must succeed and return non-zero');
        Assert.AreEqual(20240229D, DT2Date(DT), 'Date part must be Feb 29, 2024');
    end;
}
