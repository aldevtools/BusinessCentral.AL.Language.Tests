// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/system/system-evaluate-method
// Scope: in-scope
// Fixtures used: Assert (codeunit 60021)
// Facts: Evaluate of clock texts with mixed-case AM or PM into Time and DateTime, and of texts that start with a sign after the date
//        of a DateTime text (al-runner issue 12410). Session language 1033 (restored).
//        A '-' or '+' right after the date reads as a UTC offset (+12 hours with PM). The DateTime is then shifted by a
//        server offset that AL cannot read, so those cells are asserted as a difference to the same date with '-0', which reads like
//        '00:00 Z' of that date.
// BC versions: 27, 28, 29

codeunit 69910 "LT Eval Clock Sign Casing"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;

    [Test]
    procedure Evaluate_Time_MixedCaseDesignator_ReadsLikeUpperCase()
    // CLAIM: pM, Am and aM after a clock text give the same Time as PM and AM
    var
        Saved: Integer;
    begin
        Saved := GlobalLanguage();
        GlobalLanguage(1033);
        AssertClock('9:05 pM', '21:05:00');
        AssertClock('9:05 Am', '09:05:00');
        AssertClock('9:05 aM', '09:05:00');
        AssertClock('9:05pM', '21:05:00');
        AssertClock('9:05Am', '09:05:00');
        AssertClock('12:00:00 pM', '12:00:00');
        AssertClock('12:00 aM', '00:00:00');
        AssertClock('9 pM', '21:00:00');
        AssertClock('9,05 aM', '09:05:00');
        AssertClock('9:05:06.789 pM', '21:05:06.789');
        AssertClock('0900 pM', '21:00:00');
        GlobalLanguage(Saved);
    end;

    [Test]
    procedure Evaluate_DateTime_DotRightBeforePM_StatementRaisesDateOrTypeError()
    // CLAIM: after a date, 13:00.PM and 13:00. pM raise DateInvalid as a statement, 12.00.PM raises the type error; all return false
    var
        Saved: Integer;
    begin
        Saved := GlobalLanguage();
        GlobalLanguage(1033);
        AssertStatementError('06/15/25 13:00.PM', 'DateInvalid');
        AssertStatementError('06/15/25 13:00. pM', 'DateInvalid');
        AssertStatementError('06/15/25 12.00.PM', 'Evaluate');
        GlobalLanguage(Saved);
    end;

    [Test]
    procedure Evaluate_DateTime_MinusAfterDate_ReadsAsNegativeUtcOffset()
    // CLAIM: after a date, -H or -H:mm alone reads H:mm after 00:00 Z of the same date, and PM after it adds 12 more hours
    var
        Saved: Integer;
        Base: DateTime;
    begin
        Saved := GlobalLanguage();
        GlobalLanguage(1033);
        Base := Read('06/15/25 -0');
        AssertHours(Base, '06/15/25 00:00 Z', 0);
        AssertHours(Base, '06/15/25 -1', 1);
        AssertHours(Base, '06/15/25 -13', 13);
        AssertHours(Base, '06/15/25 -14', 14);
        AssertHours(Base, '06/15/25 -1:30', 1.5);
        AssertHours(Base, '06/15/25 -1 PM', 13);
        AssertHours(Base, '06/15/25 -12 PM', 24);
        AssertHours(Base, '06/15/25 -13 PM', 25);
        AssertHours(Base, '06/15/25 -13 pM', 25);
        AssertHours(Base, '06/15/25 -13 AM', 13);
        AssertHours(Base, '06/15/25-13 PM', 25);
        GlobalLanguage(Saved);
    end;

    [Test]
    procedure Evaluate_DateTime_ClockNextToOffset_ReadsTheClockAtThatOffset()
    // CLAIM: a clock after a minus offset is read at that offset
    var
        Saved: Integer;
        Base: DateTime;
    begin
        Saved := GlobalLanguage();
        GlobalLanguage(1033);
        Base := Read('06/15/25 -0');
        AssertHours(Base, '06/15/25 -02 9:05', 11 + 5 / 60);
        AssertHours(Base, '06/15/25 -02 9:05 PM', 23 + 5 / 60);
        AssertHours(Base, '06/15/25 -13 05 PM', 30);
        GlobalLanguage(Saved);
    end;

    [Test]
    procedure Evaluate_DateTime_PlusAfterDate_MovesTheValueTheOtherWay()
    // CLAIM: after a date, +H reads H hours before the value of -0
    var
        Saved: Integer;
        Base: DateTime;
    begin
        Saved := GlobalLanguage();
        GlobalLanguage(1033);
        Base := Read('06/15/25 -0');
        AssertHours(Base, '06/15/25 +1', -1);
        AssertHours(Base, '06/15/25 +14', -14);
        GlobalLanguage(Saved);
    end;

    [Test]
    procedure Evaluate_DateTime_OffsetOutsideFourteenHours_IsRefused()
    // CLAIM: offsets beyond 14 hours are not read
    var
        Saved: Integer;
    begin
        Saved := GlobalLanguage();
        GlobalLanguage(1033);
        AssertStatementError('06/15/25 -15', 'Evaluate');
        AssertStatementError('06/15/25 +15', 'Evaluate');
        AssertStatementError('06/15/25 -14:01', 'Evaluate');
        AssertStatementError('06/15/25 -23 PM', 'Evaluate');
        GlobalLanguage(Saved);
    end;

    [Test]
    procedure Evaluate_DateTime_BlankOrSecondSignAfterMinus_IsRefused()
    // CLAIM: a blank or a second sign between the minus and the hours is not read
    var
        Saved: Integer;
    begin
        Saved := GlobalLanguage();
        GlobalLanguage(1033);
        AssertStatementError('06/15/25 - 13 PM', 'Evaluate');
        AssertStatementError('06/15/25 --13 PM', 'Evaluate');
        GlobalLanguage(Saved);
    end;

    local procedure AssertClock(S: Text; Expected: Text)
    var
        T: Time;
        DT: DateTime;
    begin
        T := 070809T;
        Assert.IsTrue(Evaluate(T, S), 'Evaluate into Time returns true for ' + S);
        Assert.AreEqual(Expected, Format(T, 0, 9), 'Time of ' + S);
        DT := Read('06/15/25 ' + S);
        Assert.AreEqual('2025-06-15', Format(DT2Date(DT), 0, 9), 'date of ' + S);
        Assert.AreEqual(Expected, Format(DT2Time(DT), 0, 9), 'time of the DateTime of ' + S);
    end;

    local procedure Read(S: Text) DT: DateTime
    begin
        Assert.IsTrue(Evaluate(DT, S), 'Evaluate into DateTime returns true for ' + S);
    end;

    local procedure AssertHours(Base: DateTime; S: Text; Hours: Decimal)
    var
        Milliseconds: Decimal;
        Distance: Duration;
    begin
        Distance := Read(S) - Base;
        Milliseconds := Distance;
        Assert.AreEqual(Round(Hours * 3600000, 1), Milliseconds, 'distance to -0 of ' + S);
    end;

    local procedure AssertStatementError(S: Text; ErrorCode: Text)
    var
        DT: DateTime;
    begin
        DT := CreateDateTime(20010203D, 070809T);
        Assert.IsFalse(Evaluate(DT, S), 'Evaluate into DateTime returns false for ' + S);
        Assert.AreEqual(CreateDateTime(20010203D, 070809T), DT, 'the DateTime keeps its value for ' + S);
        asserterror Evaluate(DT, S);
        Assert.ExpectedErrorCode(ErrorCode);
    end;
}
