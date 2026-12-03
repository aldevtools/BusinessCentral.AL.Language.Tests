// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-getbysystemid-method
// Scope: in-scope
// Fixtures used: ALT Universal (60000)

codeunit 56557 "Test Record SystemId Rename2"
{
    Subtype = Test;
    TestPermissions = Disabled;
    var
        Assert: Codeunit Assert;
        Cleanup: Codeunit ALTFixtureCleanup;

    [Test]
    procedure RecordRef_Rename_MovesSystemModifiedAtPastItsPreRenameValue()
    // CLAIM: RecordRef.Rename stamps the Modified pair the same way Record.Rename does.
    var
        Rec: Record "ALT Universal";
        RecRef: RecordRef;
        Before: DateTime;
    begin
        Initialize();
        Rec."Entry No." := 504;
        Rec.Insert();
        Rec.Get(504);
        Before := Rec.SystemModifiedAt;
        Sleep(200);

        RecRef.GetTable(Rec);
        RecRef.Rename(505);

        Clear(Rec);
        Rec.Get(505);
        Assert.IsTrue(Rec.SystemModifiedAt > Before,
            StrSubstNo('RecordRef.Rename must move SystemModifiedAt past %1, was %2',
                Format(Before, 0, 9), Format(Rec.SystemModifiedAt, 0, 9)));
        Assert.AreEqual(UserSecurityId(), Rec.SystemModifiedBy, 'SystemModifiedBy must be the renaming user''s UserSecurityId()');
    end;

    local procedure Initialize()
    begin
        Cleanup.Initialize();
    end;
}
