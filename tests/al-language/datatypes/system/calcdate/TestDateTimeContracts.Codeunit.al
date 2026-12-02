codeunit 60162 "Test DateTime Contracts"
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
    procedure CalcDate_CM_ReturnsEndOfCurrentMonth()
    var
        D: Date;
    begin
        D := CalcDate('<CM>', Today());
        Assert.IsTrue(D >= Today(), 'CalcDate("<CM>") must return a date >= today');
        Assert.IsTrue(Date2DMY(D, 2) = Date2DMY(Today(), 2), 'CalcDate("<CM>") must be in the same month as today');
    end;

    [Test]
    procedure CalcDate_MinusOneMonth_FromMarch1_ReturnsFeb1()
    var
        D: Date;
    begin
        D := CalcDate('<-1M>', 20240301D);
        Assert.AreEqual(20240201D, D, 'CalcDate("<-1M>") from Mar 1 must return Feb 1 (not Feb 29)');
    end;

    [Test]
    procedure CalcDate_PlusOneYear_FromFeb29_ReturnsFeb28()
    var
        D: Date;
    begin
        D := CalcDate('<1Y>', 20240229D);
        Assert.AreEqual(20250228D, D, 'CalcDate("<1Y>") from Feb 29 leap year must return Feb 28 in non-leap year');
    end;

    [Test]
    procedure CalcDate_PlusOneYear_FromFeb28()
    var
        D: Date;
    begin
        D := CalcDate('<1Y>', 20240228D);
        Assert.AreEqual(20250228D, D, 'CalcDate("<1Y>") from Feb 28 must return Feb 28 next year');
    end;
}
