codeunit 56671 "Test FieldRef Metadata Active"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Cleanup: Codeunit ALTFixtureCleanup;

    [Test]
    procedure FieldRef_Active_NormalField_ReturnsTrue()
    var
        RecRef: RecordRef;
        FldRef: FieldRef;
        Rec: Record "ALT Universal";
    begin
        Initialize();
        Rec."Entry No." := 1;
        Rec.Insert();

        RecRef.Open(60000);
        FldRef := RecRef.Field(1);
        Assert.IsTrue(FldRef.Active(), 'Field(1).Active() must return true');
    end;

    local procedure Initialize()
    begin
        Cleanup.Initialize();
    end;
}
