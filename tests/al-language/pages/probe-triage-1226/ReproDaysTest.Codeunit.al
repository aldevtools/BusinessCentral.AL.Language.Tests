codeunit 99951 "Repro Header Refill Test"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit "Assert";

    [Test]
    procedure TheDaysShowAfterTheZoneIsEntered()
    var
        Days: TestPage "Repro Days";
    begin
        Days.OpenEdit();

        Days.Zone.SetValue('STORAGE');

        Assert.IsTrue(Days.First(), 'The page shows a line');
        Days.Day.AssertEquals(DMY2Date(1, 2, 2027));
        Assert.IsTrue(Days.Next(), 'The page shows a second line');
        Days.Day.AssertEquals(DMY2Date(2, 2, 2027));
        Assert.IsFalse(Days.Next(), 'The page shows a third line');
        Days.Close();
    end;
}
