codeunit 56757 "Test DateTime Contr Arithmetic"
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
    procedure DateTime_Plus_Duration_AdvancesTime()
    var
        DT: DateTime;
        Dur: Duration;
        DT2: DateTime;
    begin
        DT := CreateDateTime(20240101D, 120000T);
        Dur := 3600000;
        DT2 := DT + Dur;
        Assert.AreEqual(130000T, DT2Time(DT2), 'Adding 3600000ms to 12:00:00 must give 13:00:00');
    end;

    [Test]
    procedure DateTime_Minus_DateTime_GivesDuration()
    var
        DT1: DateTime;
        DT2: DateTime;
        Diff: Duration;
        ExpDur: Duration;
    begin
        DT1 := CreateDateTime(20240101D, 120000T);
        DT2 := CreateDateTime(20240101D, 130000T);
        ExpDur := 3600000;
        Diff := DT2 - DT1;
        Assert.AreEqual(ExpDur, Diff, 'DT2 - DT1 where DT2 is 1 hour later must give Duration of 3600000ms');
    end;
}
