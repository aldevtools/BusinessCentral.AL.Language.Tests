codeunit 56523 "Test Record Filter HasFilter"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Cleanup: Codeunit ALTFixtureCleanup;

    [Test]
    procedure Record_HasFilter_WithFilter_ReturnsTrue()
    var
        Rec: Record "ALT Universal";
    begin
        Initialize();
        Rec.SetRange("Entry No.", 1);
        Assert.IsTrue(Rec.HasFilter(), 'HasFilter should return true after SetRange');
    end;

    [Test]
    procedure Record_HasFilter_NoFilter_ReturnsFalse()
    var
        Rec: Record "ALT Universal";
    begin
        Initialize();
        Assert.IsFalse(Rec.HasFilter(), 'HasFilter should return false on fresh record');
    end;

    [Test]
    procedure Record_HasFilter_AfterReset_ReturnsFalse()
    var
        Rec: Record "ALT Universal";
    begin
        Initialize();
        Rec.SetRange("Entry No.", 1);
        Rec.Reset();
        Assert.IsFalse(Rec.HasFilter(), 'HasFilter should return false after Reset');
    end;

    local procedure Initialize()
    begin
        Cleanup.Initialize();
    end;
}
