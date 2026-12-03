// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-delete-method
// Scope: in-scope
// Fixtures used: ALT Universal (60000), ALT Triggered (60002), ALT Trigger Log (60003)

codeunit 56521 "Test Record Delete Truncate"
{
    Subtype = Test;
    TestPermissions = Disabled;
    var
        Assert: Codeunit Assert;
        Cleanup: Codeunit ALTFixtureCleanup;

    [Test]
    procedure Record_Truncate_AllRecordsDeleted_TableIsEmpty()
    var
        Universal: Record "ALT Universal";
    begin
        Initialize();

        Universal."Entry No." := 1;
        Universal."Integer Field" := 10;
        Universal.Insert();
        Universal."Entry No." := 2;
        Universal."Integer Field" := 20;
        Universal.Insert();
        Universal."Entry No." := 3;
        Universal."Integer Field" := 30;
        Universal.Insert();

        Universal.Truncate();

        Assert.IsTrue(Universal.IsEmpty(), 'Table must be empty after Truncate()');
    end;

    [Test]
    procedure Record_Truncate_ResetAutoIncrement_ResetsCounter()
    var
        TrigLog: Record "ALT Trigger Log";
    begin
        Initialize();

        TrigLog.Init();
        TrigLog."Entry No." := 0;
        TrigLog."TriggerName" := 'Test1';
        TrigLog.Insert();
        TrigLog."Entry No." := 0;
        TrigLog."TriggerName" := 'Test2';
        TrigLog.Insert();

        TrigLog.Truncate(true);
        Assert.IsTrue(TrigLog.IsEmpty(), 'Truncate(true) must clear the table');

        // After Truncate(true), auto-increment resets to 1
        TrigLog."Entry No." := 0;
        TrigLog."TriggerName" := 'Test3';
        TrigLog.Insert();
        TrigLog.FindFirst();
        Assert.AreEqual(1, TrigLog."Entry No.", 'After Truncate(true), auto-increment resets to 1');
    end;

    local procedure Initialize()
    begin
        Cleanup.Initialize();
    end;
}
