// Split from TestRecordVsRecordRef.al (corpus restructure): the tests of this file that belong to objects/table/system-fields.

codeunit 50122 "Test Record vs RecordRef Obj"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;

    [Test]
    procedure RecordVsRecordRef_SystemId_SameValue()
    var
        Rec: Record "ALT Universal";
        RecRef: RecordRef;
    begin
        Initialize();

        // Insert via Record
        Rec."Entry No." := 12;
        Rec."Integer Field" := 120;
        Rec.Insert();

        // Get via both paths
        Rec.Get(12);
        RecRef.Open(60000);
        RecRef.Field(1).SetRange(12);
        RecRef.FindFirst();

        // SystemId must match
        Assert.AreEqual(Format(Rec.SystemId), Format(RecRef.Field(RecRef.SystemIdNo()).Value()),
            'SystemId via Record and RecordRef must match');
    end;

    local procedure Initialize()
    var
        AltUniversal: Record "ALT Universal";
    begin
        AltUniversal.DeleteAll();
    end;
}
