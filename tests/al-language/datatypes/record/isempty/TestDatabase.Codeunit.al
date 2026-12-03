// Scope: in-scope
// Fixtures used: ALT Universal (60000)

codeunit 60112 "Test Database"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Cleanup: Codeunit ALTFixtureCleanup;

    [Test]
    procedure Database_IsEmpty_EmptyTable_ReturnsTrue()
    var
        Rec: Record "ALT Universal";
    begin
        Initialize();
        Assert.IsTrue(Rec.IsEmpty(), 'IsEmpty() must return true for empty table');
    end;

    [Test]
    procedure Database_IsEmpty_NonEmpty_ReturnsFalse()
    var
        Rec: Record "ALT Universal";
    begin
        Initialize();
        Rec."Entry No." := 1;
        Rec.Insert();
        Assert.IsFalse(Rec.IsEmpty(), 'IsEmpty() must return false when table contains records');
    end;

    local procedure Initialize()
    begin
        Cleanup.Initialize();
    end;
}
