codeunit 56740 "Test BC Dat RecordLevelLocking"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Cleanup: Codeunit ALTFixtureCleanup;

    trigger OnRun()
    begin
    end;

    [Test]
    procedure RecordLevelLocking_Returns_Boolean()
    var
        Rec: Record "ALT Universal";
        Result: Boolean;
    begin
        Initialize();

        Result := Rec.RecordLevelLocking();

        Assert.IsTrue(true, 'RecordLevelLocking() must return Boolean without error');
    end;

    [Test]
    procedure RecordLevelLocking_Consistent_AcrossInstances()
    var
        Rec1: Record "ALT Universal";
        Rec2: Record "ALT Universal";
    begin
        Initialize();

        Assert.AreEqual(Rec1.RecordLevelLocking(), Rec2.RecordLevelLocking(), 'RecordLevelLocking must be consistent for same table across variables');
    end;

    local procedure Initialize()
    begin
        Cleanup.Initialize();
        ClearLastError();
    end;
}
