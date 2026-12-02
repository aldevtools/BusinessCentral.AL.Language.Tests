// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-get-method
// Scope: in-scope
// Fixtures used: ALT Universal (60000), ALT Composite (60001)

codeunit 56548 "Test Record Get IsTemporary"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Cleanup: Codeunit ALTFixtureCleanup;

    [Test]
    procedure Record_IsTemporary_RegularTable_ReturnsFalse()
    var
        Rec: Record "ALT Universal";
    begin
        Initialize();
        Assert.IsFalse(Rec.IsTemporary(), 'IsTemporary() must return false for regular persistent table ALT Universal');
    end;

    [Test]
    procedure Record_IsTemporary_TemporaryTable_ReturnsTrue()
    var
        TempRec: Record "ALT Universal" temporary;
    begin
        Initialize();
        Assert.IsTrue(TempRec.IsTemporary(), 'IsTemporary() must return true for temporary record variable');
    end;

    local procedure Initialize()
    begin
        Cleanup.Initialize();
    end;
}
