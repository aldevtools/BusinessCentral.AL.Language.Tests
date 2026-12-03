codeunit 56759 "Test DateTime Contract General"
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
    procedure Duration_OneDayIs86400000Milliseconds()
    var
        Dur: Duration;
        DT1: DateTime;
        DT2: DateTime;
    begin
        Dur := 86400000;
        DT1 := CreateDateTime(20240101D, 000000T);
        DT2 := DT1 + Dur;
        Assert.AreEqual(20240102D, DT2Date(DT2), 'Adding 86400000ms Duration to midnight must advance by exactly 1 day');
    end;
}
