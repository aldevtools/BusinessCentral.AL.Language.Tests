codeunit 56668 "Test FieldRef Metadata Caption"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Cleanup: Codeunit ALTFixtureCleanup;

    [Test]
    procedure FieldRef_Caption_ReturnsCaption()
    var
        RecRef: RecordRef;
        FldRef: FieldRef;
        Rec: Record "ALT Universal";
        Caption: Text;
    begin
        Initialize();
        Rec."Entry No." := 1;
        Rec.Insert();

        RecRef.Open(60000);
        FldRef := RecRef.Field(1);
        Caption := FldRef.Caption();
        Assert.IsTrue(Caption <> '', 'Field(1).Caption() must return non-empty string');
    end;

    local procedure Initialize()
    begin
        Cleanup.Initialize();
    end;
}
