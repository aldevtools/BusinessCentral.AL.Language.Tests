codeunit 56933 "Test TextBuilde EnsureCapacity"
{
    Subtype = Test;

    var
        Assert: Codeunit Assert;
        Cleanup: Codeunit ALTFixtureCleanup;
    local procedure Initialize()
    begin
        // Harmless initialization
    end;

    [Test]
    procedure TextBuilder_EnsureCapacity_DoesNotThrow()
    var
        TB: TextBuilder;
        Result: Text;
    begin
        Initialize();
        TB.EnsureCapacity(100);
        Result := TB.ToText();
        Assert.AreEqual('', Result, 'TextBuilder.EnsureCapacity must not add characters');
    end;
}
