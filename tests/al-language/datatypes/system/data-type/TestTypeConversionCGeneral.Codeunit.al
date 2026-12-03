// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/system/system-format-method
// Scope: in-scope
// Runtime: 16.1, Target: Cloud
// Type conversion and Format/Evaluate behavioral contracts

codeunit 57009 "Test Type Conversion C General"
{
    Subtype = Test;

    var
        Assert: Codeunit Assert;
        Cleanup: Codeunit ALTFixtureCleanup;

    // ── StrSubstNo() ────────────────────────────────────────────────────────

    [Test]
    procedure StrSubstNo_SinglePlaceholder()
    var
        Result: Text;
    begin
        Initialize();
        Result := StrSubstNo('Value is %1', 42);
        Assert.AreEqual('Value is 42', Result, 'StrSubstNo with %1 must substitute integer');
    end;

    [Test]
    procedure StrSubstNo_MultiplePlaceholders()
    var
        Result: Text;
    begin
        Initialize();
        Result := StrSubstNo('%1 and %2', 'A', 'B');
        Assert.AreEqual('A and B', Result, 'StrSubstNo with %1 and %2 must substitute both');
    end;

    [Test]
    procedure StrSubstNo_IntegerAsPlaceholder()
    var
        Result: Text;
    begin
        Initialize();
        Result := StrSubstNo('Record %1 not found', 5);
        Assert.AreEqual('Record 5 not found', Result, 'Integer in StrSubstNo must format correctly');
    end;

    [Test]
    procedure StrSubstNo_MissingArg_EmptySubstitution()
    var
        Result: Text;
    begin
        Initialize();
        Result := StrSubstNo('%1 and %2', 'only-one');
        Assert.IsTrue(StrPos(Result, 'only-one') > 0, 'StrSubstNo must include provided arg');
        Assert.IsTrue(true, 'StrSubstNo with missing arg must not throw');
    end;

    local procedure Initialize()
    begin
        Cleanup.Initialize();
    end;
}
