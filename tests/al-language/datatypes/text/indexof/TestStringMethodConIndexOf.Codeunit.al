// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/text/text-contains--method
// Scope: in-scope
// Runtime: 16.1, Target: Cloud
// String methods (Text type methods, not global functions)

codeunit 56918 "Test String Method Con IndexOf"
{
    Subtype = Test;

    var
        Assert: Codeunit Assert;
        Cleanup: Codeunit ALTFixtureCleanup;

    // ── Text.IndexOf() ──────────────────────────────────────────────────────

    [Test]
    procedure Text_IndexOf_Found_OneBased()
    var
        TestString: Text;
        Result: Integer;
    begin
        Initialize();
        TestString := 'Hello World';
        Result := TestString.IndexOf('World');
        Assert.AreEqual(7, Result, 'IndexOf returns 1-based position: "World" starts at position 7');
    end;

    [Test]
    procedure Text_IndexOf_NotFound_Zero()
    var
        TestString: Text;
        Result: Integer;
    begin
        Initialize();
        TestString := 'Hello';
        Result := TestString.IndexOf('xyz');
        Assert.AreEqual(0, Result, 'IndexOf returns 0 when not found');
    end;

    local procedure Initialize()
    begin
        Cleanup.Initialize();
    end;
}
