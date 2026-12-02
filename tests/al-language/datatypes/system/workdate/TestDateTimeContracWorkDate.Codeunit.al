codeunit 56763 "Test DateTime Contrac WorkDate"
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
    procedure WorkDate_IsSetableAndGettable()
    var
        OldDate: Date;
    begin
        OldDate := WorkDate();
        WorkDate(20240101D);
        Assert.AreEqual(20240101D, WorkDate(), 'WorkDate setter and getter must roundtrip');
        WorkDate(OldDate);
    end;
}
