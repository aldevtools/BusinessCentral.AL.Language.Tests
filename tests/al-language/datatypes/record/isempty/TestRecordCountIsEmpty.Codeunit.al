// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-count-method
// Scope: in-scope
// Fixtures used: ALT Universal (60000)

codeunit 56518 "Test Record Count IsEmpty"
{
    Subtype = Test;
    TestPermissions = Disabled;
    var
        Assert: Codeunit Assert;
        Cleanup: Codeunit ALTFixtureCleanup;

    [Test]
    procedure Record_IsEmpty_EmptyTable_ReturnsTrue()
    var
        Rec: Record "ALT Universal";
    begin
        Initialize();
        Assert.IsTrue(Rec.IsEmpty(), 'IsEmpty() must return true on empty table after Initialize()');
    end;

    [Test]
    procedure Record_IsEmpty_NonEmptyTable_ReturnsFalse()
    var
        Rec: Record "ALT Universal";
    begin
        Initialize();
        Rec."Entry No." := 1;
        Rec.Insert();
        Assert.IsFalse(Rec.IsEmpty(), 'IsEmpty() must return false after inserting 1 record');
    end;

    [Test]
    procedure Record_IsEmpty_WithFilter_EmptyFilter_ReturnsTrue()
    var
        Rec: Record "ALT Universal";
    begin
        Initialize();
        Rec."Entry No." := 1;
        Rec.Insert();
        Rec.SetRange("Entry No.", 999);
        Assert.IsTrue(Rec.IsEmpty(), 'IsEmpty() with non-matching filter SetRange(999) must return true');
    end;

    local procedure Initialize()
    begin
        Cleanup.Initialize();
    end;
}
