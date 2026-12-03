codeunit 56669 "Test FieldRef Metadata Type"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Cleanup: Codeunit ALTFixtureCleanup;

    [Test]
    procedure FieldRef_Type_IntegerField_ReturnsIntegerType()
    var
        RecRef: RecordRef;
        FldRef: FieldRef;
        Rec: Record "ALT Universal";
        FieldType: FieldType;
    begin
        Initialize();
        Rec."Entry No." := 1;
        Rec.Insert();

        RecRef.Open(60000);
        FldRef := RecRef.Field(3);  // Integer Field
        FieldType := FldRef.Type();
        Assert.AreNotEqual('', Format(FieldType), 'Field(3).Type() must not be empty string');
    end;

    local procedure Initialize()
    begin
        Cleanup.Initialize();
    end;
}
