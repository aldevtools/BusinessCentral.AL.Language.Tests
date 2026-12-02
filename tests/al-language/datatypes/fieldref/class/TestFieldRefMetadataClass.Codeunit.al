codeunit 56670 "Test FieldRef Metadata Class"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Cleanup: Codeunit ALTFixtureCleanup;

    [Test]
    procedure FieldRef_Class_Normal_ReturnsNormal()
    var
        RecRef: RecordRef;
        FldRef: FieldRef;
        Rec: Record "ALT Universal";
        FieldClass: FieldClass;
    begin
        Initialize();
        Rec."Entry No." := 1;
        Rec.Insert();

        RecRef.Open(60000);
        FldRef := RecRef.Field(1);
        FieldClass := FldRef.Class();
        Assert.AreEqual(FieldClass::Normal, FieldClass, 'Field(1).Class() must return Normal');
    end;

    local procedure Initialize()
    begin
        Cleanup.Initialize();
    end;
}
