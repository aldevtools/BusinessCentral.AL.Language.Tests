// BC Language Edge Cases Contract Tests
// Tests obscure AL language behavioral contracts
// Runtime: 16.1, Target: Cloud
// Fixtures: IALTCompute (interface), ALTDouble (60011), ALTSquare (60012), ALT Status enum, ALT Universal table

codeunit 57003 "Test Language Edge Cases Run"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Cleanup: Codeunit ALTFixtureCleanup;

    [Test]
    procedure CodeunitRun_Success_ReturnsTrue()
    var
        Result: Boolean;
    begin
        // Codeunit.Run must return true when codeunit executes successfully
        Result := Codeunit.Run(Codeunit::ALTFixtureCleanup);
        Assert.IsTrue(Result, 'Codeunit.Run must return true when codeunit executes successfully');
    end;

    [Test]
    procedure CodeunitRun_ValidCodeunit_ReturnsTrueWithoutError()
    var
        Result: Boolean;
    begin
        // Codeunit.Run on valid codeunit returns true and does not throw
        Result := Codeunit.Run(Codeunit::ALTDouble);
        Assert.IsTrue(Result, 'Codeunit.Run on valid codeunit must return true');
    end;
}
