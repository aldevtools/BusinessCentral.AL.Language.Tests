// Split from TestSessionSettings.al (corpus restructure): the tests of this file that belong to language/operators/relational.

codeunit 50125 "Test SessionSettings Lang"
{
    Subtype = Test;

    var
        Assert: Codeunit Assert;

    [Test]
    procedure SessionSettings_TwoObjectsWithTheSameValues_CompareEqual()
    var
        First: SessionSettings;
        Second: SessionSettings;
    begin
        // Equality on this type is by value, not by identity: two independently built
        // objects carrying the same settings compare equal. Paired with the test below,
        // this rules out both "always equal" and "always unequal" implementations.
        First.Company('ALT Company');
        First.LanguageId(1030);
        Second.Company('ALT Company');
        Second.LanguageId(1030);

        Assert.AreEqual(First, Second, 'Two separately built settings objects with identical values must compare equal');
    end;

    [Test]
    procedure SessionSettings_TwoObjectsWithDifferentValues_CompareUnequal()
    var
        First: SessionSettings;
        Second: SessionSettings;
    begin
        First.Company('ALT Company');
        First.LanguageId(1030);
        Second.Company('ALT Company');
        Second.LanguageId(2057);

        Assert.AreNotEqual(First, Second, 'Settings objects differing only in LanguageId must not compare equal');
    end;
}
