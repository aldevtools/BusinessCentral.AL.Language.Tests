codeunit 60076 "Test FieldRef Metadata"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Cleanup: Codeunit ALTFixtureCleanup;

    [Test]
    procedure FieldRef_Number_ReturnsFieldNumber()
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
        Assert.AreEqual(1, FldRef.Number(), 'Field(1).Number() must return 1');
    end;

    local procedure Initialize()
    begin
        Cleanup.Initialize();
    end;
}
