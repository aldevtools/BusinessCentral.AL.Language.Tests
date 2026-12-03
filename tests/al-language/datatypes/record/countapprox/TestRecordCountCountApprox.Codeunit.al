// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-count-method
// Scope: in-scope
// Fixtures used: ALT Universal (60000)

codeunit 56519 "Test Record Count CountApprox"
{
    Subtype = Test;
    TestPermissions = Disabled;
    var
        Assert: Codeunit Assert;
        Cleanup: Codeunit ALTFixtureCleanup;

    [Test]
    procedure Record_CountApprox_ReturnsNonNegativeInteger()
    var
        Rec: Record "ALT Universal";
    begin
        Initialize();
        Rec."Entry No." := 1;
        Rec.Insert();
        Rec."Entry No." := 2;
        Rec.Insert();
        Assert.IsTrue(Rec.CountApprox() >= 0, 'CountApprox() must return non-negative integer');
        Assert.IsTrue(Rec.CountApprox() > 0, 'CountApprox() with 2 records must return > 0');
    end;

    [Test]
    procedure Record_CountApprox_ApproximatesActualCount()
    var
        Rec: Record "ALT Universal";
        i: Integer;
    begin
        Initialize();
        for i := 1 to 10 do begin
            Rec."Entry No." := i;
            Rec.Insert();
        end;
        Assert.IsTrue(Rec.CountApprox() > 0, 'CountApprox() with 10 records must return > 0 (not always 0)');
    end;

    local procedure Initialize()
    begin
        Cleanup.Initialize();
    end;
}
