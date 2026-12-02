// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/text/text-contains--method
// Scope: in-scope
// Runtime: 16.1, Target: Cloud
// String methods (Text type methods, not global functions)

codeunit 56926 "Test String Method Contr Split"
{
    Subtype = Test;

    var
        Assert: Codeunit Assert;
        Cleanup: Codeunit ALTFixtureCleanup;

    // ── Text.Split() ────────────────────────────────────────────────────────

    [Test]
    procedure Text_Split_ByComma()
    var
        TestString: Text;
        Parts: List of [Text];
    begin
        Initialize();
        TestString := 'a,b,c';
        Parts := TestString.Split(',');
        Assert.AreEqual(3, Parts.Count(), 'Split(",") must return 3 parts');
        Assert.AreEqual('a', Parts.Get(1), 'First part must be "a"');
        Assert.AreEqual('c', Parts.Get(3), 'Third part must be "c"');
    end;

    local procedure Initialize()
    begin
        Cleanup.Initialize();
    end;
}
