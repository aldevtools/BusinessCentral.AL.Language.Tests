codeunit 99953 "Repro Action Refill Rows Test"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit "Assert";

    [Test]
    procedure TheNextMonthShowsItsOwnDays()
    var
        Dates: TestPage "Repro Dates";
    begin
        Dates.OpenEdit();

        Assert.IsTrue(Dates.First(), 'The page shows a first month');
        Assert.IsTrue(Dates.Next(), 'The first month has a second line');

        Dates.NextMonth.Invoke();

        Assert.IsTrue(Dates.First(), 'The page shows a line');
        Dates.Day.AssertEquals(DMY2Date(1, 3, 2027));
        Assert.IsTrue(Dates.Next(), 'The page shows a second line');
        Dates.Day.AssertEquals(DMY2Date(2, 3, 2027));
        Assert.IsFalse(Dates.Next(), 'The page shows a third line');
        Dates.Close();
    end;
}
