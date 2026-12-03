codeunit 56667 "Test FieldRef Metadata Name"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Cleanup: Codeunit ALTFixtureCleanup;

    [Test]
    procedure FieldRef_Name_ReturnsFieldName()
    var
        RecRef: RecordRef;
        FldRef: FieldRef;
        Rec: Record "ALT Universal";
        FieldName: Text;
    begin
        Initialize();
        Rec."Entry No." := 1;
        Rec.Insert();

        RecRef.Open(60000);
        FldRef := RecRef.Field(1);
        FieldName := FldRef.Name();
        Assert.AreEqual('Entry No.', FieldName, 'Field(1).Name() must return Entry No.');
    end;

    local procedure Initialize()
    begin
        Cleanup.Initialize();
    end;
}
